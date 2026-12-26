extends Node3D
## Monta o quintal e liga as partes.

const AUTOSAVE := 20.0
## Luz ambiente em cada profundidade: [metros, cor, energia].
const AMBIENT := [
	[0.0, Color(0.93, 0.9, 0.85), 0.5], [12.0, Color(0.93, 0.85, 0.75), 0.26], [20.0, Color(0.85, 0.87, 0.95), 0.09],
	[48.0, Color(0.55, 0.6, 1.0), 0.06], [78.0, Color(0.5, 0.6, 1.0), 0.06], [86.0, Color(1.0, 0.8, 0.5), 0.09]]

const KEYS := {
	"forward": [KEY_W], "back": [KEY_S], "left": [KEY_A], "right": [KEY_D], "run": [KEY_SHIFT], "jump": [KEY_SPACE],
	"use": [KEY_E], "rescue": [KEY_R], "tool1": [KEY_1], "tool2": [KEY_2], "tool3": [KEY_3], "tool4": [KEY_4], "light": [KEY_F], "build": [KEY_B], "shop": [KEY_TAB], "pause": [KEY_ESCAPE],
}

var terrain := Terrain.new()
var ladder := Ladder.new()
var player := Player.new()
var finds := Finds.new()
var machines := Machines.new()
var fx := Fx.new()
var hud := Hud.new()

var _env := Environment.new()
var _sun := DirectionalLight3D.new()
var _autosave := AUTOSAVE
var _mound: MeshInstance3D
var _mound_kg := -1.0


func _ready() -> void:
	_bind_input()
	_build_light()
	var saved := Game.load_save()
	if saved.is_empty():   # o buraquinho por onde a moeda caiu
		terrain.dig(Vector3(0, 0, 0.35), 0.75, 2.0)
	else:
		terrain.restore(saved.terreno)
	add_child(terrain)
	ladder.terrain = terrain
	add_child(ladder)
	if not saved.is_empty():
		ladder.restore(saved.escada)
	add_child(fx)
	_build_yard()
	player.terrain = terrain
	player.ladder = ladder
	player.fx = fx
	player.position = Vector3(0, 0.1, 1.8)
	player.stations = [
		Station.make(self, "venda", "VENDA", Vector3(-2.6, 0, -9.4), Color(0.82, 0.3, 0.22)),
		Station.make(self, "bancada", "BANCADA", Vector3(2.6, 0, -9.4), Color(0.2, 0.45, 0.62))]
	player.machines = machines
	add_child(player)
	machines.terrain = terrain
	machines.player = player
	add_child(machines)
	machines.said.connect(func(text: String, seconds: float) -> void: hud.say(text, seconds))
	if not saved.is_empty():
		player.position = saved.jogador
		player.rotation.y = saved.giro
		if terrain.sample(player.position + Vector3.UP) >= 128.0:
			player.to_surface()
		finds.taken = saved.recolhidas
		machines.restore(saved.get("maquinas", {}))
	finds.terrain = terrain
	finds.player = player
	add_child(finds)
	hud.player = player
	hud.finds = finds
	hud.shop = Shop.new()
	hud.shop.terrain = terrain
	hud.shop.ladder = ladder
	add_child(hud)
	Game.changed.connect(_grow_mound)
	Game.world = _state
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var depth := -player.position.y
	_light(depth, 1.0 - exp(-3.0 * delta))
	var layer := Hud.layer_at(depth)
	if layer > Game.layer:
		Game.layer = layer
		hud.say(Balance.CAMADAS[layer].fala, 6.0)
	_autosave -= delta
	if _autosave <= 0.0:
		_autosave = AUTOSAVE
		Game.save()


## Lá embaixo a luz do céu não chega.
func _light(depth: float, blend: float) -> void:
	var i := 0
	while i + 2 < AMBIENT.size() and depth > AMBIENT[i + 1][0]:
		i += 1
	var t := clampf(inverse_lerp(AMBIENT[i][0], AMBIENT[i + 1][0], depth), 0.0, 1.0)
	_env.ambient_light_color = _env.ambient_light_color.lerp((AMBIENT[i][1] as Color).lerp(AMBIENT[i + 1][1], t), blend)
	_env.ambient_light_energy = lerpf(_env.ambient_light_energy, lerpf(AMBIENT[i][2], AMBIENT[i + 1][2], t), blend)
	_sun.light_energy = lerpf(1.0, 0.0, smoothstep(30.0, 44.0, depth))
	_sun.visible = _sun.light_energy > 0.01


func _state() -> Dictionary:
	return {"terreno": terrain.snapshot(), "escada": ladder.bottom, "jogador": player.position, "giro": player.rotation.y,
		"recolhidas": finds.taken.duplicate(), "voando": finds.flying(), "maquinas": machines.state()}


func _bind_input() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
	if not InputMap.has_action("dig"):
		InputMap.add_action("dig")
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("dig", click)


