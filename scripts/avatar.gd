class_name Avatar
extends Node3D
## Outra pessoa na sala. As mãos e a ferramenta são as mesmas da primeira pessoa, presas à altura dos olhos.

const BRACO := 0.3           # m do ombro ao cotovelo no modelo
const ANTE := 0.25           # do cotovelo ao pulso
const COXA := 0.28
const CANELA := 0.36
const MAOS := ["aberta", "punho", "dedo"]
const CORES := [Color("2f7fc4"), Color("e8473a"), Color("3fb56c"), Color("f58a2a"), Color("9a5be0"), Color("e85aa0")]
const MACACOES := [Color("3c4a78"), Color("7a4a2a"), Color("2f6b52"), Color("8a2f3c"), Color("4a4652"), Color("c98a2e")]
const CHAPEUS := ["Capacete", "Boné", "Chapéu de palha", "Gorro", "Cartola", "Chapéu de pirata", "Coroa", "Pintinho no ninho", "Cone de trânsito"]
const PELOS := ["4a3324", "d9682a", "ece7db", "4a2a22", "4a2a22", "4a3324", "c98f5c", "d9682a", "4a3324"]   # cor do cabelo que vem em cada chapéu, e da barba
const PREMIO := {4: "magnata", 5: "pirata", 6: "fim", 7: "segredo", 8: "queda"}   # chapéu -> conquista que o libera
const BARBAS := ["Sem barba", "Bigodão", "Barba cheia", "Cavanhaque", "Bigode de pontas"]
const OCULOS := ["Sem óculos", "Redondos", "Escuros", "De coração"]
const PERTO := 2.2           # m para um gesto em dupla

var look := {}               # nome, cor, chapeu
var goal := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var tool := "colher"
var digging := false
var flying := false
var lit := false
var emote := ""              # gesto da roda, enquanto dura
var met := -1.0             # s desde que alguém respondeu ao gesto em dupla; -1 = ainda esperando
var spot := Vector3.ZERO     # o ponto entre os dois
var partner: Avatar
var limp := 0.0              # s que ainda fica desmaiado no chão

var _body := Node3D.new()
var _eyes := Node3D.new()
var _hands := Hands.new()
var _head: Node3D
var _trunk: Node3D
var _legs: Array[Node3D] = []
var _shins: Array[Node3D] = []
var _arms: Array[Node3D] = []    # 0 = o esquerdo da pessoa
var _fores: Array[Node3D] = []   # antebraço e mão, à mostra quando a ferramenta não traz os dela
var _palms: Array[Dictionary] = []   # nome da mão -> nó
var _shoulders: Array[Vector3] = []
var _parts := {}                 # olhos, bocas e sobrancelhas
var _blink := 2.0                # s até piscar
var _show: Node3D                # lágrimas, "z z z" e papel picado do gesto
var _emote_t := 0.0
var _jet: Node3D
var _flame: GPUParticles3D
var _lamp := SpotLight3D.new()
var _tag: Label3D
var _swing := -1.0
var _walk := 0.0
var _speed := 0.0
var _doll: Node3D


## O boneco vestido, de frente para +z.
static func dress(who: Dictionary) -> Node3D:
	var n := Models.make("boneco")
	for i in CHAPEUS.size():
		(n.find_child("chapeu_%d*" % i, true, false) as Node3D).visible = i == who.chapeu
	for i in range(1, BARBAS.size()):
		(n.find_child("barba_%d*" % i, true, false) as Node3D).visible = i == who.get("barba", 0)
	for i in range(1, OCULOS.size()):
		(n.find_child("oculos_%d*" % i, true, false) as Node3D).visible = i == who.get("oculos", 0)
	Models.dye(n, CORES[who.cor])
	Models.dye(n, MACACOES[who.get("macacao", 0)], ["jeans", "jeans2"])
	Models.dye(n, Color(PELOS[who.chapeu]), ["pelo"])
	face(n, "abre", "sorri")
	for hand: String in MAOS:
		for side in ["e", "d"]:
			(n.find_child("mao_%s_%s*" % [hand, side], true, false) as Node3D).visible = hand == "aberta"
	return n


static func hat_open(i: int) -> bool:
	return not PREMIO.has(i) or Feats.done.has(PREMIO[i])


static func face(n: Node3D, eyes: String, mouth: String) -> void:
	for id: String in ["abre", "fecha", "ri"]:
		(n.find_child("olhos_%s*" % id, true, false) as Node3D).visible = id == eyes
	for id: String in ["sorri", "ri", "triste", "o"]:
		(n.find_child("boca_%s*" % id, true, false) as Node3D).visible = id == mouth


