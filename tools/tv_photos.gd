extends SceneTree
## Fotografa o Edemilson com os pintinhos para a tevê do bunker. Uso: godot --path . --script res://tools/tv_photos.gd
## Mudou o boneco dele ou o Reinaldo? Rode de novo.

const SIZE := Vector2i(640, 480)
const DATES := ["BANHO  14/08", "JANTAR  02/09", "PRAIA  20/01", "FAMÍLIA  25/12", "ANIVERSÁRIO  07/06", "REINALDO 3x4"]

var _stage: Node3D


func _init() -> void:
	_shoot.call_deferred()


func _shoot() -> void:
	var view := SubViewport.new()
	view.size = SIZE
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("8fd8f0")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d8c8e0")
	env.environment.ambient_light_energy = 0.75
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.55, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	view.add_child(sun)
	var eye := Camera3D.new()
	eye.fov = 42
	view.add_child(eye)
	var stamp := Label.new()
	stamp.add_theme_font_override("font", load("res://assets/fonts/Baloo2.ttf"))
	stamp.add_theme_font_size_override("font_size", 38)
	stamp.add_theme_color_override("font_color", Color("ffb030"))
	stamp.add_theme_color_override("font_outline_color", Color("3a1808"))
	stamp.add_theme_constant_override("outline_size", 8)
	stamp.position = Vector2(26, 412)
	view.add_child(stamp)
	var scenes := [_bath, _dinner, _beach, _family, _birthday, _badge]
	for i in scenes.size():
		_stage = Node3D.new()
		view.add_child(_stage)
		var shot: Array = scenes[i].call()   # [de onde, para onde]
		eye.look_at_from_position(shot[0], shot[1])
		stamp.text = DATES[i]
		for f in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var error := view.get_texture().get_image().save_png("res://assets/textures/tv%d.png" % (i + 1))
		assert(error == OK)
		_stage.free()
	quit()


func _room(floor_color: String, wall_color: String, skin := "reboco") -> void:
	Shape.add(_stage, Shape.box(Vector3(14, 0.2, 8)), Shape.mat(Color(floor_color)), Vector3(0, -0.1, 0))
	Shape.add(_stage, Shape.box(Vector3(14, 8, 0.2)), Shape.mat(Color(wall_color), skin, 0.5), Vector3(0, 4, -1.6))


## O engradado e as pernas ficam embaixo do chão ou atrás de alguma coisa.
func _him(at: Vector3, turn := 0.0) -> Node3D:
	var n := Models.put(_stage, "vizinho", at, turn)
	for part: String in ["boca_brava*", "boca_susto*", "olhos_fecha*", "olhos_ri*"]:
		(n.find_child(part, true, false) as Node3D).hide()
	return n


func _chick(at: Vector3, turn := 0.0, size := 1.0, id := "pintinho") -> void:
	Models.put(_stage, id, at, turn, size)


func _bath() -> Array:
	_room("d8e6ea", "f2a9b8", "lajotas")
	Models.put(_stage, "banheira", Vector3.ZERO, PI / 2.0, 1.35)
	_him(Vector3(-0.1, -0.75, -0.1))
	_chick(Vector3(-0.95, 0.98, 0.25), 0.4)
	_chick(Vector3(-0.55, 0.98, 0.45), -0.2, 0.8)
	_chick(Vector3(0.75, 0.98, 0.3), -0.5)
	_chick(Vector3(0.38, 0.98, 0.48), 0.2, 0.7)
	_chick(Vector3(-0.1, 2.38, -0.2), 0.0, 0.9, "reinaldo")
	return [Vector3(0.3, 2.0, 4.6), Vector3(0, 1.45, 0)]


func _table(cloth: String) -> void:
	Shape.add(_stage, Shape.box(Vector3(3.0, 1.0, 1.1)), Shape.mat(Color(cloth)), Vector3(0, 0.5, 0.6))
	Shape.add(_stage, Shape.box(Vector3(3.1, 0.05, 1.2)), Shape.mat(Color("fff4de")), Vector3(0, 1.0, 0.6))


