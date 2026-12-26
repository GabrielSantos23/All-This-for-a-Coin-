class_name Belt
extends Node3D
## Esteira do elevador até a banca de venda, toda apoiada no gramado fora do buraco.

const Y := 0.75
const SPEED := 5.0

var _path := Curve3D.new()
var _lumps: MultiMeshInstance3D
var _runs: Array[float] = []     # distância da frente de cada carga
var _cargos: Array[Dictionary] = []

signal arrived(cargo: Dictionary)


static func route(column: Vector2) -> Array[Vector3]:
	var side := signf(column.x)
	return [Vector3(side * 9.4, Y, column.y + 1.3), Vector3(side * 9.4, Y, -11.6), Vector3(-2.6, Y, -11.6), Vector3(-2.6, Y, -10.6)]


## Com `ghost`, é só a prévia: tudo na cor dela e nada anda.
func setup(column: Vector2, ghost: Material = null) -> void:
	var points := route(column)
	var beds: Array[Transform3D] = []
	var legs: Array[Transform3D] = []
	for i in points.size():
		_path.add_point(points[i])
		if i == 0:
			continue
		var way := points[i] - points[i - 1]
		var turn := Basis(Vector3.UP, atan2(way.x, way.z))
		var n := ceili(way.length())
		var step := (way.length() + 0.3) / n   # passa um pouco da quina
		for k in n:
			beds.append(Transform3D(turn * Basis.from_scale(Vector3(1, 1, step)), points[i - 1] + way.normalized() * step * (k + 0.5)))
			if k % 2 == 0:
				legs.append(Transform3D(turn, points[i - 1] * Vector3(1, 0, 1) + way.normalized() * step * (k + 0.5)))
	Models.many(self, "esteira", beds)
	Models.many(self, "pe_esteira", legs)
	if ghost:
		Models.tint(self, ghost)
		return
	_lumps = Models.many(self, "torrao", [])


func send(cargo: Dictionary) -> void:
	if Net.on and not Net.guest:
		Net.belt_run.rpc()
	_runs.append(0.0)
	_cargos.append(cargo)


## Cargas ainda a caminho, para o jogo salvo não perder nenhuma.
func pending() -> Array[Dictionary]:
	return _cargos


func _process(delta: float) -> void:
	if _path.point_count == 0 or _lumps == null:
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
			_lumps.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, k * 1.7).scaled(Vector3.ONE * (0.8 + (k % 3) * 0.2)), _path.sample_baked(d)))
			n += 1