## Um passo: a coxa vai e vem e o joelho dobra na perna que está voltando. `legs` é [coxa, coxa, canela, canela].
static func stride(legs: Array, phase: float, much: float) -> void:
	for i in 2:
		var a := phase * PI + PI * i
		legs[i].rotation.x = sin(a) * 0.7 * much
		legs[i + 2].rotation.x = (0.12 + 0.95 * maxf(0.0, cos(a))) * much


func _ready() -> void:
	add_child(_body)
	var model := dress(look)
	model.rotation.y = PI
	_body.add_child(model)
	_head = model.find_child("cabeca*", true, false)
	_trunk = model.find_child("tronco*", true, false)
	for n: String in ["perna_e*", "perna_d*"]:
		_legs.append(model.find_child(n, true, false))
	for n: String in ["canela_e*", "canela_d*"]:
		_shins.append(model.find_child(n, true, false))
	# No modelo, que olha para +z, o lado "d" fica à esquerda da pessoa.
	for side: String in ["d", "e"]:
		_arms.append(model.find_child("ombro_%s*" % side, true, false))
		_fores.append(model.find_child("ante_%s*" % side, true, false))
		_shoulders.append(_arms[-1].position)
		var hands := {}
		for id: String in MAOS:
			hands[id] = model.find_child("mao_%s_%s*" % [id, side], true, false)
		_palms.append(hands)
	for n: String in ["olhos_abre", "olhos_fecha", "olhos_ri", "pupilas", "boca_sorri", "boca_ri", "boca_triste", "boca_o", "testa_e", "testa_d"]:
		_parts[n] = model.find_child(n + "*", true, false)
		_parts[n].set_meta("casa", _parts[n].position)
	_jet = Models.put(_trunk, "jato", Vector3(0, 0.38, -0.23))
	_flame = Fx.flame()
	_flame.position = Vector3(0, 0.8, 0.37)
	_body.add_child(_flame)
	_eyes.position.y = 1.55
	_body.add_child(_eyes)
	_hands.far = true
	_hands.color = CORES[look.cor]
	_eyes.add_child(_hands)
	_lamp.light_color = Color(1.0, 0.93, 0.8)
	_lamp.spot_range = 14.0
	_lamp.spot_angle = 40.0
	_lamp.light_energy = 1.4
	_lamp.light_cull_mask = ~2
	_eyes.add_child(_lamp)
	_tag = Station.plate(self, look.nome, Vector3(0, 2.42, 0), 0.0035)
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tag.no_depth_test = true   # dá para achar o amigo através da terra
	_tag.fixed_size = false
	_refresh_jet()
	Game.changed.connect(_refresh_jet)


func _refresh_jet() -> void:
	_jet.visible = Game.owned.has("jato")


## Desaba feito boneco de pano e levanta sozinho.
func flop(push: Vector3) -> void:
	if limp > 0.0:
		return
	act("")
	limp = 2.4
	Sfx.play("pancada", 0.5 * clampf(1.0 - position.distance_to(get_viewport().get_camera_3d().global_position) / 25.0, 0.0, 1.0))
	_eyes.hide()   # solta a ferramenta
	for i in 2:
		_arms[i].scale = Vector3.ONE
		_fores[i].show()
	_face("fecha", "o", Vector2(0.6, 0.8))
	_doll = Doll.make(get_parent(), _body, push)
	_body.hide()


func _stand_up() -> void:
	_doll.queue_free()
	_doll = null
	position = goal
	_body.show()
	_eyes.show()


## Começa um gesto, ou para com "". A ferramenta some da mão enquanto ele dura.
func act(id: String) -> void:
	emote = id
	_emote_t = 0.0
	met = -1.0
	partner = null
	_eyes.visible = id == "" and limp <= 0.0
	if _show:
		_show.queue_free()
		_show = null
	if id == "":
		_body.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)
		_trunk.rotation = Vector3.ZERO
		_head.rotation = Vector3.ZERO
		for i in 2:
			_arms[i].position = _shoulders[i]
			_hand(i, "aberta")
		_refresh_jet()
		return
	_show = Node3D.new()
	match id:
		"viva":
			_show.add_child(Fx.party())
		"choro":
			for side: float in [-1.0, 1.0]:
				_show.add_child(Fx.tears(Vector3(side * 0.15, 0.24, 0.24), side))
			_head.add_child(_show)
			return
		"soneca":
			for i in 3:
				var z := Station.plate(_show, "Z", Vector3.ZERO, 0.004)
				z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_show)


