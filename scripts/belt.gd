class_name Belt
extends Node3D
## Esteira do elevador até a banca de venda, toda apoiada no gramado fora do buraco.

const Y := 0.75
const SPEED := 5.0
const TURN := 1.5           # raio das curvas
## Cada faixa da esteira: pontos do corte (x, altura) e cor. A borracha é a única que anda.
const PARTS := [
	[[-0.31, 0.0], [0.31, 0.0], [0.31, -0.08], [-0.31, -0.08]],
	[[-0.42, 0.12], [-0.31, 0.12], [-0.31, 0.06], [-0.42, 0.06]], [[0.31, 0.12], [0.42, 0.12], [0.42, 0.06], [0.31, 0.06]],
	[[-0.405, 0.06], [-0.315, 0.06], [-0.315, -0.12], [-0.405, -0.12]], [[0.315, 0.06], [0.405, 0.06], [0.405, -0.12], [0.315, -0.12]],
]
const PAINT := [Color.BLACK, Color("f58a2a"), Color("f58a2a"), Color("ffc02e"), Color("ffc02e")]

var _path := Curve3D.new()
var _lumps: MultiMeshInstance3D
var _runs: Array[float] = []     # distância da frente de cada carga
var _cargos: Array[Dictionary] = []

signal arrived(cargo: Dictionary)


static func route(column: Vector2) -> Array[Vector3]:
	var side := signf(column.x)
	return [Vector3(side * 9.4, Y, column.y + 1.3), Vector3(side * 9.4, Y, -11.9), Vector3(-3.15, Y, -11.9), Vector3(-3.15, Y, -10.45)]


## O caminho com as quinas arredondadas.
static func bend(points: Array[Vector3]) -> Array[Vector3]:
	var all: Array[Vector3] = [points[0]]
	for i in range(1, points.size() - 1):
		var a := points[i].direction_to(points[i - 1])
		var b := points[i].direction_to(points[i + 1])
		var r := minf(TURN, minf(points[i].distance_to(points[i - 1]), points[i].distance_to(points[i + 1])) * 0.95)
		var hub := points[i] + (a + b) * r
		for k in 11:   # quarto de círculo
			var t := k / 10.0 * PI / 2.0
			all.append(hub - b * r * cos(t) - a * r * sin(t))
	all.append(points[-1])
	return all


## Com `ghost`, é só a prévia: tudo na cor dela e nada anda.
func setup(column: Vector2, ghost: Material = null) -> void:
	var line := bend(route(column))
	for p in line:
		_path.add_point(p)
	var rubber := ShaderMaterial.new()
	rubber.shader = load("res://shaders/belt.gdshader")
	rubber.set_shader_parameter("speed", 2.2)   # na velocidade real, as listras piscariam
	for i in PARTS.size():
		var mi := MeshInstance3D.new()
		mi.mesh = _sweep(line, PARTS[i])
		mi.material_override = rubber if i == 0 else Shape.mat(PAINT[i])
		add_child(mi)
	var legs: Array[Transform3D] = []
	var length := _path.get_baked_length()
	for k in int(length / 2.0) + 1:
		var d := minf(0.4 + k * 2.0, length - 0.4)
		var at := _path.sample_baked(d)
		var way := _path.sample_baked(d + 0.2) - _path.sample_baked(d - 0.2)
		legs.append(Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), at * Vector3(1, 0, 1)))
	Models.many(self, "pe_esteira", legs)
	if ghost:
		Models.tint(self, ghost)
		return
	_lumps = Models.many(self, "torrao", [])


## Arrasta um corte fechado pelo caminho. UV.y é a distância andada, para as listras seguirem a curva.
func _sweep(line: Array[Vector3], cut: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings: Array = []
	var run := 0.0
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector3.UP.cross(way)
		if i > 0:
			run += line[i].distance_to(line[i - 1])
		rings.append([cut.map(func(c: Array) -> Vector3: return line[i] + side * c[0] + Vector3.UP * c[1]), run])
	for i in rings.size() - 1:
		for k in cut.size():
			var n := (k + 1) % cut.size()
			for v: Array in [[i, k], [i, n], [i + 1, n], [i, k], [i + 1, n], [i + 1, k]]:
				st.set_uv(Vector2(0, rings[v[0]][1]))
				st.add_vertex(rings[v[0]][0][v[1]])
	for ring: Array in [rings[0][0], rings[-1][0]]:   # tampas
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_uv(Vector2.ZERO)
			st.add_vertex(ring[k])
	st.generate_normals()
	return st.commit()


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
		_runs[i] += SPEED * Game.mult("esteira") * delta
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
