class_name Hands
extends Node3D
## Mãos e ferramenta na frente da câmera, com a animação do golpe.

## Cada pose é [posição, giro]; no giro, z rola a ferramenta em volta do cabo.
const POSES := {
	"colher": {"pronta": [Vector3(0.27, -0.29, -0.52), Vector3(1.05, 0.65, 0.2)], "recuo": [Vector3(0.29, -0.23, -0.47), Vector3(1.35, 0.6, 0.1)],
		"bate": [Vector3(0.19, -0.24, -0.62), Vector3(0.55, 0.45, 0.25)], "tira": [Vector3(0.21, -0.23, -0.56), Vector3(0.95, 0.65, -0.2)]},
	"pa": {"pronta": [Vector3(0.36, -0.36, -0.42), Vector3(0.45, 0.4, 0.1)], "recuo": [Vector3(0.4, -0.3, -0.3), Vector3(0.6, 0.4, 0.1)],
		"bate": [Vector3(0.25, -0.33, -0.62), Vector3(0.05, 0.25, 0.05)], "tira": [Vector3(0.3, -0.3, -0.48), Vector3(0.55, 0.45, -0.45)]},
	"picareta": {"pronta": [Vector3(0.16, -0.3, -0.52), Vector3(0.75, -0.3, -1.25)], "recuo": [Vector3(0.24, -0.13, -0.42), Vector3(1.75, -0.5, -0.8)],
		"bate": [Vector3(0.13, -0.27, -0.64), Vector3(0.15, 0.1, -0.45)], "tira": [Vector3(0.14, -0.27, -0.57), Vector3(0.55, -0.05, -0.7)]},
	"marreta": {"pronta": [Vector3(0.16, -0.3, -0.52), Vector3(0.75, -0.3, -1.25)], "recuo": [Vector3(0.24, -0.1, -0.4), Vector3(1.9, -0.5, -0.7)],
		"bate": [Vector3(0.13, -0.27, -0.64), Vector3(0.1, 0.1, -0.45)], "tira": [Vector3(0.14, -0.27, -0.57), Vector3(0.5, -0.05, -0.7)]},
	"macarico": {"pronta": [Vector3(0.3, -0.3, -0.42), Vector3(0.1, 0.24, 0.1)], "bate": [Vector3(0.27, -0.29, -0.48), Vector3(0.1, 0.16, 0.08)]},
	"laser": {"pronta": [Vector3(0.3, -0.3, -0.42), Vector3(0.1, 0.2, 0.08)], "bate": [Vector3(0.27, -0.29, -0.46), Vector3(0.1, 0.1, 0.06)]},
	"britadeira": {"pronta": [Vector3(0.3, -0.3, -0.42), Vector3(0.1, 0.3, 0.1)], "bate": [Vector3(0.27, -0.29, -0.5), Vector3(0.08, 0.28, 0.08)]},
}
const COTOVELOS := {"braco_d": Vector3(0.52, -0.66, -0.08), "braco_e": Vector3(-0.42, -0.55, -0.05)}
const DESLIZA := 0.14           # na picaretada, a mão da frente desce pelo cabo até encontrar a outra
const PULSO := deg_to_rad(24.0)   # o quanto o pulso dobra; além disso, é o cotovelo que se mexe

const ANTEBRACO := 0.3          # nos bonecos: a manga da primeira pessoa é comprida demais
const COTOVELO_LONGE := Vector3(0.46, -0.6, -0.16)
const AO_CENTRO := Vector3(-0.17, 0.0, -0.1)

var sway := Vector2.ZERO
var far := false          # true nos bonecos dos outros: luz do mundo e sem encolher a profundidade
var color := Color("2f7fc4")
var _arms := {}           # peça: cotovelo, no espaço da câmera
var _grip := 0.0          # onde a mão direita segura quando parada
var _shown := ""
var _beam: Node3D        # chama ou raio: só aparece trabalhando
var _elbows := {}         # "braco_e"/"braco_d": onde a manga termina, no mundo
var _drop := 0.0          # 1 = abaixada, ao trocar de ferramenta


func _ready() -> void:
	if far:
		return
	# Luz de desenho: no escuro das cavernas a ferramenta continua legível.
	var lamp := OmniLight3D.new()
	lamp.light_cull_mask = 2
	lamp.light_energy = 0.75
	lamp.light_color = Color("fff0d8")
	lamp.omni_range = 3.0
	lamp.omni_attenuation = 0.4
	lamp.position = Vector3(-0.7, 0.8, 0.2)
	add_sibling.call_deferred(lamp)


