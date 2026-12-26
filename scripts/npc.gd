class_name Npc
extends Node3D
## Vizinho no muro ou morador da cidade perdida: olha para você, faz a vida dele e conversa com E.

signal said(who: String, text: String)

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
var _line := 0
var _awake := 0.0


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
	if kind == "vizinho":
		body.position.y = HIDDEN


func _process(delta: float) -> void:
	_t += delta
	_talk = maxf(_talk - delta, 0.0)
	_rest -= delta
	_animate(delta)
	if kind == "vizinho" and _rest <= 0.0:
		_rest = 0.5
		_comment()


func _animate(delta: float) -> void:
	var gap := player.camera.global_position - _head.global_position
	if gap.length() < 45.0:
		var local := global_basis.inverse() * gap
		var yaw := clampf(atan2(local.x, local.z), -1.1, 1.1)
		var tilt := clampf(-atan2(local.y, Vector2(local.x, local.z).length()), -0.5, 0.55)
		var bob := sin(_t * 17.0) * 0.07 * minf(_talk * 3.0, 1.0)
		_face = _face.slerp(Basis.from_euler(Vector3(tilt * 0.8 + bob, yaw, sin(_t * 0.7) * 0.05)), 1.0 - exp(-7.0 * delta))
		_head.basis = _face
	if kind == "vizinho":
		var body := get_child(0) as Node3D
		_awake = move_toward(_awake, 1.0 if terrain.deepest > 1.0 else 0.0, delta * 1.6)
		body.position.y = lerpf(HIDDEN, 0.0, ease(_awake, 0.35)) + sin(_t * 1.6) * 0.015
		var sip := smoothstep(0.72, 0.8, fmod(_t / 9.0, 1.0)) * (1.0 - smoothstep(0.92, 1.0, fmod(_t / 9.0, 1.0))) * float(_talk <= 0.0)
		_arm.rotation = _arm.rotation.lerp(Vector3(-0.42 * sip, 0.3 * sip, 0), 1.0 - exp(-8.0 * delta))
	else:
		_arm.rotation = Vector3(sin(_t * 2.2) * 0.12, sin(_t * 2.2) * 0.4, 0) * float(_talk <= 0.0)


## Solta a fala mais nova que ainda não disse; as velhas perdem a graça e são puladas.
func _comment() -> void:
	var here := player.position.y > -1.0
	_under = 0.0 if here else _under + 0.5
	if not here and _under < SHOUT or _awake < 1.0:
		return
	var pick := -1
	for i in Texts.VIZINHO.size():
		if not Game.heard.has(i) and _reached(Texts.VIZINHO[i]):
			pick = i
	if pick < 0:
		return
	for i in pick + 1:
		if _reached(Texts.VIZINHO[i]):
			Game.heard[i] = true
	_line = pick
	_under = 0.0
	_rest = 9.0
	_speak("Vizinho" if here else "Vizinho, gritando lá de cima", Texts.VIZINHO[pick].fala)


func _reached(line: Dictionary) -> bool:
	if line.has("fim"):
		return Game.ended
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
	if kind == "vizinho":   # repete algo que já disse, da mais nova para trás
		var known: Array = Game.heard.keys()
		if known.is_empty():
			return
		known.sort()
		_line = known[posmod(known.find(_line) - 1, known.size())]
		_speak("Vizinho", Texts.VIZINHO[_line].fala)
	else:
		_speak("Morador", Texts.MORADOR[_line])
		_line = (_line + 1) % Texts.MORADOR.size()
