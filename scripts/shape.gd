class_name Shape
## Formas simples para a etapa 1. Os modelos do Blender entram na etapa 4.

static func mat(color: Color, metal := 0.0, near := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.4 if metal > 0.0 else 0.9
	if near:   # mãos e ferramentas: encolhe a profundidade para não atravessar paredes
		m.use_z_clip_scale = true
		m.z_clip_scale = 0.15
	return m


static func add(parent: Node3D, mesh: PrimitiveMesh, material: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	mesh.material = material
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


static func rod(bottom: float, top: float, height: float, sides := 8) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = bottom
	c.top_radius = top
	c.height = height
	c.radial_segments = sides
	c.rings = 1
	return c


static func ball(radius: float, height := 0.0, sides := 8) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = height if height > 0.0 else radius * 2.0
	s.radial_segments = sides
	s.rings = maxi(int(sides * 0.5), 2)
	return s


static func solid(parent: Node3D, size: Vector3, pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	body.add_child(cs)
	parent.add_child(body)
	body.position = pos
	return body