func _build_light() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.52, 0.82)
	sky_mat.sky_horizon_color = Color(0.86, 0.88, 0.82)
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color(0.35, 0.3, 0.22)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	# Cor fixa: a luz do céu deixava o fundo do buraco azul.
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.93, 0.9, 0.85)
	_env.ambient_light_energy = 0.5
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun.rotation = Vector3(-0.95, 0.6, 0)
	_sun.light_color = Color(1.0, 0.94, 0.82)
	_sun.light_energy = 1.0
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 50.0
	add_child(_sun)


func _build_yard() -> void:
	var grass := ShaderMaterial.new()
	grass.shader = load("res://shaders/ground.gdshader")
	# Quatro placas de gramado em volta do buraco de 16 x 16 m.
	for b: Array in [[Vector3(36, 0.6, 10.25), Vector3(0, -0.3, -12.87)], [Vector3(36, 0.6, 10.25), Vector3(0, -0.3, 12.87)],
			[Vector3(10.25, 0.6, 15.5), Vector3(-12.87, -0.3, 0)], [Vector3(10.25, 0.6, 15.5), Vector3(12.87, -0.3, 0)]]:
		Shape.add(self, Shape.box(b[0]), grass, b[1])
		Shape.solid(self, b[0], b[1])
	var plank := Shape.mat(Color(0.72, 0.56, 0.36))
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2.0)
		if side != 1:   # o lado direito é o muro do vizinho
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			var board := Shape.box(Vector3(0.42, 1.7, 0.06))
			board.material = plank
			mm.mesh = board
			mm.instance_count = 68
			for i in 68:
				mm.set_instance_transform(i, Transform3D(turn, turn * Vector3(-16.75 + i * 0.5, 0.85 + sin(i * 2.1) * 0.04, -16.9)))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			add_child(mi)
		Shape.solid(self, Vector3(34, 5, 0.4), Vector3.ZERO).transform = Transform3D(turn, turn * Vector3(0, 2.5, -17.0))
	var brick := Shape.mat(Color(0.7, 0.42, 0.32))
	Shape.add(self, Shape.box(Vector3(0.35, 2.1, 34)), brick, Vector3(-16.9, 1.05, 0))
	# Casa.
	var wall := Shape.mat(Color(0.93, 0.86, 0.7))
	Shape.add(self, Shape.box(Vector3(12, 4, 5)), wall, Vector3(2, 2, 19.8))
	var roof := Shape.mat(Color(0.68, 0.3, 0.2))
	var prism := PrismMesh.new()
	prism.size = Vector3(13, 2.4, 6)
	Shape.add(self, prism, roof, Vector3(2, 5.2, 19.8))
	Shape.add(self, Shape.box(Vector3(1.1, 2.1, 0.1)), Shape.mat(Color(0.35, 0.5, 0.42)), Vector3(0, 1.05, 17.25))
	for x: float in [-2.4, 3.4, 6.2]:
		Shape.add(self, Shape.box(Vector3(1.4, 1.2, 0.1)), Shape.mat(Color(0.45, 0.68, 0.8), 0.3), Vector3(x, 1.9, 17.25))
	for t: Array in [[Vector3(12, 0, -13), 1.2], [Vector3(-13, 0, 12), 1.0], [Vector3(13, 0, 11), 0.8]]:
		var s: float = t[1]
		Shape.add(self, Shape.rod(0.28 * s, 0.18 * s, 2.6 * s), Shape.mat(Color(0.4, 0.26, 0.16)), t[0] + Vector3.UP * 1.3 * s)
		for o: Vector3 in [Vector3(0, 3.4, 0), Vector3(1.0, 2.8, 0.3), Vector3(-0.8, 2.9, -0.5)]:
			Shape.add(self, Shape.ball((1.5 if o.x == 0.0 else 1.0) * s), Shape.mat(Color(0.25, 0.46, 0.18)), t[0] + o * s)
		Shape.solid(self, Vector3(0.5, 3, 0.5) * s, t[0] + Vector3.UP * 1.5 * s)
	_mound = Shape.add(self, Shape.rod(1.0, 0.0, 0.75, 9), Shape.mat(Terrain.COLORS[0]), Vector3(-13.0, 0, -13.0))
	_grow_mound()


## O monte no canto do quintal cresce com tudo que já foi vendido.
func _grow_mound() -> void:
	if Game.sold_kg == _mound_kg:
		return
	_mound_kg = Game.sold_kg
	# Cresce rápido no começo e para antes de engolir a esteira.
	var size := 3.2 * (1.0 - exp(-pow(Game.sold_kg / 250000.0, 0.45)))
	_mound.visible = size > 0.01
	var tw := create_tween()
	tw.tween_property(_mound, "scale", Vector3.ONE * maxf(size, 0.01), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_mound, "position:y", size * 0.37, 0.5)
