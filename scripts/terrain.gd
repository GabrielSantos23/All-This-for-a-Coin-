class_name Terrain
extends Node3D
## Buraco de 16 x 16 x 120 m como grade de densidade (0 = ar, 255 = cheio), em blocos de 4 m.

signal changed(center: Vector3, radius: float)

const NX := Mesher.NX
const LAYER := Mesher.LAYER
const NY := 242
const CELL := 0.5
const TOP := 0.75                    # altura do primeiro ponto; a superfície fica em y = 0
const BLOCKS := Vector3i(4, 31, 4)
const CELL_LITERS := CELL * CELL * CELL
const KINDS := ["terra", "argila", "pedra"]
const COLORS := [Color(0.54, 0.36, 0.22), Color(0.72, 0.42, 0.25), Color(0.5, 0.5, 0.54)]

var density := PackedByteArray()
var kinds := PackedByteArray()
var deepest := 0.0                   # m do ponto mais fundo já cavado
var stats := {}                      # tempos em ms; só os testes preenchem

var _palette := PackedColorArray()
var _nodes := {}
var _material := ShaderMaterial.new()
var _body := StaticBody3D.new()
var _dirty := {}
var _batch: Array[Vector3i] = []
var _results: Array[Dictionary] = []
var _group := -1
var _asked := 0


func _init() -> void:
	density.resize(LAYER * NY)
	kinds.resize(LAYER * NY)
	var noise := FastNoiseLite.new()
	noise.seed = 12
	noise.frequency = 0.09
	for c: Color in COLORS:
		_palette.append(c)
	for y in NY:
		var h := TOP - y * CELL
		for z in NX:
			for x in NX:
				var i := x + z * NX + y * LAYER
				density[i] = 0 if h > 0.0 else 255
				if h > 0.0:
					continue
				var n := noise.get_noise_3d(x, y * 1.6, z)
				if h < -15.0 + n * 3.0:
					kinds[i] = 2
				elif n > 0.22 and h < -1.5:
					kinds[i] = 1


func _ready() -> void:
	_material.shader = load("res://shaders/ground.gdshader")
	add_child(_body)
	for z in BLOCKS.z:
		for x in BLOCKS.x:
			_dirty[Vector3i(x, 0, z)] = true
	flush()


func _process(_delta: float) -> void:
	if _group >= 0 and WorkerThreadPool.is_group_task_completed(_group):
		_apply()
	if _group < 0 and not _dirty.is_empty():
		_start()


func _exit_tree() -> void:
	if _group >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_group)
		_group = -1


## Refaz tudo que está pendente antes de voltar. Só para o carregamento e testes.
func flush() -> void:
	while _group >= 0 or not _dirty.is_empty():
		if _group < 0:
			_start()
		_apply()


func _start() -> void:
	_batch.assign(_dirty.keys())
	_dirty.clear()
	_results.clear()
	_results.resize(_batch.size())
	_asked = Time.get_ticks_usec()
	# As threads leem uma cópia: cavar de novo durante o trabalho não as afeta.
	var d := density
	var k := kinds
	_group = WorkerThreadPool.add_group_task(func(i: int) -> void:
		var t := Time.get_ticks_usec()
		var r := Mesher.build(d, k, _palette, _batch[i], NY)
		r.ms = (Time.get_ticks_usec() - t) / 1000.0
		_results[i] = r, _batch.size(), -1, true)


func _apply() -> void:
	WorkerThreadPool.wait_for_group_task_completion(_group)
	_group = -1
	var t := Time.get_ticks_usec()
	for r in _results:
		if stats:
			stats.build_ms.append(r.ms)
		_apply_block(r)
	if stats:
		stats.apply_ms.append((Time.get_ticks_usec() - t) / 1000.0)
		stats.wait_ms.append((Time.get_ticks_usec() - _asked) / 1000.0)


func _apply_block(r: Dictionary) -> void:
	var node: Dictionary = _nodes.get(r.block, {})
	if node.is_empty():
		if r.index.is_empty():
			return
		node = {"mesh": MeshInstance3D.new(), "shape": CollisionShape3D.new()}
		add_child(node.mesh)
		_body.add_child(node.shape)
		_nodes[r.block] = node
	if r.index.is_empty():
		node.mesh.mesh = null
		node.shape.shape = null
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = r.verts
	arrays[Mesh.ARRAY_COLOR] = r.colors
	arrays[Mesh.ARRAY_INDEX] = r.index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, _material)
	node.mesh.mesh = mesh
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(r.faces)
	node.shape.shape = shape


