class_name Terrain
extends Node3D
## Buraco de 16 x 16 x 200 m como grade de densidade (0 = ar, 255 = cheio), em blocos de 4 m.

signal changed(center: Vector3, radius: float)
signal carved(center: Vector3, radius: float, cells: PackedInt32Array, values: PackedByteArray)   # só com amigos na sala

const NX := Mesher.NX
const LAYER := Mesher.LAYER
const NY := 402
const CELL := 0.5
const APPLY_MS := 3.0                # tempo por quadro para entregar malhas novas
const TOP := 0.75                    # altura do primeiro ponto; a superfície fica em y = 0
const BLOCKS := Vector3i(4, 51, 4)
const CELL_LITERS := CELL * CELL * CELL
const KINDS := ["terra", "argila", "pedra", "carvão", "cobre", "rocha", "ferro", "cristal", "calcário", "ladrilho", "ouro", "gelo", "safira", "musgo", "âmbar"]
## Alfa menor que 1 faz o material brilhar.
const PALETTE := [
	Color(0.55, 0.4, 0.28), Color(0.68, 0.47, 0.34), Color(0.52, 0.55, 0.62), Color(0.19, 0.19, 0.23), Color(0.85, 0.5, 0.32),
	Color(0.45, 0.4, 0.56), Color(0.66, 0.4, 0.35), Color(0.45, 0.8, 0.86, 0.7), Color(0.74, 0.67, 0.52), Color(0.36, 0.54, 0.52),
	Color(0.92, 0.74, 0.3, 0.88), Color(0.72, 0.84, 0.92), Color(0.34, 0.46, 0.86, 0.72), Color(0.4, 0.55, 0.38), Color(0.88, 0.58, 0.26, 0.8)]
## Cada buraco novo tem outra terra por cima: roxa, preta e a de sempre. [terra, argila, pedra, rocha].
const TONES := [[], [Color(0.56, 0.27, 0.2), Color(0.72, 0.4, 0.26), Color(0.6, 0.5, 0.5), Color(0.52, 0.34, 0.4)], [Color(0.31, 0.26, 0.27), Color(0.5, 0.36, 0.34), Color(0.42, 0.5, 0.5), Color(0.3, 0.42, 0.5)]]
## Salões da cidade perdida: teto e chão, em metros.
const HALLS := [Vector2(-163.0, -171.0), Vector2(-175.0, -184.0), Vector2(-188.0, -196.0)]
const BOTTOM := -199.0
## Câmaras fechadas, cada uma com um baú: [meio do chão, raio]. A de raio 3,4 guarda o mamute.
const ROOMS := [
	[Vector3(4.6, -9.0, 3.8), 1.8], [Vector3(-4.8, -19.0, -3.4), 1.9], [Vector3(4.8, -38.0, -4.4), 1.9], [Vector3(-4.6, -52.0, 4.4), 2.1], [Vector3(4.8, -63.0, 2.4), 2.1], [Vector3(-4.8, -74.0, -4.4), 2.1],
	[Vector3(4.6, -87.0, 4.4), 2.2], [Vector3(-3.6, -102.0, 3.4), 3.4], [Vector3(4.8, -113.0, -4.4), 2.2], [Vector3(-4.6, -127.0, -4.4), 2.3], [Vector3(4.6, -140.0, 4.2), 2.3], [Vector3(-4.8, -153.0, 3.6), 2.3]]
## Galeria da mina abandonada: corre em x, com o chão a 30 m.
## Gruta do bunker do vizinho: o buraco quase sempre esbarra nela. No fundo, o vão da porta fura a parede oeste.
const GROTTO := AABB(Vector3(-7.4, -7.0, -2.7), Vector3(7.6, 3.1, 5.4))
const GROTTO_DOOR := AABB(Vector3(-8.0, -7.0, -1.0), Vector3(3.2, 2.3, 2.0))
## Esconderijos das outras camadas (den.gd): [chão, giro da porta, tem gruta]. A gruta avança até o meio do buraco; na cidade, o salão já chega à porta.
const DENS := [[-24.0, -PI / 2.0, true], [-58.0, PI, true], [-94.0, PI / 2.0, true], [-134.0, -PI / 2.0, true], [-184.0, PI, false]]
const MINE := AABB(Vector3(-7.0, -30.0, 3.4), Vector3(14.0, 2.6, 2.4))

