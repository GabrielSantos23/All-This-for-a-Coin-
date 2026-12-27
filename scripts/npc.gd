class_name Npc
extends Node3D
## Vizinho no muro ou morador da cidade perdida: olha para você, faz a vida dele e conversa com E.

signal said(who: String, text: String)
signal chat(npc: Npc)      # o vizinho quer conversa: abre as respostas
signal splashed            # o café chegou na sua cara
signal confessed           # acabou de falar da coleção pela primeira vez

const REACH := {"vizinho": 5.0, "morador": 3.2}
const HIDDEN := -1.7       # o vizinho espera agachado atrás do muro
const SHOUT := 75.0        # s sem subir até ele gritar lá de cima

var kind := "vizinho"
var player: Player
var terrain: Terrain
var _head: Node3D
var _arm: Node3D
var _face := Basis.IDENTITY
var _t := 0.0
var _talk := 0.0           # s de fala restantes
var _rest := 3.0           # pausa entre comentários
var _under := 0.0
var _quiet := 0.0         # s sem falar sozinho
var _line := 0
var _awake := 0.0
var talking := false       # com as respostas na tela
var mood := ""
var topic := -1            # índice em papers()
var caught := false        # você está na sala dele
var _mood_left := 0.0
var _brows: Array[Node3D] = []
var _mouths := {}          # nome da peça -> nó
var _eyes := {}            # olhos abertos, fechados e de rir
var _blink := 2.0          # s até piscar
var _mug: Node3D
var _skin: Array[StandardMaterial3D] = []
var _toss := 0.0           # s do braço jogando o café


static func make(parent: Node3D, k: String, at: Vector3, turn: float, p: Player, ground: Terrain) -> Npc:
	var n := Npc.new()
	n.kind = k
	n.player = p
	n.terrain = ground
	parent.add_child(n)
	n.position = at
	n.rotation.y = turn
	return n


func _ready() -> void:
	var body := Models.make(kind)
	add_child(body)
	_head = body.find_child("cabeca*", true, false)
	_arm = body.find_child("braco*" if kind == "vizinho" else "vassoura*", true, false)
	if kind != "vizinho":
		return
	body.position.y = HIDDEN
	for n: String in ["sobrancelha_e*", "sobrancelha_d*"]:
		_brows.append(_head.find_child(n, true, false))
	for n: String in ["boca_ri", "boca_brava", "boca_susto"]:
		_mouths[n] = _head.find_child(n + "*", true, false)
	for n: String in ["olhos_abre", "olhos_fecha", "olhos_ri", "pupilas"]:
		_eyes[n] = _head.find_child(n + "*", true, false)
	_eyes.pupilas.set_meta("casa", _eyes.pupilas.position)
	_mug = _arm.find_child("caneca*", true, false)
	for mi: MeshInstance3D in [_head] + _head.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():   # a pele do rosto fica vermelha de raiva
			var m := mi.get_active_material(i) as StandardMaterial3D
			if (m.resource_name.begins_with("pele") or m.resource_name == "nariz"):
				var own := m.duplicate() as StandardMaterial3D
				own.set_meta("calma", m.albedo_color)
				mi.set_surface_override_material(i, own)
				_skin.append(own)
	_face_up()


func _process(delta: float) -> void:
	_t += delta
	_talk = maxf(_talk - delta, 0.0)
	_rest -= delta
	_animate(delta)
	if kind == "vizinho" and _rest <= 0.0 and not talking:
		_rest = 0.5
		_comment()


