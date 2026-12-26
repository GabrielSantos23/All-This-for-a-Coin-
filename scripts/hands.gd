class_name Hands
extends Node3D
## Mãos e ferramenta na frente da câmera, com a animação do golpe.

const REST := {"colher": Vector3(0.24, -0.23, -0.5), "pa": Vector3(0.27, -0.3, -0.55),
	"picareta": Vector3(0.27, -0.32, -0.5), "britadeira": Vector3(0.2, -0.36, -0.62)}
const SKIN := Color(0.86, 0.62, 0.46)
const SLEEVE := Color(0.24, 0.38, 0.55)

var sway := Vector2.ZERO
var _shown := ""
var _drop := 0.0          # 1 = abaixada, ao trocar de ferramenta


func show_tool(id: String) -> void:
	if id == _shown:
		return
	_shown = id
	_drop = 1.0
	for c in get_children():
		remove_child(c)
		c.queue_free()
	match id:
		"colher": _spoon()
		"pa": _shovel()
		"picareta": _pick()
		"britadeira": _hammer()
	for c in find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _fist(at: Vector3, elbow: Vector3) -> void:
	var skin := Shape.mat(SKIN, 0.0, true)
	Shape.add(self, Shape.box(Vector3(0.075, 0.06, 0.085)), skin, at)
	for i in 4:
		Shape.add(self, Shape.box(Vector3(0.022, 0.026, 0.035)), skin, at + Vector3(-0.044, 0.018 - i * 0.019, -0.012), Vector3(0, 0, 0.1))
	Shape.add(self, Shape.box(Vector3(0.05, 0.022, 0.024)), skin, at + Vector3(-0.018, 0.04, -0.02), Vector3(0, 0.4, 0))
	var way := elbow - at
	var arm := Shape.add(self, Shape.rod(0.05, 0.038, way.length(), 7), Shape.mat(SLEEVE, 0.0, true), at + way * 0.58)
	arm.quaternion = Quaternion(Vector3.DOWN, way.normalized())


func _spoon() -> void:
	var steel := Shape.mat(Color(0.82, 0.82, 0.84), 0.4, true)
	Shape.add(self, Shape.box(Vector3(0.016, 0.008, 0.2)), steel, Vector3(-0.01, 0.01, -0.12))
	Shape.add(self, Shape.ball(0.034, 0.03, 10), steel, Vector3(-0.01, 0.012, -0.245)).scale.z = 1.45
	_fist(Vector3(0, 0, 0), Vector3(0.12, -0.2, 0.34))


func _shovel() -> void:
	var wood := Shape.mat(Color(0.62, 0.42, 0.23), 0.0, true)
	var steel := Shape.mat(Color(0.6, 0.6, 0.62), 0.3, true)
	Shape.add(self, Shape.rod(0.017, 0.017, 0.72), wood, Vector3(-0.02, 0.0, -0.12), Vector3(PI / 2.0, 0, 0))
	Shape.add(self, Shape.box(Vector3(0.12, 0.024, 0.024)), wood, Vector3(-0.02, 0.0, 0.25))
	Shape.add(self, Shape.box(Vector3(0.19, 0.014, 0.2)), steel, Vector3(-0.02, -0.004, -0.55))
	var tip := PrismMesh.new()
	tip.size = Vector3(0.19, 0.09, 0.014)
	Shape.add(self, tip, steel, Vector3(-0.02, -0.004, -0.695), Vector3(-PI / 2.0, 0, 0))
	_fist(Vector3(0, 0, 0.14), Vector3(0.16, -0.22, 0.45))
	_fist(Vector3(-0.02, 0, -0.22), Vector3(-0.34, -0.3, 0.2))