static var COLORS := PALETTE           # as deste buraco
static var _born := []                 # [densidade, tipos, buraco] de quando o mundo nasceu: reabrir o mesmo não refaz a conta

var density := PackedByteArray()
var kinds := PackedByteArray()
var deepest := 0.0                   # m do ponto mais fundo já cavado
var stats := {}                      # tempos em ms; só os testes preenchem

var protected := {}                  # máquina -> AABB do chão que a sustenta
var paved := {}                      # máquina -> Rect2 (x, z) do gramado que ela cobre
var share := false                    # há amigos na sala: avisa o que mudou
var blocked := -1                     # último material duro demais para a ferramenta; -1 = nenhum

var _original: PackedByteArray       # terreno intacto, para salvar só o que mudou
var _cells := PackedInt32Array()     # pontos já cavados
var _nodes := {}
var material := ShaderMaterial.new()   # o gramado em volta usa o mesmo
var _body := StaticBody3D.new()
var _dirty := {}
var _batch: Array[Vector3i] = []
var _results: Array[Dictionary] = []
var _group := -1
var _asked := 0


## `hole` é qual buraco é este: cada um tem veios e cavernas em outros lugares. Salas, mina e cidade ficam onde sempre estiveram.
func _init(hole := 1) -> void:
	if _born.is_empty() or _born[2] != hole:
		_born = _generate(hole)
	COLORS = PALETTE.duplicate()
	var tone: Array = TONES[(hole - 1) % TONES.size()]
	for i in tone.size():
		COLORS[[0, 1, 2, 5][i]] = tone[i]
	density = _born[0].duplicate()
	kinds = _born[1]
	for room: Array in ROOMS:
		_hollow(AABB(room[0] - Vector3(room[1], 0, room[1]), Vector3(room[1] * 2.0, room[1] * 1.3, room[1] * 2.0)), true)
	_hollow(MINE, false)
	_hollow(GROTTO, true)
	_hollow(GROTTO_DOOR, false, 0)
	for i in DENS.size():
		if DENS[i][2]:
			_hollow(den_box(i, Vector3(-2.4, 0, 0.6), Vector3(2.4, 3.0, 7.8)), true)
		_hollow(den_box(i, Vector3(-1.0, 0, 0), Vector3(1.0, 2.3, 3.2)), false, 0)
	_original = density.duplicate()   # atribuir só dividiria o mesmo vetor


## A porta de um esconderijo, na borda do buraco: +z sai para o buraco.
static func den_frame(i: int) -> Transform3D:
	var turn := Basis(Vector3.UP, DENS[i][1])
	return Transform3D(turn, turn * Vector3(0, 0, -8.0) + Vector3.UP * DENS[i][0])


## Uma caixa medida a partir da porta, em coordenadas do mundo.
static func den_box(i: int, from: Vector3, to: Vector3) -> AABB:
	return den_frame(i) * AABB(from, to - from)


## O mundo intacto, em fatias de 8 camadas divididas entre as threads.
static func _generate(hole: int) -> Array:
	var slabs: Array = []
	slabs.resize(ceili(NY / 8.0))
	var other := (hole - 1) * 101
	var noises := [_noise(12 + other, 0.09), _noise(77 + other, 0.13), _noise(5 + other, 0.075)]
	var work := WorkerThreadPool.add_group_task(func(i: int) -> void:
		slabs[i] = _slab(i * 8, mini(i * 8 + 8, NY), noises[0], noises[1], noises[2]), slabs.size(), -1, true)
	WorkerThreadPool.wait_for_group_task_completion(work)
	var d := PackedByteArray()
	var k := PackedByteArray()
	for part: Array in slabs:
		d.append_array(part[0])
		k.append_array(part[1])
	return [d, k, hole]


