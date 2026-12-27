class_name Ladder
extends Node3D
## Escada de corda pendurada na ponte. Desce sozinha conforme o buraco afunda.

const AT := Vector3(0, 0, -0.95)
const EXIT := Vector3(0, 0.16, -2.5)
const STEP := 0.32

var terrain: Terrain
var bottom := 0.0
var _goal := 0.0
var _rungs := MultiMeshInstance3D.new()
var _ropes: Array[MeshInstance3D] = []


func _ready() -> void:
	var wood := Shape.mat(Color(0.6, 0.42, 0.24))
	# Ponte presa ao gramado: cavar embaixo dela não isola o jogador.
	for i in 13:
		Shape.add(self, Shape.box(Vector3(2.0, 0.06, 0.47)), wood, Vector3(0, 0.09, -8.0 + i * 0.5))
	for x: float in [-0.7, 0.7]:
		Shape.add(self, Shape.box(Vector3(0.12, 0.14, 7.4)), wood, Vector3(x, -0.01, -5.4))
		Shape.add(self, Shape.rod(0.06, 0.05, 1.0), wood, Vector3(x, 0.6, -1.85))
	Shape.solid(self, Vector3(2.0, 0.12, 6.6), Vector3(0, 0.06, -5.0))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var rung := Shape.box(Vector3(0.44, 0.045, 0.06))
	rung.material = wood
	mm.mesh = rung
	mm.instance_count = ceili((0.1 - Terrain.BOTTOM) / STEP)   # até o fundo do mundo; a escada só mostra mais ou menos
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, AT + Vector3(0, -0.05 - i * STEP, 0)))
	_rungs.multimesh = mm
	add_child(_rungs)
	var rope := Shape.mat(Color(0.78, 0.68, 0.48))
	for x: float in [-0.2, 0.2]:
		var r := Shape.add(self, Shape.rod(0.014, 0.014, 1.0, 5), rope, AT + Vector3(x, 0, 0))
		_ropes.append(r)
		var hook := Shape.add(self, Shape.rod(0.014, 0.014, 1.25, 5), rope, Vector3(x, 0.47, -1.35))
		hook.rotation.x = -0.7
	_redraw()


func restore(depth: float) -> void:
	bottom = depth
	_goal = depth
	_redraw()


## O jogador cavou em `at`: se for perto, a escada desce até lá.
func follow(at: Vector3) -> void:
	if Vector2(at.x - AT.x, at.z - AT.z).length() < 2.4:
		_goal = minf(_goal, at.y)


func _physics_process(_delta: float) -> void:
	if bottom <= _goal + 0.1:
		return
	# Abre o próprio poço aos poucos, para nunca ficar presa atrás de terra.
	bottom = maxf(bottom - 0.12, _goal)
	terrain.dig(Vector3(AT.x, bottom + 0.2, AT.z + 0.15), 0.75, 50.0)
	if bottom <= _goal + 0.1:   # abriu para uma caverna? desce até o chão dela
		var ground := terrain.floor_below(AT.x, AT.z + 0.15, bottom)
		if ground < bottom - 1.5:   # menos que isso é só o que ela mesma acabou de abrir
			_goal = ground
	_redraw()


func touches(p: Vector3) -> bool:
	return Vector2(p.x - AT.x, p.z - AT.z).length() < 0.95 and p.y > bottom - 0.8 and p.y < 0.6 and bottom < -0.3


func _redraw() -> void:
	var length := 0.1 - bottom
	for r in _ropes:
		r.scale.y = length
		r.position.y = 0.1 - length / 2.0
	_rungs.multimesh.visible_instance_count = mini(int(length / STEP), _rungs.multimesh.instance_count)