func _pick() -> void:
	var wood := Shape.mat(Color(0.5, 0.31, 0.17), 0.0, true)
	var steel := Shape.mat(Color(0.46, 0.47, 0.5), 0.3, true)
	Shape.add(self, Shape.rod(0.021, 0.019, 0.74), wood, Vector3(-0.02, 0.0, -0.14), Vector3(PI / 2.0, 0, 0))
	Shape.add(self, Shape.box(Vector3(0.06, 0.08, 0.075)), steel, Vector3(-0.02, 0.0, -0.5))
	# Duas pontas curvas, uma para cima e outra para baixo.
	for side: float in [-1.0, 1.0]:
		Shape.add(self, Shape.box(Vector3(0.036, 0.13, 0.05)), steel, Vector3(-0.02, side * 0.09, -0.49), Vector3(side * 0.18, 0, 0))
		var tip := Shape.add(self, Shape.rod(0.032, 0.0, 0.14, 4), steel, Vector3(-0.02, side * 0.21, -0.455), Vector3(side * 0.36, 0, 0))
		tip.scale.y = side
	_fist(Vector3(0, 0, 0.14), Vector3(0.16, -0.22, 0.45))
	_fist(Vector3(-0.02, 0, -0.2), Vector3(-0.34, -0.3, 0.2))


func _hammer() -> void:
	var body := Shape.mat(Color(0.93, 0.66, 0.13), 0.0, true)
	var dark := Shape.mat(Color(0.16, 0.16, 0.18), 0.0, true)
	var steel := Shape.mat(Color(0.62, 0.62, 0.65), 0.3, true)
	var tilt := Vector3(PI / 2.0 - 0.25, 0, 0)
	var axis := Vector3.UP.rotated(Vector3.RIGHT, tilt.x) * -1.0
	Shape.add(self, Shape.rod(0.075, 0.085, 0.3, 8), body, Vector3.ZERO, tilt)
	Shape.add(self, Shape.rod(0.09, 0.09, 0.05, 8), dark, axis * 0.02, tilt)
	Shape.add(self, Shape.rod(0.045, 0.06, 0.12, 8), dark, axis * 0.2, tilt)
	Shape.add(self, Shape.rod(0.006, 0.026, 0.34, 6), steel, axis * 0.42, tilt)
	Shape.add(self, Shape.rod(0.02, 0.02, 0.44, 6), dark, axis * -0.17, Vector3(0, 0, PI / 2.0))
	_fist(axis * -0.17 + Vector3(0.17, 0, 0), Vector3(0.36, -0.2, 0.42))
	_fist(axis * -0.17 + Vector3(-0.17, 0, 0), Vector3(-0.36, -0.2, 0.42))


## `t` vai de 0 a 1 ao longo do golpe; -1 = parado. `hit` é o instante do impacto.
func pose(t: float, hit: float, walk: float, moving: float, delta: float) -> void:
	_drop = move_toward(_drop, 0.0, delta * 4.0)
	sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta))
	var wind := 0.0      # recuo antes de bater
	var strike := 0.0    # avanço no impacto
	var scoop := 0.0     # giro de quem arranca a terra
	if t >= 0.0 and _shown == "britadeira":
		strike = 0.3 + 0.35 * sin(t * PI)   # encosta e martela
	elif t >= 0.0:
		var ready_at := hit * 0.6
		wind = smoothstep(0.0, ready_at, t) * (1.0 - smoothstep(ready_at, hit, t))
		strike = smoothstep(ready_at, hit, t) * (1.0 - smoothstep(hit + 0.1, 1.0, t))
		scoop = smoothstep(hit, hit + 0.2, t) * (1.0 - smoothstep(0.75, 1.0, t))
	var big := {"colher": 1.0, "pa": 1.9, "picareta": 2.6, "britadeira": 0.8}[_shown] as float
	position = REST[_shown] + Vector3(cos(walk * PI) * 0.007, absf(sin(walk * PI)) * -0.01, 0) * moving
	position += Vector3(0, 0.035, 0.055) * wind * big + Vector3(-0.07, -0.02, -0.15) * strike * big + Vector3(0, 0.05, 0.03) * scoop * big
	position += Vector3(sway.x, sway.y, 0) * 0.0006
	position.y -= _drop * 0.4
	rotation = Vector3(0.12, 0.16 if _shown != "britadeira" else 0.05, 0.0) + Vector3(0.3, 0, 0) * wind * big + Vector3(-0.38, 0.06, 0) * strike + Vector3(0.4, 0, -0.35) * scoop