## Densidade interpolada em um ponto do mundo. Fora da grade é maciço, menos acima do chão.
func sample(p: Vector3) -> float:
	var fx := (p.x + 8.0) / CELL
	var fy := (TOP - p.y) / CELL
	var fz := (p.z + 8.0) / CELL
	if fy < 0.0:
		return 0.0
	if fx < 0.0 or fz < 0.0 or fx >= NX - 1 or fz >= NX - 1 or fy >= NY - 1:
		return 0.0 if p.y > 0.0 else 255.0
	var x := int(fx)
	var y := int(fy)
	var z := int(fz)
	fx -= x
	fy -= y
	fz -= z
	var i := x + z * NX + y * LAYER
	var a := lerpf(lerpf(density[i], density[i + 1], fx), lerpf(density[i + NX], density[i + NX + 1], fx), fz)
	i += LAYER
	var b := lerpf(lerpf(density[i], density[i + 1], fx), lerpf(density[i + NX], density[i + NX + 1], fx), fz)
	return lerpf(a, b, fy)


func kind_at(p: Vector3) -> int:
	var x := clampi(roundi((p.x + 8.0) / CELL), 0, NX - 1)
	var y := clampi(roundi((TOP - p.y) / CELL), 2, NY - 1)
	var z := clampi(roundi((p.z + 8.0) / CELL), 0, NX - 1)
	return kinds[x + z * NX + y * LAYER]


func raycast(from: Vector3, dir: Vector3, reach: float) -> Vector3:
	var t := 0.0
	while t < reach:
		var p := from + dir * t
		if absf(p.x) < 8.0 and absf(p.z) < 8.0 and sample(p) >= 128.0:
			return p
		t += 0.05
	return Vector3.INF


## Desgasta uma esfera. Devolve quilos por material.
func dig(center: Vector3, radius: float, power: float, limit_kg := INF) -> Dictionary:
	var lo := Vector3i(ceili((center.x - radius + 8.0) / CELL), ceili((TOP - center.y - radius) / CELL), ceili((center.z - radius + 8.0) / CELL))
	var hi := Vector3i(floori((center.x + radius + 8.0) / CELL), floori((TOP - center.y + radius) / CELL), floori((center.z + radius + 8.0) / CELL))
	# As bordas da grade são a parede do buraco e não cedem.
	lo = lo.clamp(Vector3i(1, 2, 1), Vector3i(NX - 2, NY - 2, NX - 2))
	hi = hi.clamp(Vector3i(1, 2, 1), Vector3i(NX - 2, NY - 2, NX - 2))
	var got := {}
	var total := 0.0
	var touched := false
	for y in range(lo.y, hi.y + 1):
		for z in range(lo.z, hi.z + 1):
			for x in range(lo.x, hi.x + 1):
				var i := x + z * NX + y * LAYER
				var d := density[i]
				if d == 0 or total >= limit_kg:
					continue
				var at := Vector3(x * CELL - 8.0, TOP - y * CELL, z * CELL - 8.0)
				var q := at.distance_to(center) / radius
				if q >= 1.0:
					continue
				var info: Dictionary = Balance.MATERIAIS[KINDS[kinds[i]]]
				var left := maxi(d - ceili(255.0 * power * (1.0 - q * q * 0.7) / info.dureza), 0)
				if left < 50:
					left = 0
				density[i] = left
				touched = true
				var kg: float = (d - left) / 255.0 * CELL_LITERS * info.peso
				got[KINDS[kinds[i]]] = got.get(KINDS[kinds[i]], 0.0) + kg
				total += kg
				if left < 128:
					deepest = maxf(deepest, -(TOP - y * CELL) + CELL * 0.5)
	if touched:
		_mark(lo, hi)
		changed.emit(center, radius)
	return got


func _mark(lo: Vector3i, hi: Vector3i) -> void:
	for y in range((lo.y - 1) / Mesher.CHUNK, mini((hi.y + 1) / Mesher.CHUNK, BLOCKS.y - 1) + 1):
		for z in range((lo.z - 1) / Mesher.CHUNK, mini((hi.z + 1) / Mesher.CHUNK, BLOCKS.z - 1) + 1):
			for x in range((lo.x - 1) / Mesher.CHUNK, mini((hi.x + 1) / Mesher.CHUNK, BLOCKS.x - 1) + 1):
				_dirty[Vector3i(x, y, z)] = true


## Altura do primeiro chão firme descendo por uma coluna.
func floor_below(x: float, z: float, from := 0.5) -> float:
	var y := from
	while y > -119.0 and sample(Vector3(x, y, z)) < 128.0:
		y -= 0.1
	return y
