class_name Hills
extends Node3D
## O anel de morros em volta do quintal e das duas ruas, com a cidade subindo o do sul. Só enfeite.

const REACH := 150.0
const MOUTH := 60.0          # x onde cada rua entra no túnel
const ROAD := 38.8           # |z| do meio das ruas
const PAINT := [Color("f2a65a"), Color("8fd0c4"), Color("f4d35e"), Color("e88aa0"), Color("f3ead6"), Color("9db8e8"), Color("d98f6c"), Color("b9d48a")]
const STEPS := -13.0         # x da escadaria do morro
const CHURCH := Vector2(22.0, 101.0)

var player: Player
var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.seed = 5
	_noise.frequency = 0.016
	_noise.fractal_octaves = 2
	_ground()
	_town()
	_woods()
	Models.shadeless(self)


func _process(_delta: float) -> void:
	visible = player.position.y > -12.0


func height(x: float, z: float) -> float:
	var ax := absf(x)
	var az := absf(z)
	var base := -0.5 + (Street.UP - 0.2) * clampf((az - 27.0) / 6.6, 0.0, 1.0)
	var out := Vector2(maxf(ax - MOUTH, 0.0), maxf(az - 58.0, 0.0)).length()
	var top := 41.0 if z > 0.0 else 31.0
	var h := base + top * sin(minf(out / 66.0, 1.0) * PI / 2.0) * (1.0 + _noise.get_noise_2d(x, z) * 0.5 * smoothstep(4.0, 40.0, out))
	var side := absf(az - ROAD)
	if ax > MOUTH:   # por cima do túnel
		h = maxf(h, lerpf(12.5 + (ax - MOUTH) * 0.3, base, smoothstep(8.0, 24.0, side)) + _noise.get_noise_2d(x * 2.0, z * 2.0) * 1.5)
	return h


func _ground() -> void:
	var xs := PackedFloat32Array([-MOUTH - 0.7, -MOUTH + 0.2, MOUTH - 0.2, MOUTH + 0.7])
	var zs := PackedFloat32Array()
	for i in 29:
		xs.append_array([-MOUTH - 4.0 - i * 3.2, MOUTH + 4.0 + i * 3.2])
	for i in 39:
		xs.append(-57.0 + i * 3.0)
	for s: float in [-1.0, 1.0]:
		zs.append_array([s * (ROAD - 7.2), s * (ROAD + 7.2)])
		for i in 34:
			zs.append(s * (ROAD + 10.0 + i * 3.2))
		for i in 11:
			zs.append(s * (i * 2.9 + 0.6))
		zs.append(s * ROAD)
	xs.sort()
	zs.sort()
	var w := xs.size()
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var tints := PackedColorArray()
	var index := PackedInt32Array()
	for z in zs:
		for x in xs:
			verts.append(Vector3(x, height(x, z), z))
	for j in zs.size():
		for i in w:
			var a := verts[j * w + maxi(i - 1, 0)]
			var b := verts[j * w + mini(i + 1, w - 1)]
			var c := verts[maxi(j - 1, 0) * w + i]
			var d := verts[mini(j + 1, zs.size() - 1) * w + i]
			var n := (d - c).cross(b - a).normalized()
			var at := verts[j * w + i]
			var tone := _noise.get_noise_2d(at.x * 3.0 + 90.0, at.z * 3.0) * 0.5 + 0.5
			var c1 := Color(0.27, 0.47, 0.17).lerp(Color(0.50, 0.63, 0.25), smoothstep(0.3, 0.75, tone))
			var earth := smoothstep(0.72, 0.6, n.y) + smoothstep(0.62, 0.8, tone) * 0.35 * smoothstep(50.0, 70.0, at.z)
			tints.append(c1.lerp(Color(0.60, 0.44, 0.30), clampf(earth, 0.0, 0.9)))
			normals.append(n)
	for j in zs.size() - 1:
		for i in w - 1:
			var mx := absf(xs[i] + xs[i + 1]) * 0.5
			var mz := absf(zs[j] + zs[j + 1]) * 0.5
			if mx < MOUTH - 1.0 and mz < 27.0 or absf(mx - MOUTH) < 0.5 and absf(mz - ROAD) < 7.2:   # o quintal já tem chão; a boca do túnel é aberta
				continue
			var a := j * w + i
			index.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = tints
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var m := Shape.mat(Color.WHITE, "folhas", 0.16)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	mesh.surface_set_material(0, m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)


## Casinhas em degraus, escadaria, igreja lá em cima e luzes entre elas.
func _town() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var homes := {"barraco1": [] as Array[Transform3D], "barraco2": [] as Array[Transform3D]}
	var paint := {"barraco1": [], "barraco2": []}
	var bulbs: Array[Transform3D] = []
	for row in 7:
		for k in 15:
			var x := -52.0 + k * 7.5 + (row % 2) * 3.4 + rng.randf_range(-0.9, 0.9)
			var z := 65.0 + row * 7.6 + rng.randf_range(-1.0, 1.0)
			if absf(x - STEPS) < 5.0 or Vector2(x, z).distance_to(CHURCH) < 11.0 or rng.randf() < 0.07 + row * 0.055:
				continue
			var id := "barraco1" if rng.randf() < 0.5 else "barraco2"
			homes[id].append(Transform3D(Basis(Vector3.UP, PI + rng.randf_range(-0.2, 0.2)).scaled(Vector3.ONE * rng.randf_range(0.9, 1.12)), Vector3(x, height(x, z) + 0.5, z)))
			paint[id].append(PAINT[rng.randi() % PAINT.size()])
			if rng.randf() < 0.45:
				bulbs.append(Transform3D(Basis.IDENTITY, Vector3(x + 3.4, height(x + 3.4, z - 2.5) + 3.0, z - 2.5)))
	for id: String in homes:
		Models.many(self, id, homes[id], paint[id])
	var stairs: Array[Transform3D] = []
	for i in 84:
		var z := 60.0 + i * 0.62
		stairs.append(Transform3D(Basis.IDENTITY, Vector3(STEPS, height(STEPS, z) + 0.1, z)))
		if i % 9 == 0:
			bulbs.append(Transform3D(Basis.IDENTITY, Vector3(STEPS + 1.8, height(STEPS, z) + 3.0, z)))
	Shape.many(self, Shape.box(Vector3(2.6, 1.0, 0.64)), Shape.mat(Color("cfc6b4"), "lajotas"), stairs)
	Models.many(self, "lampadinha", bulbs)
	Models.dye(Models.put(self, "igreja", Vector3(CHURCH.x, height(CHURCH.x, CHURCH.y - 3.0) + 0.4, CHURCH.y), PI + 0.15, 1.15), Color("f7f0e0"))


func _woods() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var trees: Array[Transform3D] = []
	while trees.size() < 300:
		var x := rng.randf_range(-118.0, 118.0)
		var z := rng.randf_range(-118.0, 118.0)
		var out := maxf(absf(x) - MOUTH, absf(z) - 61.0)
		var field := absf(z) < 23.0 and absf(x) > 38.0 and trees.size() % 9 == 0
		if not field and (out < 3.0 or z > 56.0 and absf(x) < 62.0 and rng.randf() < 0.9):
			continue
		if absf(absf(x) - MOUTH) < 6.0 and absf(absf(z) - ROAD) < 10.0:
			continue
		trees.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.2, 2.2)), Vector3(x, 0.0 if field and absf(x) < MOUTH - 2.0 else height(x, z) - 0.2, z)))
	Models.many(self, "arvorezinha", trees)