static func _slab(from: int, to: int, soft: FastNoiseLite, vein: FastNoiseLite, cave: FastNoiseLite) -> Array:
	var d := PackedByteArray()
	var k := PackedByteArray()
	d.resize(LAYER * (to - from))
	k.resize(LAYER * (to - from))
	for y in range(maxi(from, 2), to):   # as duas primeiras camadas ficam no ar
		var h := TOP - y * CELL
		for z in NX:
			for x in NX:
				var i := x + z * NX + (y - from) * LAYER
				d[i] = 255
				var n := soft.get_noise_3d(x, y * 1.6, z)
				var level := h - n * 4.0
				if level > -15.0:
					k[i] = 1 if n > 0.22 and h < -1.5 else 0
					continue
				var v := vein.get_noise_3d(x, y, z)
				if level > -45.0:
					k[i] = 3 if v > 0.3 else (4 if v < -0.36 else 2)
				elif level > -80.0:
					k[i] = 6 if v > 0.33 else (7 if v < -0.4 else 5)
					# A borda fica sempre cheia: é a parede do buraco.
					if h > -79.0 and h < -48.0 and _inside(x, z):
						d[i] = clampi(int(128.0 + (0.2 - cave.get_noise_3d(x, y * 1.5, z)) * 1300.0), 0, 255)
				elif level > -120.0:   # geleira: fendas altas e estreitas
					k[i] = 12 if v > 0.33 else 11
					if h > -118.0 and h < -83.0 and _inside(x, z):
						d[i] = clampi(int(128.0 + (absf(cave.get_noise_3d(x, y * 0.5, z)) - 0.07) * 1500.0), 0, 255)
				elif level > -160.0:   # selva: vãos enormes de chão macio
					k[i] = 14 if v > 0.34 else (13 if n > -0.12 else 5)
					if h > -157.0 and h < -123.0 and _inside(x, z):
						d[i] = clampi(int(128.0 + (0.07 - cave.get_noise_3d(x * 0.8, y * 1.1, z * 0.8)) * 1300.0), 0, 255)
				else:
					k[i] = 10 if v > 0.36 else 8
					_carve_city(i, x, z, h, d, k)
	return [d, k]


static func _inside(x: int, z: int) -> bool:
	return x > 1 and z > 1 and x < NX - 2 and z < NX - 2


## Abre uma câmara redonda ou uma galeria reta, com chão firme embaixo.
func _hollow(box: AABB, rounded: bool, margin := 2) -> void:
	var mid := box.position + box.size * Vector3(0.5, 0.0, 0.5)
	var cell := func(p: Vector3) -> Vector3i: return Vector3i(clampi(int((p.x + 8.0) / CELL), 0, NX - 1), int((TOP - p.y) / CELL), clampi(int((p.z + 8.0) / CELL), 0, NX - 1))
	_mark(cell.call(Vector3(box.position.x, box.end.y, box.position.z)), cell.call(Vector3(box.end.x, box.position.y - 1.0, box.end.z)) + Vector3i.ONE)
	for y in range(int((TOP - box.end.y) / CELL), int((TOP - box.position.y) / CELL) + 4):
		var h := TOP - y * CELL
		for z in range(maxi(int((box.position.z + 8.0) / CELL), margin), mini(int((box.end.z + 8.0) / CELL) + 1, NX - margin)):
			for x in range(maxi(int((box.position.x + 8.0) / CELL), margin), mini(int((box.end.x + 8.0) / CELL) + 1, NX - margin)):
				var way := Vector3(x * CELL - 8.0, h, z * CELL - 8.0) - mid
				if rounded and Vector3(way.x / box.size.x * 2.0, maxf(way.y, 0.0) / box.size.y, way.z / box.size.z * 2.0).length() > 1.0:
					continue
				density[x + z * NX + y * LAYER] = 0 if way.y > 0.0 else 255


