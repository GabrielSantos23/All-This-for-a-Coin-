class_name Models
## Modelos do Blender com a luz em degraus do jogo. Um material por cor, dividido entre todos.

static var _mats := {}
static var _meshes := {}


static func make(id: String, near := false) -> Node3D:
	var n: Node3D = (load("res://assets/models/%s.glb" % id) as PackedScene).instantiate()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if near:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_paint(mi.mesh, mi if near else null)
	return n


## Cria, põe no lugar e devolve.
static func put(parent: Node3D, id: String, at: Vector3, turn := 0.0, size := 1.0) -> Node3D:
	var n := make(id)
	n.position = at
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	parent.add_child(n)
	return n


## Muitas cópias da peça principal de um modelo numa chamada só.
static func many(parent: Node3D, id: String, places: Array[Transform3D]) -> MultiMeshInstance3D:
	if not _meshes.has(id):
		var n := make(id)
		_meshes[id] = (n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		n.free()
		if id == "esteira":   # só a borracha anda
			var mesh: Mesh = _meshes[id]
			for i in mesh.get_surface_count():
				if mesh.surface_get_material(i).resource_name == "borracha":
					var moving := ShaderMaterial.new()
					moving.shader = load("res://shaders/belt.gdshader")
					moving.set_meta("desenho", true)
					mesh.surface_set_material(i, moving)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _meshes[id]
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	parent.add_child(mi)
	return mi


## Troca a cor da camisa e das mangas, sem mexer nos outros bonecos.
static func dye(n: Node, color: Color) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var now := mi.get_active_material(i) as StandardMaterial3D
			var id := now.resource_name.trim_suffix("/tinta") if now else ""
			if id not in ["manga", "manga2"]:
				continue
			var key := "%s/%s/%s" % [id, color.to_html(false), now.use_z_clip_scale]
			if not _mats.has(key):
				var m := now.duplicate() as StandardMaterial3D
				m.albedo_color = color if id == "manga" else color.lightened(0.3)
				m.resource_name = id
				_mats[key] = m
			mi.set_surface_override_material(i, _mats[key])


static func tint(n: Node, material: Material) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.material_override = material


static func _paint(mesh: Mesh, near: MeshInstance3D) -> void:
	for i in mesh.get_surface_count():
		var raw := mesh.surface_get_material(i) as StandardMaterial3D
		if raw == null:
			continue
		if near:
			near.set_surface_override_material(i, _toon(raw, true))
		elif not raw.has_meta("desenho"):
			mesh.surface_set_material(i, _toon(raw, false))


static func _toon(raw: StandardMaterial3D, near: bool) -> StandardMaterial3D:
	var key := raw.resource_name + ("/perto" if near else "")
	if not _mats.has(key):
		var m := toon(raw.albedo_color, near)
		m.resource_name = raw.resource_name
		if raw.emission_enabled:
			m.emission_enabled = true
			m.emission = raw.emission
			m.emission_energy_multiplier = raw.emission_energy_multiplier
		_mats[key] = m
	return _mats[key]


static func toon(color: Color, near := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.set_meta("desenho", true)
	m.albedo_color = color
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 0.3   # no modo toon, é a largura da passagem entre luz e sombra
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if near:   # mãos e ferramentas: encolhe a profundidade para não atravessar paredes
		m.use_z_clip_scale = true
		m.z_clip_scale = 0.15
	return m