func _animate(delta: float) -> void:
	var gap := player.camera.global_position - _head.global_position
	if gap.length() < 45.0:
		var local := global_basis.inverse() * gap
		var yaw := clampf(atan2(local.x, local.z), -1.1, 1.1)
		if mood == "vergonha":   # olha para qualquer lugar, menos para você
			yaw = clampf(yaw + 0.75 * signf(sin(_t * 0.9)), -1.1, 1.1)
		var tilt := clampf(-atan2(local.y, Vector2(local.x, local.z).length()), -0.5, 0.55)
		var bob := sin(_t * 17.0) * 0.07 * minf(_talk * 3.0, 1.0)
		_face = _face.slerp(Basis.from_euler(Vector3(tilt * 0.8 + bob, yaw, sin(_t * 0.7) * 0.05)), 1.0 - exp(-7.0 * delta))
		_head.basis = _face
	if kind == "vizinho":
		_look_alive(delta)
		var body := get_child(0) as Node3D
		_awake = move_toward(_awake, 1.0 if terrain.deepest > 1.0 or caught else 0.0, delta * 1.6)
		var high := lerpf(HIDDEN, 0.0, ease(_awake, 0.35)) + sin(_t * 1.6) * 0.015
		match mood:
			"feliz": high += absf(sin(_t * 7.0)) * 0.12
			"susto": high -= 0.42   # só os olhos e o chapéu por cima do muro
			"triste": high -= 0.12
			"vergonha": high -= 0.2 + absf(sin(_t * 2.3)) * 0.05
		body.position.y = lerpf(body.position.y, high, 1.0 - exp(-12.0 * delta)) if _awake >= 1.0 else high
		body.position.x = sin(_t * 55.0) * 0.02 if mood in ["susto", "bravo"] else 0.0
		_mood_left -= delta
		if mood != "" and _mood_left <= 0.0 and not talking:
			mood = ""
			_face_up()
		for m in _skin:
			var calm: Color = m.get_meta("calma")
			m.albedo_color = m.albedo_color.lerp(calm.lerp(Color("e03020"), 0.55) if mood in ["bravo", "joga", "vergonha"] else calm, 1.0 - exp(-5.0 * delta))
		_toss = maxf(_toss - delta, 0.0)
		var sip := smoothstep(0.72, 0.8, fmod(_t / 9.0, 1.0)) * (1.0 - smoothstep(0.92, 1.0, fmod(_t / 9.0, 1.0))) * float(_talk <= 0.0 and mood == "")
		var shake := sin(_t * 14.0) * 0.12 * float(mood == "bravo")
		_arm.rotation = _arm.rotation.lerp(Vector3(0.7, 0, 0) if _toss > 0.0 else Vector3(-0.42 * sip + shake, 0.3 * sip, 0), 1.0 - exp(-(22.0 if _toss > 0.0 else 8.0) * delta))
	else:
		_arm.rotation = Vector3(sin(_t * 2.2) * 0.12, sin(_t * 2.2) * 0.4, 0) * float(_talk <= 0.0)


## Pisca, ri com os olhos e disfarça olhando para o lado.
func _look_alive(delta: float) -> void:
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(1.5, 4.5)
	var now := "olhos_ri" if mood == "feliz" else ("olhos_fecha" if _blink < 0.12 and mood != "susto" else "olhos_abre")
	for n: String in ["olhos_abre", "olhos_fecha", "olhos_ri"]:
		_eyes[n].visible = n == now
	var gaze := Vector3(0.024 * signf(sin(_t * 1.7)), 0.012, 0) if mood == "vergonha" else (Vector3(0, -0.018, 0) if mood == "triste" else Vector3(0.012 * sin(_t * 0.37), 0, 0))
	_eyes.pupilas.position = _eyes.pupilas.position.lerp(_eyes.pupilas.get_meta("casa") + gaze, 1.0 - exp(-14.0 * delta))
	_eyes.pupilas.scale = _eyes.pupilas.scale.lerp(Vector3(0.7, 0.7, 1.0) if mood == "susto" else Vector3.ONE, 1.0 - exp(-14.0 * delta))


## Solta a fala mais nova que ainda não disse; as velhas perdem a graça e são puladas.
func _comment() -> void:
	var here := player.position.y > -1.0
	_under = 0.0 if here else _under + 0.5
	if caught or not here and _under < SHOUT or _awake < 1.0:
		return
	var pick := -1
	for i in Texts.VIZINHO.size():
		if not Game.heard.has(i) and _reached(Texts.VIZINHO[i]):
			pick = i
	if pick < 0:
		_hint(here)
		return
	for i in pick + 1:
		if _reached(Texts.VIZINHO[i]):
			Game.heard[i] = true
	_line = pick
	_under = 0.0
	_rest = 9.0
	_speak("Edemilson" if here else "Edemilson, gritando lá de cima", Texts.VIZINHO[pick].fala)


## Sem novidade no buraco, ele deixa escapar alguma coisa. Depois de descoberto, só disfarça.
func _hint(here: bool) -> void:
	_quiet += 0.5
	if not here or _quiet < 35.0 or global_position.distance_to(player.position) > 26.0:
		return
	var found := Game.heard.has(Bunker.KNOWN)
	var lines: Array = Texts.DISFARCES if found else Texts.PISTAS
	for i in lines.size():
		var id := (300 if found else 200) + i   # acima dos índices de VIZINHO, na mesma lista salva
		if not Game.heard.has(id):
			Game.heard[id] = true
			_quiet = 0.0
			_rest = 9.0
			_speak("Edemilson", lines[i])
			return


