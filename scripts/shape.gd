class_name Shape
## Formas simples e colisões. O que tem forma de verdade vem do Blender, por Models.

static func mat(color: Color, texture := "tinta", size := 0.5) -> StandardMaterial3D:
	var m := Models.toon(color)
	m.albedo_texture = load("res://assets/textures/%s.png" % texture)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * size
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


static func add(parent: Node3D, mesh: PrimitiveMesh, material: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	mesh.material = material
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


## Muitas cópias numa chamada só.
static func many(parent: Node3D, mesh: PrimitiveMesh, material: Material, places: Array[Transform3D]) -> MultiMeshInstance3D:
	mesh.material = material
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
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