func _perform(delta: float) -> void:
	var before := _emote_t
	var since := met
	_emote_t += delta
	if met >= 0.0:
		met += delta
	elif Emote.TODOS[emote].has("dupla"):
		_look_for_pair()
	if Emote.over(emote, _emote_t, met):
		act("")
		return
	var p := Emote.pose(emote, _emote_t, pitch, met)
	if emote == "toca" and since < Emote.BATE and met >= Emote.BATE:
		_heard("palma", 25.0)
		var bits := Fx.party()
		bits.one_shot = true
		bits.position = Basis(Vector3.UP, yaw) * Vector3(0, 1.6, -0.35)
		_show.add_child(bits)
	if emote == "palmas" and int(before / Emote.PALMA) != int(_emote_t / Emote.PALMA):
		_heard("palma", 20.0)
	# Dobrar os joelhos abaixa o quadril, para o pé continuar no chão.
	var bend := COXA * (1.0 - cos(p.agacha * 1.15)) + CANELA * (1.0 - cos(p.agacha * 0.85))
	_body.position = Vector3(0, p.sobe - bend + p.deita * 0.32, 0)
	_body.basis = Basis.from_euler(Vector3(p.deita * PI / 2.0, yaw + p.gira, 0)) * Basis.from_scale(Vector3(1.0 - p.mola * 0.5, 1.0 + p.mola, 1.0 - p.mola * 0.5))
	_trunk.rotation = p.tronco
	_head.rotation = p.cabeca
	_jet.visible = Game.owned.has("jato") and p.deita < 0.3   # ninguém dorme em cima do foguete
	for i in 2:
		_legs[i].rotation.x = p.pernas[i] - p.agacha * 1.15
		_shins[i].rotation.x = p.joelhos[i] + p.agacha * 2.0
		_arms[i].position = _shoulders[i] + Vector3(0, p.ombros, 0)
		var id := "esq" if i == 0 else "dir"
		_hand(i, p["mao_" + id])
		_reach(i, p[id], p["cot_" + id], p["palma_" + id], p["dedos_" + id])
	_face(p.olhos, p.boca, p.testa, p.olhar)
	match emote:
		"soneca":
			for i in 3:
				var z := _show.get_child(i) as Label3D
				var k := fmod(_emote_t * 0.4 + i / 3.0, 1.0)
				z.visible = _emote_t > 1.8
				z.position = Basis(Vector3.UP, yaw) * Vector3(0.12 * sin(k * 7.0) + 0.15, 0.75 + k * 0.7, 1.35)
				z.scale = Vector3.ONE * (0.35 + 0.9 * k) * smoothstep(1.0, 0.85, k)
		"viva":
			_show.position = Vector3.UP * 2.0


## Alguém por perto fazendo o mesmo gesto? Cada computador descobre sozinho.
func _look_for_pair() -> void:
	for n in get_parent().get_children():
		var a := n as Avatar
		if a and a != self and a.emote == emote and a.limp <= 0.0 and a.met < 0.0 and a.position.distance_to(position) < PERTO:
			for pair: Array in [[self, a], [a, self]]:
				pair[0].met = 0.0
				pair[0].partner = pair[1]
				pair[0].spot = (position + a.position) / 2.0
			return


