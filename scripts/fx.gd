class_name Fx
extends Node3D
## Lascas, poeira e rachaduras de cada golpe.

var _bursts: Array[Dictionary] = []
var _cracks: Array[Decal] = []
var _next := 0
var _air: GPUParticles3D       # o que paira no ar de cada camada
var _air_layer := -1
var _party: Array[GPUParticles3D] = []   # colorido e dourado
var _ring := Decal.new()       # onde o próximo golpe vai pegar
var _rings := {}


## Cor e movimento do que paira no ar: poeira, pó de pedra, esporos, neve, vaga-lumes e ouro em pó.
const AIR := [[Color(0.95, 0.8, 0.55, 0.5), -0.05], [Color(0.8, 0.86, 1.0, 0.45), -0.12], [Color(0.35, 1.0, 0.8, 0.9), 0.06], [Color(0.95, 0.98, 1.0, 0.9), -0.35], [Color(0.6, 1.0, 0.45, 1.0), 0.05], [Color(1.0, 0.82, 0.3, 0.8), -0.04]]


## Anel cheio onde dá para cavar; tracejado com X onde não dá. Forma e cor dizem a mesma coisa.
const RINGS := {
	"cava": '<circle cx="64" cy="64" r="56" stroke="#2b1712" stroke-width="9"/><circle cx="64" cy="64" r="56" stroke="#fff4da" stroke-width="5"/>',
	"nao": '<circle cx="64" cy="64" r="54" stroke="#2b1712" stroke-width="13" stroke-dasharray="26 22"/><circle cx="64" cy="64" r="54" stroke="#ff5a40" stroke-width="8" stroke-dasharray="26 22"/><path d="M46 46 L82 82 M82 46 L46 82" stroke="#2b1712" stroke-width="15"/><path d="M46 46 L82 82 M82 46 L46 82" stroke="#ff5a40" stroke-width="9"/>',
}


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
		add_child(_bursts[i].chips)
		add_child(_bursts[i].dust)
	for gold: bool in [false, true]:
		_party.append(_paper(gold))
		add_child(_party[-1])
	for kind: String in RINGS:
		var img := Image.new()
		img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" fill="none" stroke-linecap="round">%s</svg>' % RINGS[kind])
		_rings[kind] = ImageTexture.create_from_image(img)
	add_child(_ring)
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


## Fogo da mochila a jato, para baixo.
static func flame() -> GPUParticles3D:
	var p := motes(26, Vector3(0.12, 0.02, 0.02), 0.35)
	p.preprocess = 0.0
	p.emitting = false
	var m := p.process_material as ParticleProcessMaterial
	m.direction = Vector3.DOWN
	m.spread = 9.0
	m.initial_velocity_min = 4.0
	m.initial_velocity_max = 7.0
	m.scale_min = 2.0
	m.scale_max = 4.5
	tone(p, Color(1.0, 0.6, 0.1), Vector3.ZERO)
	return p


static func tone(p: GPUParticles3D, color: Color, pull: Vector3) -> void:
	var m := p.process_material as ParticleProcessMaterial
	m.color = color.srgb_to_linear()
	m.gravity = pull


## Papel picado que estoura de novo enquanto a festa dura.
static func party() -> GPUParticles3D:
	var p := _paper(false)
	p.one_shot = false
	p.emitting = true
	return p


## Chafariz de choro de desenho; `side` é o lado do olho.
static func tears(at: Vector3, side: float) -> GPUParticles3D:
	var p := motes(34, Vector3(0.012, 0.012, 0.012), 0.75)
	p.preprocess = 0.0
	p.position = at
	p.local_coords = true
	var m := p.process_material as ParticleProcessMaterial
	m.direction = Vector3(side * 0.8, 1.0, 0.45)
	m.spread = 9.0
	m.initial_velocity_min = 1.5
	m.initial_velocity_max = 2.0
	m.scale_min = 1.5
	m.scale_max = 2.7
	tone(p, Color("6fcbff"), Vector3(0, -6.5, 0))
	return p


## O ar acompanha o jogador e muda com a camada; no quintal, nada.
func breathe(at: Vector3, layer: int) -> void:
	_air.global_position = at + Vector3.UP * 1.2
	_air.emitting = at.y < -4.0 and Game.video.particulas
	if layer != _air_layer:
		_air_layer = layer
		tone(_air, AIR[layer][0], Vector3(0, AIR[layer][1], 0))


