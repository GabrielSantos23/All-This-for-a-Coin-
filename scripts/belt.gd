class_name Belt
extends Node3D
## Esteira do elevador até a banca de venda, toda apoiada no gramado fora do buraco.

const Y := 0.75
const SPEED := 5.0

var _path := Curve3D.new()
var _lumps := MultiMeshInstance3D.new()
var _runs: Array[float] = []     # distância da frente de cada carga
var _cargos: Array[Dictionary] = []

signal arrived(cargo: Dictionary)


static func route(column: Vector2) -> Array[Vector3]:
	var side := signf(column.x)
	return [Vector3(side * 9.4, Y, column.y + 1.3), Vector3(side * 9.4, Y, -11.6), Vector3(-2.6, Y, -11.6), Vector3(-2.6, Y, -10.6)]


func setup(column: Vector2, material: Material = null) -> void:
	var points := route(column)
	var rubber := material if material else Shape.mat(Color(0.2, 0.2, 0.23))
	var steel := material if material else Shape.mat(Color(0.86, 0.55, 0.16))
	for i in points.size():
		_path.add_point(points[i])
		if i == 0:
			continue
		var way := points[i] - points[i - 1]
		var angle := atan2(way.x, way.z)
		var mid := (points[i] + points[i - 1]) / 2.0
		var length := way.length() + 0.6
		Shape.add(self, Shape.box(Vector3(0.6, 0.06, length)), rubber, mid, Vector3(0, angle, 0))
		for s: float in [-0.34, 0.34]:
			Shape.add(self, Shape.box(Vector3(0.06, 0.16, length)), steel, mid + Vector3(cos(angle), 0, -sin(angle)) * s, Vector3(0, angle, 0))
		for k in int(way.length() / 2.0) + 1:
			var at := points[i - 1] + way.normalized() * minf(k * 2.0, way.length())
			Shape.add(self, Shape.box(Vector3(0.5, Y, 0.08)), steel, Vector3(at.x, Y / 2.0 - 0.04, at.z), Vector3(0, angle, 0))
	if material:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var lump := Shape.ball(0.2, 0.3, 6)
	lump.material = Shape.mat(Terrain.COLORS[0])
	mm.mesh = lump
	_lumps.multimesh = mm
	add_child(_lumps)


func send(cargo: Dictionary) -> void:
	_runs.append(0.0)
	_cargos.append(cargo)


## Cargas ainda a caminho, para o jogo salvo não perder nenhuma.
func pending() -> Array[Dictionary]:
	return _cargos


func _process(delta: float) -> void:
	if _path.point_count == 0 or _lumps.multimesh == null:
		return
	var length := _path.get_baked_length()
	for i in range(_runs.size() - 1, -1, -1):
		_runs[i] += SPEED * delta
		if _runs[i] >= length:
			var cargo := _cargos[i]
			_runs.remove_at(i)
			_cargos.remove_at(i)
			arrived.emit(cargo)
	_lumps.multimesh.instance_count = _runs.size() * 8
	var n := 0
	for run in _runs:
		for k in 8:
			var d := maxf(run - k * 0.42, 0.0)
			_lumps.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, k * 1.7).scaled(Vector3.ONE * (0.8 + (k % 3) * 0.2)), _path.sample_baked(d) + Vector3.UP * 0.12))
			n += 1