## Som do gesto, mais baixo de longe.
func _heard(id: String, far: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam and get_viewport() == get_tree().root:   # o ensaio dentro da roda é mudo
		Sfx.play(id, 0.5 * clampf(1.0 - position.distance_to(cam.global_position) / far, 0.0, 1.0))


func _hand(i: int, id: String) -> void:
	for n: String in _palms[i]:
		_palms[i][n].visible = n == id


## Leva o pulso até `to`, a partir do ombro, dobrando o cotovelo para o lado de `pole`. x sempre para fora do corpo.
func _reach(i: int, to: Vector3, pole: Vector3, palm: Vector3, fingers := Vector3.ZERO) -> void:
	var out := Vector3(signf(_shoulders[i].x), 1, 1)
	to *= out
	var far := clampf(to.length(), 0.12, BRACO + ANTE - 0.004)
	var dir := to.normalized()
	var side := pole * out
	side = (side - dir * side.dot(dir)).normalized()
	var along := (BRACO * BRACO + far * far - ANTE * ANTE) / (2.0 * far)
	var elbow := dir * along + side * sqrt(maxf(0.0, BRACO * BRACO - along * along))
	var fore := dir * far - elbow
	var up := _aim(elbow, palm * out, out.x)
	var low := _aim(fore, palm * out, out.x)
	_arms[i].basis = up
	_fores[i].show()
	_fores[i].basis = up.inverse() * low
	var hand := _aim(fingers * out, palm * out, out.x) if fingers != Vector3.ZERO else low
	for n: Node3D in _palms[i].values():
		n.basis = low.inverse() * hand


## Peça que nasce apontada para -y, com a palma virada para o corpo: gira até `way`, com a palma para `palm`.
static func _aim(way: Vector3, palm: Vector3, side: float) -> Basis:
	var y := -way.normalized()
	var x := -palm * side
	x -= y * x.dot(y)
	if x.length() < 0.05:
		x = Vector3.BACK.cross(y) if absf(y.z) < 0.9 else Vector3.RIGHT
	x = x.normalized()
	return Basis(x, y, x.cross(y))


## Liga o ombro ao cotovelo que a ferramenta pede, esticando.
func _stretch(i: int, way: Vector3) -> void:
	_fores[i].hide()
	_arms[i].basis = Basis(Quaternion(Vector3.DOWN, way.normalized())) * Basis.from_scale(Vector3(1, clampf(way.length() / BRACO, 0.55, 2.0), 1))


func _face(eyes: String, mouth: String, brow := Vector2.ZERO, gaze := Vector2.ZERO) -> void:
	if eyes == "abre" and _blink < 0.11:
		eyes = "fecha"
	for id: String in ["abre", "fecha", "ri"]:
		_parts["olhos_" + id].visible = id == eyes
	for id: String in ["sorri", "ri", "triste", "o"]:
		_parts["boca_" + id].visible = id == mouth
	_parts.pupilas.position = _parts.pupilas.get_meta("casa") + Vector3(gaze.x * 0.02, gaze.y * 0.022, 0)
	for side: String in ["e", "d"]:
		var b: Node3D = _parts["testa_" + side]
		b.position = b.get_meta("casa") + Vector3(0, brow.x * 0.014, 0)
		b.rotation.z = -brow.y * 0.42 * signf(b.position.x)


func _process(delta: float) -> void:
	if limp > 0.0:
		limp -= delta
		_doll.goal = goal
		if limp <= 0.0:
			_stand_up()
	var before := position
	position = goal if position.distance_to(goal) > 6.0 else position.lerp(goal, 1.0 - exp(-14.0 * delta))
	var step := position - before
	_speed = lerpf(_speed, Vector2(step.x, step.z).length() / maxf(delta, 0.001), 1.0 - exp(-10.0 * delta))
	_walk += Vector2(step.x, step.z).length() / 1.6
	_label()
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(1.8, 5.0)
	if emote != "":
		_flame.emitting = false
		_lamp.visible = false
		_perform(delta)
		return
	_body.rotation.y = lerp_angle(_body.rotation.y, yaw, 1.0 - exp(-14.0 * delta))
	var tilt := clampf(pitch, -0.75, 0.6)
	_eyes.rotation.x = lerpf(_eyes.rotation.x, tilt, 1.0 - exp(-12.0 * delta))
	_head.rotation.x = -_eyes.rotation.x * 0.7
	var info: Dictionary = Balance.FERRAMENTAS[tool]
	if digging or _swing >= 0.0:
		_swing += delta / info.golpe
		if _swing >= 1.0:
			_swing = 0.0 if digging else -1.0
	_hands.show_tool(tool)
	var pace := clampf(_speed / 4.0, 0.0, 1.3)
	_hands.pose(_swing, info.impacto, _walk, pace, delta)
	stride(_legs + _shins, _walk, pace)
	_body.position.y = -0.035 * pace * absf(sin(_walk * PI))
	var now := Time.get_ticks_msec() * 0.001
	_trunk.scale = Vector3.ONE * (1.0 + 0.008 * sin(now * 2.1))   # respira
	var hard := digging or _swing >= 0.0
	_face("abre", "o" if flying else ("triste" if hard and _swing > info.impacto * 0.6 and _swing < info.impacto + 0.25 else "sorri"), Vector2(1.2, 0.0) if flying else (Vector2(-0.5, -0.9) if hard else Vector2.ZERO))
	for i in 2:
		if flying:
			_legs[i].rotation.x = 0.35 + 0.1 * sin(now * 10.0 + i)
			_shins[i].rotation.x = 0.3
		# O braço liga o ombro ao cotovelo que a mão pede; a mão livre balança com o passo.
		var elbow := _hands.elbow_at(i == 0)
		if elbow != Vector3.INF:
			_stretch(i, _trunk.global_transform.affine_inverse() * elbow - _arms[i].position)
		elif flying:
			_reach(i, Vector3(0.36, -0.3 + 0.03 * sin(now * 9.0), 0.0), Vector3(0.3, 0, -1), Vector3(0, -1, 0))
		else:
			_reach(i, Emote.REPOUSO + Vector3(0.0, 0.04 * pace, 0.3 * sin(_walk * PI + PI * i) * -pace), Vector3(0.4, -0.2, -1), Vector3(-1, 0, 0))
	_flame.emitting = flying
	_lamp.visible = lit


func _label() -> void:
	var cam := get_viewport().get_camera_3d()
	var far := position.distance_to(cam.global_position) if cam else 0.0
	_tag.text = look.nome if far < 12.0 else "%s, %d m" % [look.nome, far]
	_tag.pixel_size = 0.0028 * clampf(far / 7.0, 0.7, 9.0)
