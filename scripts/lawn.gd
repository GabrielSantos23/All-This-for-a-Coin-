class_name Lawn
extends Node3D
## Tapete de grama do quintal inteiro, em quadros de 8 m. Some onde o chão de cima foi cavado.

const REACH := 16.6
const SIDE := 4              # quadros por lado
const PER_TILE := 1500       # tufos em cada um
const CLOSE := 13.0          # m: daqui para lá, cada tufo tem três folhas largas em vez de sete finas
const BARE := [Rect2(-1.2, -8.4, 2.4, 6.9), Rect2(-7.8, -11.0, 14.4, 1.9), Rect2(10.8, -6.2, 3.2, 3.2)]   # ponte, bancas e piscina; a faixa pintada fica aparada

var terrain: Terrain
var _map := ImageTexture.create_from_image(Image.create_empty(Terrain.NX, Terrain.NX, false, Image.FORMAT_R8))


func _ready() -> void:
	_read()
	terrain.changed.connect(func(at: Vector3, radius: float) -> void:
		if at.y + radius > -0.5:
			_read())
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/grass.gdshader")
	mat.render_priority = -110   # antes do contorno (-100), que passa por cima
	mat.set_shader_parameter("brush", load("res://assets/textures/pincel.png"))
	mat.set_shader_parameter("turf", _map)
	var tuft := _tuft(7, 0.013)
	var plain := _tuft(3, 0.024)
	tuft.surface_set_material(0, mat)
	plain.surface_set_material(0, mat)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var step := REACH * 2.0 / SIDE
	for i in SIDE * SIDE:
		var corner := Vector3(-REACH + (i % SIDE) * step, 0, -REACH + (i / SIDE) * step)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = tuft
		mm.instance_count = PER_TILE
		var count := 0
		for k in PER_TILE:
			var at := corner + Vector3(rng.randf() * step, 0, rng.randf() * step)
			var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.65, 1.35), 1) * rng.randf_range(0.85, 1.25))
			var ring := maxf(absf(at.x), absf(at.z))
			if ring > 7.95 and ring < 9.0 or BARE.any(func(r: Rect2) -> bool: return r.has_point(Vector2(at.x, at.z))):
				continue
			mm.set_instance_transform(count, Transform3D(turn, at))
			count += 1
		mm.visible_instance_count = count
		var rough := mm.duplicate() as MultiMesh
		rough.mesh = plain
		for far: bool in [false, true]:
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = rough if far else mm
			if far:
				mi.visibility_range_begin = CLOSE
			else:
				mi.visibility_range_end = CLOSE
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.add_to_group("mato")
			add_child(mi)


## Folhas em roda, com a altura (0 a 1) em UV.y.
func _tuft(blades: int, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in blades:
		var a := i * TAU / blades + rng.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x) * half
		var foot := out * rng.randf_range(0.02, 0.13)
		var high := rng.randf_range(0.09, 0.17)
		var mid := foot + out * 0.02 + Vector3.UP * high * 0.55
		for v: Array in [[foot - side, 0.0], [foot + side, 0.0], [mid + side * 0.8, 0.55], [foot - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [foot + out * 0.065 + Vector3.UP * high, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	st.index()   # as pontas divididas entre triângulos contam uma vez só
	return st.commit()


## Copia para a textura quais pontos da camada de cima seguem cheios e sem obra em cima.
func _read() -> void:
	var top := terrain.density.slice(2 * Terrain.LAYER, 3 * Terrain.LAYER)
	for m: Variant in terrain.paved.keys():
		if not is_instance_valid(m):
			terrain.paved.erase(m)
			continue
		var r: Rect2 = terrain.paved[m]
		for z in range(maxi(ceili((r.position.y + 8.0) * 2.0), 0), mini(floori((r.end.y + 8.0) * 2.0), Terrain.NX - 1) + 1):
			for x in range(maxi(ceili((r.position.x + 8.0) * 2.0), 0), mini(floori((r.end.x + 8.0) * 2.0), Terrain.NX - 1) + 1):
				top[x + z * Terrain.NX] = 0
	_map.update(Image.create_from_data(Terrain.NX, Terrain.NX, false, Image.FORMAT_R8, top))
