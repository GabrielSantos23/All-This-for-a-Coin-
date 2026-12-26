class_name Hands
extends Node3D
## Mãos e ferramenta na frente da câmera, com a animação do golpe.

## Cada pose é [posição, giro]; no giro, z rola a ferramenta em volta do cabo.
const POSES := {
	"colher": {"pronta": [Vector3(0.25, -0.25, -0.5), Vector3(0.75, 0.3, 0.15)], "recuo": [Vector3(0.27, -0.2, -0.45), Vector3(1.15, 0.3, 0.15)],
		"bate": [Vector3(0.15, -0.2, -0.6), Vector3(0.05, 0.25, 0.1)], "tira": [Vector3(0.18, -0.2, -0.54), Vector3(0.7, 0.4, -0.5)]},
	"pa": {"pronta": [Vector3(0.32, -0.33, -0.5), Vector3(0.62, 0.42, 0.12)], "recuo": [Vector3(0.38, -0.27, -0.33), Vector3(0.85, 0.4, 0.1)],
		"bate": [Vector3(0.2, -0.3, -0.72), Vector3(0.12, 0.25, 0.05)], "tira": [Vector3(0.26, -0.24, -0.56), Vector3(0.7, 0.45, -0.55)]},
	"picareta": {"pronta": [Vector3(0.3, -0.38, -0.5), Vector3(0.85, 0.25, -1.0)], "recuo": [Vector3(0.36, -0.22, -0.4), Vector3(1.5, 0.1, -0.9)],
		"bate": [Vector3(0.16, -0.28, -0.62), Vector3(0.05, 0.22, -0.35)], "tira": [Vector3(0.22, -0.3, -0.54), Vector3(0.45, 0.25, -0.7)]},
	"britadeira": {"pronta": [Vector3(0.3, -0.3, -0.42), Vector3(0.1, 0.3, 0.1)], "bate": [Vector3(0.27, -0.29, -0.5), Vector3(0.08, 0.28, 0.08)]},
}
const COTOVELOS := {"braco_d": Vector3(0.5, -0.75, 0.05), "braco_e": Vector3(-0.42, -0.75, -0.05)}

var sway := Vector2.ZERO
var _arms := {}           # peça: cotovelo, no espaço da câmera
var _shown := ""
var _drop := 0.0          # 1 = abaixada, ao trocar de ferramenta


func _ready() -> void:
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
	var model := Models.make(id, true)
	add_child(model)
	for g: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		g.layers = 2   # a luz própria das mãos só enxerga esta camada
	_arms.clear()
	for n: String in COTOVELOS:
		var arm := model.find_child(n + "*") as Node3D
		if arm:
			_arms[arm] = COTOVELOS[n]


## `t` vai de 0 a 1 ao longo do golpe; -1 = parado. `hit` é o instante do impacto.
func pose(t: float, hit: float, walk: float, moving: float, delta: float) -> void:
	_drop = move_toward(_drop, 0.0, delta * 4.0)
	sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta))
	var p: Dictionary = POSES[_shown]
	var now := Transform3D(Basis.from_euler(p.pronta[1]), p.pronta[0])
	if t >= 0.0 and _shown == "britadeira":   # encosta e martela
		now = _mix(now, p.bate, 0.6 + 0.4 * sin(t * PI))
		now.origin += now.basis.z * 0.018 * sin(t * PI * 2.0)
	elif t >= 0.0:
		var ready_at := hit * 0.6
		now = _mix(now, p.recuo, smoothstep(0.0, ready_at, t))
		now = _mix(now, p.bate, smoothstep(ready_at, hit, t))
		now = _mix(now, p.tira, smoothstep(hit + 0.04, hit + 0.24, t))
		now = _mix(now, p.pronta, smoothstep(0.72, 1.0, t))
	now.origin += Vector3(cos(walk * PI) * 0.007, absf(sin(walk * PI)) * -0.01, 0) * moving + Vector3(sway.x, sway.y, 0) * 0.0006
	now.origin.y -= _drop * 0.5
	transform = now
	for arm: Node3D in _arms:
		var at := now * arm.position
		arm.basis = now.basis.inverse() * Basis.looking_at(_arms[arm] + Vector3.DOWN * _drop * 0.5 - at, Vector3.BACK)


func _mix(from: Transform3D, to: Array, k: float) -> Transform3D:
	return from.interpolate_with(Transform3D(Basis.from_euler(to[1]), to[0]), k)