static func _noise(noise_seed: int, frequency: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.frequency = frequency
	return n


## Salões com colunas e muros quebrados de ladrilho.
static func _carve_city(i: int, x: int, z: int, h: float, d: PackedByteArray, k: PackedByteArray) -> void:
	# Vão da porta gigante (gate.gd) e um adro livre na frente dela.
	var side := absf(x * CELL - 8.0)
	if h > HALLS[2].y and h <= HALLS[2].x and (z < 3 and side <= 3.5 and h < HALLS[2].x or z >= 3 and z < 12 and side <= 5.0):
		d[i] = 0
		k[i] = 9
		return
	if x < 3 or z < 3 or x > NX - 4 or z > NX - 4:
		return
	for hall: Vector2 in HALLS:
		if h > hall.x + 0.6 or h < hall.y - 1.0:
			continue
		var rise := h - hall.y
		var column := x % 9 < 2 and z % 9 < 2
		# A altura do muro varia ao longo dele: ruína.
		var wall := (x % 9 == 4 and z > 18 or z % 9 == 4 and x < 13) and rise < 1.0 + ((x * 7 + z * 13) % 6) * 0.6
		if rise <= 0.0 or h > hall.x or column or wall:
			k[i] = 9
		else:
			d[i] = 0
		return


func _ready() -> void:
	_paint()
	add_child(_body)
	for z in BLOCKS.z:
		for x in BLOCKS.x:
			_dirty[Vector3i(x, 0, z)] = true
			for y in range(11, BLOCKS.y):   # cavernas e cidade já nascem abertas
				_dirty[Vector3i(x, y, z)] = true
	flush()


## Entrega ao shader o tipo de cada ponto da grade: a divisa entre materiais é desenhada lá, sem borrão.
func _paint() -> void:
	material.shader = load("res://shaders/ground.gdshader")
	material.set_shader_parameter("brush", load("res://assets/textures/pincel.png"))
	material.set_shader_parameter("stones", load("res://assets/textures/pedras.png"))
	material.set_shader_parameter("base", PackedColorArray(COLORS))
	var floors: Array[Image] = []
	for y in NY:
		floors.append(Image.create_from_data(NX, NX, false, Image.FORMAT_R8, kinds.slice(y * LAYER, (y + 1) * LAYER)))
	var grid := ImageTexture3D.new()
	grid.create(Image.FORMAT_R8, NX, NX, NY, false, floors)
	material.set_shader_parameter("kinds", grid)


func _process(_delta: float) -> void:
	if _group >= 0 and WorkerThreadPool.is_group_task_completed(_group):
		_collect()
	if _group < 0 and not _results.is_empty():
		_apply(APPLY_MS)
	if _group < 0 and _results.is_empty() and not _dirty.is_empty():
		_start()


func _exit_tree() -> void:
	if _group >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_group)
		_group = -1


## Refaz tudo que está pendente antes de voltar. Só para o carregamento e testes.
func flush() -> void:
	while _group >= 0 or not _results.is_empty() or not _dirty.is_empty():
		if _group < 0 and _results.is_empty():
			_start()
		if _group >= 0:
			_collect()
		_apply(INF)


func _start() -> void:
	_batch.assign(_dirty.keys())
	_dirty.clear()
	_results.clear()
	_results.resize(_batch.size())
	_asked = Time.get_ticks_usec()
	# As threads leem uma cópia: cavar de novo durante o trabalho não as afeta.
	var d := density.duplicate()
	_group = WorkerThreadPool.add_group_task(func(i: int) -> void:
		var t := Time.get_ticks_usec()
		var r := Mesher.build(d, _batch[i], NY)
		r.ms = (Time.get_ticks_usec() - t) / 1000.0
		_results[i] = r, _batch.size(), -1, true)


func _collect() -> void:
	WorkerThreadPool.wait_for_group_task_completion(_group)
	_group = -1


