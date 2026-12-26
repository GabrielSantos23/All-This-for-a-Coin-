class_name Fx
extends Node3D
## Lascas, poeira e rachaduras de cada golpe.

var _bursts: Array[Dictionary] = []
var _cracks: Array[Decal] = []
var _next := 0
var _air: GPUParticles3D       # o que paira no ar de cada camada
var _air_layer := -1


## Cor e movimento do que paira no ar: poeira, pó de pedra, esporos e ouro em pó.
const AIR := [[Color(0.95, 0.8, 0.55, 0.5), -0.05], [Color(0.8, 0.86, 1.0, 0.45), -0.12], [Color(0.35, 1.0, 0.8, 0.9), 0.06], [Color(1.0, 0.82, 0.3, 0.8), -0.04]]


func _ready() -> void:
	_air = motes(70, Vector3(6, 3.5, 6), 7.0)
	_air.emitting = false
	add_child(_air)
	var soft := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	soft.gradient = g
	soft.width = 64
	soft.height = 64
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(0.5, 0.0)
	for i in 8:   # vários emissores: golpes rápidos não cortam as lascas do anterior
		_bursts.append({"chips": _chips(), "dust": _dust(soft)})
	var crack := _crack_texture()
	for i in 6:
		var d := Decal.new()
		d.texture_albedo = crack
		d.visible = false
		add_child(d)
		_cracks.append(d)


static func motes(count: int, reach: Vector3, life: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.018
	mesh.height = 0.036
	mesh.radial_segments = 5
	mesh.rings = 2
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	p.draw_pass_1 = mesh
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = reach
	m.spread = 180.0
	m.initial_velocity_max = 0.18
	m.scale_min = 0.5
	m.scale_max = 1.4
	var fade := Gradient.new()   # aparece e some devagar
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.7, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	p.process_material = m
	p.amount = count
	p.lifetime = life
	p.preprocess = life
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(-reach * 2.0, reach * 4.0).expand(Vector3.UP * 14.0)
	return p


static func tone(p: GPUParticles3D, color: Color, pull: Vector3) -> void:
	var m := p.process_material as ParticleProcessMaterial
	m.color = color.srgb_to_linear()
	m.gravity = pull


## O ar acompanha o jogador e muda com a camada; no quintal, nada.
func breathe(at: Vector3, layer: int) -> void:
	_air.global_position = at + Vector3.UP * 1.2
	_air.emitting = at.y < -4.0
	if layer != _air_layer:
		_air_layer = layer
		tone(_air, AIR[layer][0], Vector3(0, AIR[layer][1], 0))


func _chips() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.035, 0.045)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mesh.material = mat
	p.draw_pass_1 = mesh
	var m := ParticleProcessMaterial.new()
	m.spread = 38.0
	m.gravity = Vector3(0, -9.8, 0)
	m.initial_velocity_min = 1.6
	m.initial_velocity_max = 4.2
	m.angular_velocity_max = 500.0
	m.scale_min = 0.4
	m.scale_max = 1.5
	return _setup(p, m, 0.75)


func _dust(tex: Texture2D) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.55, 0.55)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = tex
	mesh.material = mat
	p.draw_pass_1 = mesh
	var m := ParticleProcessMaterial.new()
	m.spread = 70.0
	m.gravity = Vector3(0, 0.25, 0)
	m.initial_velocity_min = 0.3
	m.initial_velocity_max = 1.1
	m.damping_min = 1.0
	m.damping_max = 1.5
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0.32))
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	return _setup(p, m, 1.1)


func _setup(p: GPUParticles3D, m: ParticleProcessMaterial, life: float) -> GPUParticles3D:
	p.process_material = m
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func _crack_texture() -> ImageTexture:
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for ray in 7:
		var a := ray * TAU / 7.0 + rng.randf_range(-0.3, 0.3)
		var p := Vector2(64, 64)
		var length := rng.randi_range(26, 56)
		for i in length:
			a += rng.randf_range(-0.28, 0.28)
			p += Vector2.from_angle(a)
			var w := 2 if i < length * 0.5 else 1
			img.fill_rect(Rect2i(Vector2i(p), Vector2i(w, w)), Color(0.04, 0.025, 0.02, 1.0 - 0.6 * i / length))
	return ImageTexture.create_from_image(img)


func hit(at: Vector3, normal: Vector3, color: Color, size: float) -> void:
	var b: Dictionary = _bursts[_next % _bursts.size()]
	for p: GPUParticles3D in [b.chips, b.dust]:
		p.global_position = at + normal * 0.06
		(p.process_material as ParticleProcessMaterial).direction = normal
		(p.process_material as ParticleProcessMaterial).color = color.lightened(0.12).srgb_to_linear()
	b.chips.amount = int(9 + 26 * size)
	b.dust.amount = int(3 + 9 * size)
	b.chips.restart()
	b.dust.restart()
	var d: Decal = _cracks[_next % _cracks.size()]
	_next += 1
	d.global_position = at
	d.quaternion = Quaternion(Vector3.UP, normal) if normal.y > -0.99 else Quaternion(Vector3.RIGHT, PI)
	d.rotate_object_local(Vector3.UP, randf() * TAU)
	d.size = Vector3(0.7, 0.9, 0.7) * (0.7 + size)
	d.visible = true
	d.albedo_mix = 1.0
	d.modulate = Color.WHITE
	var tw := create_tween()
	tw.tween_property(d, "modulate:a", 0.0, 0.7)
	tw.tween_callback(d.hide)
