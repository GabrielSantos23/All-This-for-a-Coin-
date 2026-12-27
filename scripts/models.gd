class_name Models
## Modelos do Blender com a luz em degraus do jogo. Um material por cor, dividido entre todos.

## Textura pintada de cada cor do Blender, pelo nome. Rosto, vidro e o que brilha ficam lisos.
const WOOD := ["madeira", "madeira_clara", "madeira_escura", "cerca", "cerca2", "tronco", "palha", "porta_madeira", "porta"]
const LEAF := ["folha", "folha2", "folha3"]
const METAL := ["aco", "aco_escuro", "ferro_velho", "ouro", "prata", "amarelo", "laranja", "vermelho", "cobre", "vidro", "agua", "gelo"]
const PLAIN := ["pele", "pele_clara", "pele_funda", "unha", "olho", "preto", "iris", "boca", "nuvem", "vidro", "agua", "tinta", "bigode", "barba", "nariz", "ruivo", "lingua", "sombra_pano", "pelo", "papel", "papel2", "papel3", "janela", "lampiao", "breu"]
## Paredes, telhados e pedras: [textura, repetições por metro].
const SKIN := {"fachada": ["reboco", 0.27], "parede": ["reboco", 0.27], "reboco": ["reboco", 0.3], "barrado": ["reboco", 0.4], "cimento": ["reboco", 0.35],
	"telha": ["telha", 0.42], "telha2": ["telha", 0.42], "tijolos": ["tijolos", 0.62], "lajotas": ["lajotas", 0.55]}
const NIGHT := {"janela": 1.15, "lampiao": 3.0}   # o que acende de noite, e quanto
const DYED := ["manga", "manga2", "fachada", "fachada2"]

static var _mats := {}
static var _meshes := {}
static var _scenes := {}   # sem guardar, cada cópia releria o arquivo do disco


static func make(id: String, near := false) -> Node3D:
	if not _scenes.has(id):
		_scenes[id] = load("res://assets/models/%s.glb" % id)
	var n: Node3D = (_scenes[id] as PackedScene).instantiate()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if near:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_paint(mi.mesh, mi if near else null)
	return n


## Tira a sombra de quem está longe ou enterrado: ninguém a vê, e cada uma é um desenho a mais.
static func shadeless(n: Node) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Cria, põe no lugar e devolve.
static func put(parent: Node3D, id: String, at: Vector3, turn := 0.0, size := 1.0) -> Node3D:
	var n := make(id)
	n.position = at
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	parent.add_child(n)
	return n


## Muitas cópias da peça principal de um modelo numa chamada só. `paint` dá a cor da fachada de cada uma.
static func many(parent: Node3D, id: String, places: Array[Transform3D], paint := []) -> MultiMeshInstance3D:
	if not _meshes.has(id):
		var n := make(id)
		_meshes[id] = (n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		n.free()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _meshes[id]
	if paint:
		mm.use_colors = true
		mm.mesh = mm.mesh.duplicate()
		for i in mm.mesh.get_surface_count():
			if mm.mesh.surface_get_material(i).resource_name == "fachada":
				var m := mm.mesh.surface_get_material(i).duplicate() as StandardMaterial3D
				m.albedo_color = Color.WHITE
				m.vertex_color_use_as_albedo = true
				m.vertex_color_is_srgb = true
				mm.mesh.surface_set_material(i, m)
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
		if paint:
			mm.set_instance_color(i, paint[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	parent.add_child(mi)
	return mi


## Troca a cor da camisa e das mangas, ou da fachada, sem mexer nos outros bonecos.
static func dye(n: Node, color: Color, ids := DYED) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var now := mi.get_active_material(i) as StandardMaterial3D
			var id := now.resource_name.trim_suffix("/tinta") if now else ""
			if id not in ids:
				continue
			var key := "%s/%s/%s" % [id, color.to_html(false), now.use_z_clip_scale]
			if not _mats.has(key):
				var m := now.duplicate() as StandardMaterial3D
				m.albedo_color = color.lightened(0.3) if id.ends_with("2") else color
				m.resource_name = id
				_mats[key] = m
			mi.set_surface_override_material(i, _mats[key])


## Acende janelas e postes: 0 = dia, 1 = noite.
static func night(much: float) -> void:
	for id: String in NIGHT:
		if _mats.has(id):
			_mats[id].emission_energy_multiplier = NIGHT[id] * much
			_mats[id].albedo_color = (_mats[id].get_meta("de_dia") as Color).lerp(Color(0.25, 0.16, 0.08), much)   # o azul do vidro deixaria a luz rosa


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
		_dress(m, raw.resource_name, raw.emission_enabled)
		if raw.emission_enabled:
			m.emission_enabled = true
			m.emission = raw.emission
			m.emission_energy_multiplier = raw.emission_energy_multiplier * 0.6
		_mats[key] = m
	return _mats[key]


static func _dress(m: StandardMaterial3D, id: String, glows: bool) -> void:
	if id in METAL:   # um brilho recortado, como no desenho
		m.specular_mode = BaseMaterial3D.SPECULAR_TOON
		m.metallic_specular = 0.12 if m.use_z_clip_scale else 0.4   # na mão, a luz fica colada: brilho menor
	if id in NIGHT:
		m.emission_enabled = true
		m.set_meta("de_dia", m.albedo_color)
		m.emission = Color(1.0, 0.7, 0.26)
		m.emission_energy_multiplier = 0.0
	if glows or id in PLAIN:
		return
	if id in LEAF:
		m.albedo_color = m.albedo_color.lightened(0.12) * 1.12
	if SKIN.has(id):
		m.albedo_texture = load("res://assets/textures/%s.png" % SKIN[id][0])
		m.uv1_triplanar = true
		m.uv1_triplanar_sharpness = 24.0   # sem mistura: telha e tijolo borrariam na quina
		m.uv1_scale = Vector3.ONE * SKIN[id][1]
		m.albedo_color = m.albedo_color * 1.12   # a textura escurece um pouco
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return
	m.albedo_texture = load("res://assets/textures/%s.png" % ("madeira" if id in WOOD else ("folhas" if id in LEAF else "tinta")))
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 6.0
	m.uv1_scale = Vector3.ONE * (1.1 if id in WOOD else (0.62 if id in LEAF else 0.5))
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func toon(color: Color, near := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.set_meta("desenho", true)
	m.albedo_color = color
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 0.3   # no modo toon, é a largura da passagem entre luz e sombra
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.rim_enabled = true   # borda clara que solta a forma do fundo
	m.rim = 0.3
	m.rim_tint = 0.7
	if near:   # mãos e ferramentas: encolhe a profundidade para não atravessar paredes
		m.use_z_clip_scale = true
		m.z_clip_scale = 0.15
	return m