## Entrega as malhas prontas; as que passarem de `budget` ms ficam para o próximo quadro.
func _apply(budget: float) -> void:
	var t := Time.get_ticks_usec()
	while not _results.is_empty() and (Time.get_ticks_usec() - t) / 1000.0 < budget:
		var r: Dictionary = _results.pop_back()
		if stats:
			stats.build_ms.append(r.ms)
		_apply_block(r)
	if stats:
		stats.apply_ms.append((Time.get_ticks_usec() - t) / 1000.0)
	if stats and _results.is_empty():
		stats.wait_ms.append((Time.get_ticks_usec() - _asked) / 1000.0)


func _apply_block(r: Dictionary) -> void:
	var node: Dictionary = _nodes.get(r.block, {})
	if node.is_empty():
		if r.index.is_empty():
			return
		node = {"mesh": MeshInstance3D.new(), "shape": CollisionShape3D.new()}
		node.mesh.visibility_range_end = 60.0   # o resto do poço fica escondido pela terra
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
	arrays[Mesh.ARRAY_INDEX] = r.index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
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


## Como o terreno nasceu, sem contar o que já foi cavado.
func is_solid_at_start(p: Vector3) -> bool:
	var x := clampi(roundi((p.x + 8.0) / CELL), 0, NX - 1)
	var y := clampi(roundi((TOP - p.y) / CELL), 0, NY - 1)
	var z := clampi(roundi((p.z + 8.0) / CELL), 0, NX - 1)
	return _original[x + z * NX + y * LAYER] >= 128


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


## Chão que alguma máquina ou morador ocupa.
func is_guarded(p: Vector3) -> bool:
	return protected.values().any(func(b: AABB) -> bool: return b.has_point(p))


## Desgasta uma esfera. Devolve quilos por material.
func dig(center: Vector3, radius: float, power: float, limit_kg := INF, tool_level := 9, owner_machine: Node = null) -> Dictionary:
	blocked = -1
	var guards: Array[AABB] = []
	for m: Node in protected:
		if m != owner_machine:
			guards.append(protected[m])
	var lo := Vector3i(ceili((center.x - radius + 8.0) / CELL), ceili((TOP - center.y - radius) / CELL), ceili((center.z - radius + 8.0) / CELL))
	var hi := Vector3i(floori((center.x + radius + 8.0) / CELL), floori((TOP - center.y + radius) / CELL), floori((center.z + radius + 8.0) / CELL))
	# As bordas da grade são a parede do buraco e não cedem.
	lo = lo.clamp(Vector3i(1, 2, 1), Vector3i(NX - 2, NY - 2, NX - 2))
	hi = hi.clamp(Vector3i(1, 2, 1), Vector3i(NX - 2, NY - 2, NX - 2))
	var got := {}
	var total := 0.0
	var touched := false
	var cells := PackedInt32Array()
	var values := PackedByteArray()
	for y in range(lo.y, hi.y + 1):
		for z in range(lo.z, hi.z + 1):
			for x in range(lo.x, hi.x + 1):
				var i := x + z * NX + y * LAYER
				var d := density[i]
				if d == 0 or total >= limit_kg:
					continue
				var at := Vector3(x * CELL - 8.0, TOP - y * CELL, z * CELL - 8.0)
				var q := at.distance_to(center) / radius
				if q >= 1.0 or not guards.is_empty() and guards.any(func(b: AABB) -> bool: return b.has_point(at)):
					continue
				var info: Dictionary = Balance.MATERIAIS[KINDS[kinds[i]]]
				if info.nivel > tool_level:
					blocked = kinds[i]
					continue
				var left := maxi(d - ceili(255.0 * power * (1.0 - q * q * 0.7) / info.dureza), 0)
				if left < 50:
					left = 0
				if d == _original[i]:
					_cells.append(i)
				density[i] = left
				touched = true
				if share:
					cells.append(i)
					values.append(left)
				var kg: float = (d - left) / 255.0 * CELL_LITERS * info.peso
				kg = minf(kg, limit_kg - total)
				got[KINDS[kinds[i]]] = got.get(KINDS[kinds[i]], 0.0) + kg
				total += kg
				if left < 128:
					deepest = maxf(deepest, -(TOP - y * CELL) + CELL * 0.5)
	if touched:
		_mark(lo, hi)
		changed.emit(center, radius)
		if share:
			carved.emit(center, radius, cells, values)
	return got