func _dinner() -> Array:
	_room("5a3a2a", "7d2a3c")
	_table("b3202e")
	_him(Vector3(-0.65, -0.5, -0.45), 0.35)
	_chick(Vector3(0.75, 1.03, 0.3), -0.35, 1.6, "reinaldo")
	for x: float in [-0.65, 0.75]:
		Shape.add(_stage, Shape.rod(0.2, 0.25, 0.04, 16), Shape.mat(Color("f4eedf")), Vector3(x, 1.05, 0.9))
		for k in 5:
			Shape.add(_stage, Shape.ball(0.035), Shape.mat(Color("ffc02e")), Vector3(x + cos(k * 1.26) * 0.08, 1.09, 0.9 + sin(k * 1.26) * 0.08))
	Shape.add(_stage, Shape.rod(0.03, 0.03, 0.4), Shape.mat(Color("fff1d6")), Vector3(0.05, 1.22, 0.7))
	var flame := StandardMaterial3D.new()
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.albedo_color = Color("ffd84a")
	Shape.add(_stage, Shape.ball(0.05, 0.16), flame, Vector3(0.05, 1.5, 0.7))
	return [Vector3(0.1, 2.1, 4.5), Vector3(0, 1.6, 0)]


func _beach() -> Array:
	Shape.add(_stage, Shape.box(Vector3(30, 0.2, 9)), Shape.mat(Color("f0d592")), Vector3(0, -0.1, 0))
	Shape.add(_stage, Shape.box(Vector3(60, 0.1, 30)), Shape.mat(Color("3aa9d8")), Vector3(0, -0.12, -19))
	_him(Vector3(-0.9, -0.55, -0.5), 0.2)
	Models.put(_stage, "flamingo", Vector3(1.6, 0, -0.9), -0.4, 1.4)
	for i in 5:
		Shape.add(_stage, Shape.box(Vector3(0.44, 0.03, 0.8)), Shape.mat(Color(["ce4a36", "2f6e98", "ffc02e", "3fb56c", "e58fa0"][i])), Vector3(-1.2 + i * 0.62, 0.02, 1.0))
		_chick(Vector3(-1.2 + i * 0.62, 0.03, 0.95), 0.15 - i * 0.08, 1.0 if i != 2 else 1.15, "pintinho" if i != 2 else "reinaldo")
	return [Vector3(0.2, 1.8, 5.2), Vector3(0, 1.15, 0)]


func _family() -> Array:
	_room("4a1420", "86141f")
	_him(Vector3(0, -0.5, -0.4))
	_chick(Vector3(0, 2.63, -0.5), 0.0, 1.0, "reinaldo")
	Shape.add(_stage, Shape.box(Vector3(3.4, 0.55, 0.7)), Shape.mat(Color("b3202e")), Vector3(0, 0.27, 0.45))
	for i in 6:
		_chick(Vector3(-1.4 + i * 0.56, 0.55, 0.5), 0.3 - i * 0.12, 0.95 + 0.1 * (i % 2))
	for i in 5:
		_chick(Vector3(-1.2 + i * 0.6, 0.0, 1.15), 0.2 - i * 0.1, 0.85)
	return [Vector3(0, 1.8, 5.4), Vector3(0, 1.45, 0)]


func _birthday() -> Array:
	_room("c98f5c", "8fdcc4")
	_table("5ab8ff")
	_him(Vector3(0, -0.5, -0.5))
	Models.put(_stage, "bolo", Vector3(-0.05, 1.03, 0.55))
	_chick(Vector3(0.8, 1.03, 0.55), -0.45, 1.5, "reinaldo")
	for i in 3:
		_chick(Vector3(-1.25 + i * 0.36, 1.03, 0.6 + (i % 2) * 0.15), 0.5, 0.9)
	for i in 11:
		Shape.add(_stage, Shape.rod(0.16, 0.0, 0.3, 3), Shape.mat(Color(["ff4f8b", "ffc02e", "3b93e0"][i % 3])), Vector3(-2.5 + i * 0.5, 3.1 - 0.35 * sin(i * PI / 10.0), -1.4), Vector3(PI, 0, 0))
	return [Vector3(0.1, 2.2, 4.7), Vector3(0, 1.75, 0)]


func _badge() -> Array:
	_room("f4eedf", "8fb8d8")
	_chick(Vector3.ZERO, 0.0, 1.0, "reinaldo")
	return [Vector3(0, 0.5, 1.35), Vector3(0, 0.36, 0)]