## Assuntos de agora: na sala dele só se fala da coleção; no muro, ela entra na conversa depois de descoberta.
func papers() -> Array:
	if caught:
		return Texts.FLAGRA
	return Texts.PAPOS + (Texts.DEPOIS if Game.heard.has(Bunker.KNOWN) else [])


## Leva o vizinho para a sala dele ou de volta ao muro. Só acontece sem ninguém vendo.
func move_to(at: Vector3, turn: float, indoors: bool) -> void:
	caught = indoors
	position = at
	rotation.y = turn
	topic = -1
	mood = ""
	_mood_left = 0.0
	_awake = 1.0 if indoors else _awake
	_face_up()


## Sobrancelhas e boca do humor atual.
func _face_up() -> void:
	var tilt: float = {"bravo": 0.5, "joga": 0.55, "susto": -0.45, "triste": -0.5, "vergonha": -0.55}.get(mood, 0.0)
	for b in _brows:
		b.rotation.z = tilt * signf(b.position.x)
		b.position.y = b.get_meta("y", b.position.y) + {"feliz": 0.05, "susto": 0.07}.get(mood, 0.0)
		if not b.has_meta("y"):
			b.set_meta("y", b.position.y)
	var mouth: String = {"bravo": "boca_brava", "joga": "boca_brava", "susto": "boca_susto", "triste": "boca_susto", "vergonha": "boca_susto"}.get(mood, "boca_ri")
	for n: String in _mouths:
		_mouths[n].visible = n == mouth


## Próximo assunto da conversa.
func ask() -> Dictionary:
	topic = (topic + 1) % papers().size()
	mood = ""
	_face_up()
	_talk = 1.6
	Sfx.play("fala", 0.5)
	return papers()[topic]


## Você escolheu a resposta `i`: ele muda de cara e devolve a réplica.
func answer(i: int) -> String:
	var r: Array = papers()[topic].respostas[i]
	mood = r[2]
	_mood_left = 5.0
	_talk = 0.6 + r[3].length() * 0.045
	_face_up()
	Sfx.play("fala", 0.5, {"bravo": 0.8, "joga": 0.8, "susto": 1.35, "triste": 0.9, "vergonha": 1.25}.get(mood, 1.1))
	if mood == "joga":
		_throw_mug()
	if caught:
		confessed.emit()
	return r[3]


## A caneca voa até a câmera; uns segundos depois ele já serviu outra.
func _throw_mug() -> void:
	if not _mug.visible:
		splashed.emit()
		return
	_toss = 0.5
	var fly := _mug.duplicate() as Node3D
	var from := _mug.global_position
	get_parent().add_child(fly)
	_mug.hide()
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		fly.global_position = from.lerp(player.camera.global_position, t) + Vector3.UP * sin(t * PI) * 0.7
		fly.rotation = Vector3(t * 9.0, 0, t * 5.0), 0.0, 1.0, 0.5)
	tw.tween_callback(func() -> void:
		fly.queue_free()
		splashed.emit())
	tw.tween_interval(6.0)
	tw.tween_callback(_mug.show)


func _reached(line: Dictionary) -> bool:
	if line.has("fim"):
		return Game.ended
	if line.has("buraco"):
		return Game.hole() == line.buraco and terrain.deepest > 1.0
	return Game.owned.has(line.tem) if line.has("tem") else terrain.deepest >= line.fundo


func _speak(who: String, text: String) -> void:
	_talk = 0.6 + text.length() * 0.045
	said.emit(who, text)
	Sfx.play("fala", 0.5, 1.0 if kind == "vizinho" else 0.7)


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP * (2.6 if kind == "vizinho" else 1.7)


func in_reach(p: Vector3) -> bool:
	return global_position.distance_to(p) < REACH[kind] and (kind == "morador" or _awake >= 1.0)


func prompt() -> Array:
	return ["Conversar", true] if _talk <= 0.0 else ["Ouvindo com educação", false]


func use() -> void:
	if _talk > 0.0:
		return
	Feats.add("conversa")
	if kind == "vizinho":
		chat.emit(self)
	else:
		_speak("Morador", Texts.MORADOR[_line])
		_line = (_line + 1) % Texts.MORADOR.size()