## Papel picado de comemoração; dourado nos golpes de sorte.
static func _paper(gold: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.05, 0.035)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material = mat
	p.draw_pass_1 = mesh
	p.amount = 24 if gold else 70
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.15
	m.direction = Vector3.UP
	m.spread = 65.0
	m.gravity = Vector3(0, -4.5, 0)
	m.initial_velocity_min = 1.8
	m.initial_velocity_max = 4.5
	m.damping_min = 0.6
	m.damping_max = 1.4
	m.angle_max = 360.0
	m.particle_flag_rotate_y = true
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var list := PackedColorArray([Color("ffc02e"), Color("fff0a0"), Color("ffa020")]) if gold else PackedColorArray([Color("ff5a4a"), Color("ffc02e"), Color("3fd0a0"), Color("4aa8ff"), Color("ff8ac8")])
	var marks := PackedFloat32Array()
	for i in list.size():
		list[i] = list[i].srgb_to_linear()
		marks.append(float(i) / list.size())
	colors.offsets = marks
	colors.colors = list
	var ramp := GradientTexture1D.new()
	ramp.gradient = colors
	m.color_initial_ramp = ramp
	return _setup(p, m, 0.9 if gold else 1.8)


func mark(at: Vector3, normal: Vector3, radius: float, aim: String) -> void:
	_ring.visible = aim in ["cava", "duro", "ocupado"]
	if not _ring.visible:
		return
	var kind := "cava" if aim == "cava" else "nao"
	_ring.texture_albedo = _rings[kind]
	_ring.modulate.a = 0.55 if kind == "cava" else 0.95
	_ring.size = Vector3(radius * 1.7, 1.2, radius * 1.7) if kind == "cava" else Vector3(1.1, 1.2, 1.1)
	_ring.global_position = at
	_ring.quaternion = Quaternion(Vector3.UP, normal) if normal.y > -0.99 else Quaternion(Vector3.RIGHT, PI)


## Estouro da dinamite: clarão, terra para todo lado e som.
func boom(at: Vector3) -> void:
	for i in 6:
		hit(at + Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)), Vector3(randf_range(-1, 1), 1, randf_range(-1, 1)).normalized(), Color("b07a4a"), 1.6)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.75, 0.35)
	flash.light_energy = 9.0
	flash.omni_range = 14.0
	add_child(flash)
	flash.global_position = at + Vector3.UP * 0.5
	var tw := flash.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.35)
	tw.tween_callback(flash.queue_free)
	Sfx.play("explosao", 0.6)


## Rojão: sobe assobiando e abre em confete.
func rocket(from: Vector3) -> void:
	var stick := Node3D.new()
	add_child(stick)
	stick.global_position = from + Vector3(0, 0.6, 0)
	Shape.add(stick, Shape.rod(0.05, 0.05, 0.3, 8), Shape.mat(Color("9a5be0")), Vector3.ZERO)
	Shape.add(stick, Shape.rod(0.08, 0.0, 0.12, 8), Shape.mat(Color("ffc02e")), Vector3(0, 0.2, 0))
	Shape.add(stick, Shape.rod(0.01, 0.01, 0.5, 4), Shape.mat(Color("ffe9bd")), Vector3(0.05, -0.3, 0))
	var fire := flame()
	stick.add_child(fire)
	fire.emitting = true
	Sfx.play("abastece", 0.35, 2.0)
	var tw := stick.create_tween()
	tw.tween_property(stick, "global_position:y", from.y + 9.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 3:
		tw.tween_callback(func() -> void:
			confetti(stick.global_position + Vector3((i - 1) * 1.5, i * 0.4, 0), i == 1)
			Sfx.play("explosao", 0.18, 1.8))
		tw.tween_interval(0.22)
	tw.tween_callback(stick.queue_free)


func confetti(at: Vector3, gold := false) -> void:
	if not Game.video.particulas:
		return
	var p := _party[int(gold)]
	p.global_position = at
	p.restart()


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
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX   # placas sobrepostas na cara da câmera: por pixel dava 17 ms de GPU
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
	fade.set_color(0, Color(1, 1, 1, 0.5))
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	return _setup(p, m, 1.1)


static func _setup(p: GPUParticles3D, m: ParticleProcessMaterial, life: float) -> GPUParticles3D:
	p.process_material = m
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	b.dust.amount = int(2 + 4 * size)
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