func show_tool(id: String) -> void:
	if id == _shown:
		return
	_shown = id
	_drop = 1.0
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var model := Models.make(id, not far)
	add_child(model)
	Models.dye(model, color)
	for g: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		g.layers = 1 if far else 2   # a luz própria das mãos só enxerga esta camada
	_beam = model.find_child("feixe*", true, false)
	_arms.clear()
	_elbows.clear()
	for n: String in COTOVELOS:
		var arm := model.find_child(n + "*") as Node3D
		if arm:
			_arms[arm] = COTOVELOS[n] if not far else COTOVELO_LONGE * Vector3(1.0 if n == "braco_d" else -1.0, 1, 1)
			arm.set_meta("lado", n)
			if n == "braco_d":
				_grip = (arm.get_parent() as Node3D).position.z


## `t` vai de 0 a 1 ao longo do golpe; -1 = parado. `hit` é o instante do impacto.
func pose(t: float, hit: float, walk: float, moving: float, delta: float) -> void:
	_drop = move_toward(_drop, 0.0, delta * 4.0)
	sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta))
	var p: Dictionary = POSES[_shown]
	var slide := 0.0
	var now := Transform3D(Basis.from_euler(p.pronta[1]), p.pronta[0])
	if t >= 0.0 and Balance.FERRAMENTAS[_shown].has("continua"):   # encosta e martela
		now = _mix(now, p.bate, 0.6 + 0.4 * sin(t * PI))
		now.origin += now.basis.z * 0.018 * sin(t * PI * 2.0)
	elif t >= 0.0:
		var ready_at := hit * 0.6
		var fall := pow(clampf(inverse_lerp(ready_at, hit, t), 0.0, 1.0), 2.0)   # acelera até bater
		slide = fall * (1.0 - smoothstep(0.72, 1.0, t))
		now = _mix(now, p.recuo, smoothstep(0.0, ready_at, t))
		now = _mix(now, p.bate, fall)
		now = _mix(now, p.tira, smoothstep(hit + 0.04, hit + 0.24, t))
		now = _mix(now, p.pronta, smoothstep(0.72, 1.0, t))
	if _beam:
		_beam.visible = t >= 0.0
		_beam.scale = Vector3(randf_range(0.8, 1.15), randf_range(0.8, 1.15), randf_range(0.9, 1.05))
	now.origin += Vector3(cos(walk * PI) * 0.007, absf(sin(walk * PI)) * -0.01, 0) * moving + Vector3(sway.x, sway.y, 0) * 0.0006
	now.origin.y -= _drop * 0.5
	if far and _arms.size() == 2:   # na câmera a ferramenta fica de lado; no corpo, na frente do peito
		now.origin += AO_CENTRO
	transform = now
	for arm: Node3D in _arms:
		# O braço sai do modelo reto com a mão: o meio da caixa dele dá a direção.
		var straight := (arm as MeshInstance3D).get_aabb().get_center().normalized()
		var hand := arm.get_parent() as Node3D
		var elbow: Vector3 = now.affine_inverse() * (_arms[arm] + Vector3.DOWN * _drop * 0.5)
		if hand.name.begins_with("mao_"):   # mão solta: gira em volta do cabo para o lado do cotovelo
			if hand.name.begins_with("mao_d"):
				hand.position.z = _grip + DESLIZA * slide
			var to := elbow - hand.position
			hand.rotation.z = Vector2(straight.x, straight.y).angle_to(Vector2(to.x, to.y))
			elbow = hand.transform.affine_inverse() * elbow
		var want := (elbow - arm.position).normalized()
		var bend := straight.angle_to(want)
		arm.quaternion = Quaternion(straight, straight.slerp(want, minf(1.0, PULSO * (2.5 if far else 1.0) / maxf(bend, 0.001))))
		if far:
			var box := (arm as MeshInstance3D).get_aabb()
			var length := box.get_support(straight).dot(straight)
			var k := ANTEBRACO / length - 1.0   # encolhe só ao longo do braço
			arm.basis = arm.basis * Basis(Vector3.RIGHT + straight * straight.x * k, Vector3.UP + straight * straight.y * k, Vector3.BACK + straight * straight.z * k)
			_elbows[arm.get_meta("lado")] = arm.global_transform * (straight * length)


## Veste outra cor na hora.
func wear(c: Color) -> void:
	color = c
	for n in get_children():
		Models.dye(n, c)


## Cotovelo no mundo, para o boneco ligar o ombro a ele; INF se essa mão está livre.
func elbow_at(left: bool) -> Vector3:
	return _elbows.get("braco_e" if left else "braco_d", Vector3.INF)


func _mix(from: Transform3D, to: Array, k: float) -> Transform3D:
	return from.interpolate_with(Transform3D(Basis.from_euler(to[1]), to[0]), k)