## Aplica o que outra pessoa cavou. Cada ponto só diminui, então a ordem das mensagens não importa.
func absorb(center: Vector3, radius: float, cells: PackedInt32Array, values: PackedByteArray) -> void:
	var touched := false
	for n in mini(cells.size(), values.size()):
		var i := cells[n]
		if i < LAYER * 2 or i >= density.size() - LAYER or values[n] >= density[i]:
			continue
		if density[i] == _original[i]:
			_cells.append(i)
		density[i] = values[n]
		touched = true
		var at := Vector3i(i % NX, i / LAYER, (i / NX) % NX)
		_mark(at, at)
		if values[n] < 128:
			deepest = maxf(deepest, -(TOP - at.y * CELL) + CELL * 0.5)
	if touched:
		changed.emit(center, radius)


func _mark(lo: Vector3i, hi: Vector3i) -> void:
	for y in range((lo.y - 1) / Mesher.CHUNK, mini((hi.y + 1) / Mesher.CHUNK, BLOCKS.y - 1) + 1):
		for z in range((lo.z - 1) / Mesher.CHUNK, mini((hi.z + 1) / Mesher.CHUNK, BLOCKS.z - 1) + 1):
			for x in range((lo.x - 1) / Mesher.CHUNK, mini((hi.x + 1) / Mesher.CHUNK, BLOCKS.x - 1) + 1):
				_dirty[Vector3i(x, y, z)] = true


## Altura do primeiro chão firme descendo por uma coluna.
func floor_below(x: float, z: float, from := 0.5) -> float:
	var y := from
	while y > BOTTOM and sample(Vector3(x, y, z)) < 128.0:
		y -= 0.1
	return y


## Cópias de verdade: em GDScript os vetores são compartilhados, e a thread que salva leria pela metade.
func snapshot() -> Dictionary:
	return {"cells": _cells.duplicate(), "density": density.duplicate(), "deepest": deepest}


static func pack(snap: Dictionary) -> Dictionary:
	var values := PackedByteArray()
	values.resize(snap.cells.size())
	for i in snap.cells.size():
		values[i] = snap.density[snap.cells[i]]
	return {"celulas": snap.cells, "valores": values, "fundo": snap.deepest}


## Aplica o que foi salvo. Chame antes de entrar na árvore da cena.
func restore(data: Dictionary) -> void:
	deepest = data.fundo
	var cells: PackedInt32Array = data.celulas
	for n in cells.size():
		var i := cells[n]
		if i < 0 or i >= density.size():
			continue
		if density[i] == _original[i]:
			_cells.append(i)
		density[i] = mini(density[i], data.valores[n])   # caverna aberta numa versão nova continua aberta
		var at := Vector3i(i % NX, i / LAYER, (i / NX) % NX)
		_mark(at, at)


## Corte vertical do buraco em z = 0, para a tela de melhorias.
func section() -> Image:
	var img := Image.create_empty(NX, NY - 2, false, Image.FORMAT_RGBA8)
	for y in range(2, NY):
		for x in NX:
			var i := x + (NX / 2) * NX + y * LAYER
			var dug := density[i] < 128
			var color: Color = COLORS[kinds[i]]
			# Caverna que você ainda não abriu não aparece: é surpresa.
			if dug and _original[i] < 128 and -(TOP - y * CELL) > deepest + 1.0:
				dug = false
			img.set_pixel(x, y - 2, Color(0.12, 0.08, 0.06) if dug else Color(color, 1.0))
	return img
