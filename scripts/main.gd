extends Node3D
## Monta o quintal e liga as partes.

const AUTOSAVE := 20.0
## O clima de cada profundidade: [metros, luz ambiente, energia, cor da neblina, densidade da neblina].
const AMBIENT := [
	[0.0, Color(0.83, 0.87, 0.95), 0.46, Color(0.75, 0.86, 0.92), 0.0], [10.0, Color(0.90, 0.88, 0.90), 0.3, Color(0.37, 0.28, 0.24), 0.018], [20.0, Color(0.75, 0.80, 0.92), 0.2, Color(0.22, 0.24, 0.33), 0.03],
	[48.0, Color(0.69, 0.63, 0.87), 0.17, Color(0.19, 0.14, 0.30), 0.035], [78.0, Color(0.69, 0.63, 0.87), 0.17, Color(0.19, 0.14, 0.30), 0.035], [84.0, Color(0.68, 0.80, 0.91), 0.28, Color(0.38, 0.53, 0.65), 0.035],
	[118.0, Color(0.68, 0.80, 0.91), 0.26, Color(0.38, 0.53, 0.65), 0.035], [125.0, Color(0.65, 0.89, 0.77), 0.2, Color(0.14, 0.29, 0.23), 0.045], [158.0, Color(0.65, 0.89, 0.77), 0.2, Color(0.14, 0.29, 0.23), 0.045], [166.0, Color(0.94, 0.83, 0.67), 0.2, Color(0.37, 0.28, 0.18), 0.03]]

const KEYS := {
	"forward": [KEY_W], "back": [KEY_S], "left": [KEY_A], "right": [KEY_D], "run": [KEY_SHIFT], "jump": [KEY_SPACE],
	"use": [KEY_E], "rescue": [KEY_R], "tool1": [KEY_1], "tool2": [KEY_2], "tool3": [KEY_3], "tool4": [KEY_4], "tool5": [KEY_5], "tool6": [KEY_6], "tool7": [KEY_7], "light": [KEY_F], "build": [KEY_B], "shop": [KEY_TAB], "pause": [KEY_ESCAPE], "item1": [KEY_8], "item2": [KEY_9], "item3": [KEY_0],
	"refuel": [KEY_G], "stow": [KEY_X], "drop": [KEY_Q], "emote": [KEY_T], "rope": [KEY_C],
}

var terrain: Terrain
var ladder := Ladder.new()
var player := Player.new()
var finds := Finds.new()
var machines := Machines.new()
var decor := Decor.new()
var sacks := Sacks.new()
var shelf := Shelf.new()
var fx := Fx.new()
var gate := Gate.new()
var events := Events.new()
var crew := Crew.new()
var board := Board.new()
var home := Home.new()
var bunker := Bunker.new()
var dens: Array[Den] = []
var hud := Hud.new()
var radio: Radio

var _env := Environment.new()
var _sun := DirectionalLight3D.new()
var _sky := ShaderMaterial.new()
var _autosave := AUTOSAVE
var _chests: Array[Treasure] = []
var _mound: Node3D
var _mound_kg := -1.0
var _bought := {}            # enfeites já postos no quintal
var _dog: Node3D
var _again: Spot            # no monte de terra: tapar o buraco, depois do final


func _ready() -> void:
	_bind_input()
	_build_light()
	var saved: Dictionary
	if Net.guest:   # o buraco é o do dono da sala
		Game.visit(Net.world.comum)
		for i: int in Net.world.get("ouvidas", []):
			Game.heard[i] = true
		saved = Net.world.mundo
	else:
		saved = Game.load_save()
	terrain = Terrain.new(Game.hole())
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
		Station.make(self, "venda", "VENDA", Vector3(-2.6, 0, -9.4)),
		Station.make(self, "bancada", "BANCADA", Vector3(2.6, 0, -9.4)), shelf]
	(player.stations[0] as Station).player = player
	shelf.position = Vector3(-6.4, 0, -9.9)
	add_child(shelf)
	player.machines = machines
	player.sacks = sacks
	add_child(player)
	sacks.terrain = terrain
	sacks.player = player
	add_child(sacks)
	machines.terrain = terrain
	machines.player = player
	add_child(machines)
	machines.said.connect(func(text: String, seconds: float) -> void: hud.say(text, seconds))
	if not saved.is_empty():
		if Net.guest:
			player.position = Vector3(-1.5 + Net.slot(), 0.1, -9.0)
			player.rotation.y = PI
		else:
			player.position = saved.jogador
			player.rotation.y = saved.giro
		if terrain.sample(player.position + Vector3.UP) >= 128.0 and not Hideout.holds(player.position):
			player.to_surface()
		finds.taken = saved.recolhidas
		machines.restore(saved.get("maquinas", {}))
		sacks.restore(saved.get("sacos", {}))   # jogos salvos até a 1.2.1 não têm
	decor.terrain = terrain
	decor.player = player
	add_child(decor)
	decor.settle(machines)
	player.stations.append(decor)
	var lawn := Lawn.new()
	lawn.terrain = terrain
	add_child(lawn)
	gate.terrain = terrain
	gate.player = player
	add_child(gate)
	machines.home = decor.home
	var neighbor := Npc.make(self, "vizinho", Vector3(-17.75, 0.35, -6.0), PI / 2.0, player, terrain)
	player.stations.append(neighbor)
	var pump := Pump.new()
	pump.position = Vector3(5.6, 0, -9.6)
	add_child(pump)
	player.stations.append(pump)
	var spots := Treasure.places()
	for i in spots.size():
		var t := Treasure.new()
		t.id = i
		t.position = spots[i]
		t.player = player
		t.terrain = terrain
		add_child(t)
		t.opened.connect(func(id: int) -> void:
			if Net.guest:
				Net.chest.rpc_id(1, id)
			else:
				open_chest(id, multiplayer.get_unique_id()))
		player.stations.append(t)
		_chests.append(t)
	bunker.terrain = terrain
	bunker.player = player
	bunker.neighbor = neighbor
	bunker.chest = _chests[spots.find(Bunker.BRIBE)]
	add_child(bunker)
	for i in Terrain.DENS.size():
		var den := Den.new()
		den.id = i
		den.terrain = terrain
		den.player = player
		add_child(den)
		dens.append(den)
	finds.terrain = terrain
	finds.player = player
	add_child(finds)
	finds.cornered.connect(gate.play)
	for part: Node in [events, crew, board, home]:
		part.set("terrain", terrain)
		part.set("player", player)
	events.sacks = sacks
	board.finds = finds
	board.position = Vector3(9.4, 0, -10.2)
	home.said.connect(hud.tell)
	home.catalog.connect(hud.catalog.open)
	home.moved.connect(hud.blink)
	board.said.connect(hud.tell)
	events.said.connect(func(text: String, seconds: float) -> void: hud.say(text, seconds))
	crew.said.connect(func(text: String, seconds: float) -> void: hud.say(text, seconds))
	crew.raced.connect(func(text: String) -> void: hud._shout(text, 3.0, 64))
	crew.broken.connect(func(value: float) -> void:
		hud._shout("+" + Game.reais(value), 1.8)
		hud.say("O pedregulho se partiu. Metade era minério", 4.0))
	for part: Node in [events, crew, board, home]:
		add_child(part)
	_again = Spot.make(self, player, Vector3(-10.6, 1.0, -11.0), "Tapar o buraco e começar outro", hud.refill.open)
	gate.said.connect(func(text: String, seconds: float) -> void: hud.say(text, seconds))
	gate.finished.connect(func() -> void: hud.show_ending())
	hud.player = player
	hud.finds = finds
	hud.events = events
	hud.crew = crew
	hud.board = board
	for who: Node in [neighbor, decor.resident, shelf, bunker] + dens:
		who.said.connect(hud.tell)
	neighbor.chat.connect(hud.talk.open)
	neighbor.splashed.connect(hud.splash)
	var streets: Array[Node] = []
	for south: bool in [false, true]:
		var street := Street.new()
		street.player = player
		street.south = south
		add_child(street)
		streets.append(street)
	var hills := Hills.new()
	hills.player = player
	add_child(hills)
	_light(-player.position.y, 1.0)   # já abre na hora certa: a tela inicial não roda o _process
	Game.changed.connect(_furnish)
	_furnish()
	hud.shop = Shop.new()
	hud.shop.terrain = terrain
	hud.shop.ladder = ladder
	add_child(hud)
	Game.changed.connect(_grow_mound)
	if not Net.guest:   # visita não salva: o seu buraco continua como estava
		Game.world = _state
	Graphics.apply(get_tree(), Game.video)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Net.enter(self)
	if Game.title and not Net.guest:
		var opening := Opening.new()
		opening.player = player
		opening.awake.append(terrain)
		opening.awake.append_array(streets)
		add_child(opening)
		hud.show_title()
		hud.menu.begun.connect(opening.finish)
		Updater.check()
	Game.title = false


## Quem decide é o dono da sala: um baú só paga uma vez.
func open_chest(id: int, who: int) -> void:
	if id < 0 or id >= _chests.size() or Game.chests.has(id):
		return
	var value := (Balance.SUBORNO if _chests[id].position == Bunker.BRIBE else Balance.chest_value(-_chests[id].position.y)) * Game.mult("premio")
	var luck := randf()
	var extra := "furia" if luck < 0.35 else ("gasolina" if luck < 0.7 and Game.owned.has("jato") else "")
	Game.earn(value)
	chest_prize(id, who, value, extra)
	if Net.on:
		Net.chest_open.rpc(id, who, value, extra)
	Game.save()


func chest_prize(id: int, who: int, value: float, extra: String) -> void:
	if id < 0 or id >= _chests.size():
		return
	Game.chests[id] = true
	fx.confetti(_chests[id].global_position + Vector3.UP * 0.9)
	var mine := who == multiplayer.get_unique_id()
	Sfx.play("bau", 0.6 if mine else 0.3)
	if mine:
		Feats.add("bau")
		if extra == "furia":
			Game.fury = Balance.RECOMPENSA.furia
		elif extra == "gasolina":
			Game.fuel = Game.tank()
	hud.celebrate_chest("" if mine else str(Net.people.get(who, {}).get("nome", "Alguém")), value, extra)


## A cada 10 m a mais que alguém na sala alcança, um prêmio.
func _check_record() -> void:
	var deep := 0.0
	for at in Net.bodies():
		deep = maxf(deep, -at.y)
	if Net.guest or deep < Game.record + Balance.RECOMPENSA.recorde:
		return
	Game.record = floorf(deep / Balance.RECOMPENSA.recorde) * Balance.RECOMPENSA.recorde
	var value := Balance.record_value(Game.record)
	Game.earn(value)
	hud.celebrate_record(Game.record, value)
	if Net.on:
		Net.mark.rpc(Game.record, value)


func _process(delta: float) -> void:
	_again.on = Game.ended
	_again.ok = not Net.guest
	_again.text = "Tapar o buraco e começar outro" if _again.ok else "Só quem abriu a sala pode tapar o buraco"
	var depth := -player.position.y
	_light(depth, 1.0 - exp(-3.0 * delta))
	Feats.reach("fundo", depth)
	_check_record()
	if _dog and depth < 4.0:   # abana o rabo mais rápido quando você chega perto
		var fond := clampf(1.0 - _dog.position.distance_to(player.position) / 6.0, 0.0, 1.0)
		(_dog.find_child("rabo*", true, false) as Node3D).rotation.z = sin(Time.get_ticks_msec() * lerpf(0.004, 0.022, fond)) * 0.6
	var layer := Hud.layer_at(depth)
	Sfx.breathe(depth, gate.heat)
	fx.breathe(player.position, layer)
	if layer > Game.layer:
		Game.layer = layer
		hud.say(Balance.CAMADAS[layer].fala, 6.0)
	_autosave -= delta
	if _autosave <= 0.0:
		_autosave = AUTOSAVE
		Game.save()


## A hora do dia vale no quintal e some aos poucos: lá embaixo a luz do céu não chega.
func _light(depth: float, blend: float) -> void:
	var i := 0
	while i + 2 < AMBIENT.size() and depth > AMBIENT[i + 1][0]:
		i += 1
	var now := Day.at(Game.played)
	var top: Array = [0.0, now[0], now[1], now[2], 0.0] if i == 0 else AMBIENT[i]
	var t := clampf(inverse_lerp(AMBIENT[i][0], AMBIENT[i + 1][0], depth), 0.0, 1.0)
	_env.ambient_light_color = _env.ambient_light_color.lerp((top[1] as Color).lerp(AMBIENT[i + 1][1], t), blend)
	_env.ambient_light_energy = lerpf(_env.ambient_light_energy, lerpf(top[2], AMBIENT[i + 1][2], t), blend)
	var mist: Color = (top[3] as Color).lerp(AMBIENT[i + 1][3], t)
	var under := smoothstep(1.0, 9.0, depth)
	_env.fog_light_color = _env.fog_light_color.lerp(mist, blend)
	_env.fog_depth_begin = lerpf(_env.fog_depth_begin, lerpf(26.0, 5.0, under), blend)
	_env.fog_depth_end = lerpf(_env.fog_depth_end, lerpf(230.0, 42.0, under), blend)
	_env.volumetric_fog_albedo = _env.fog_light_color
	_env.volumetric_fog_density = lerpf(_env.volumetric_fog_density, lerpf(AMBIENT[i][4], AMBIENT[i + 1][4], t), blend)
	_env.volumetric_fog_enabled = Game.video.efeitos > 1   # sempre: ligar só ao descer travava um quadro de 19 ms
	_sun.light_energy = now[4] * (1.0 - smoothstep(30.0, 44.0, depth))
	_sun.light_color = now[3]
	_sun.rotation = now.giro
	_sky.set_shader_parameter("night", now.noite)
	_sky.set_shader_parameter("dusk", now.poente)
	_sky.set_shader_parameter("moon", now.luar)
	Day.lamps(get_tree(), now.noite)
	_sun.visible = _sun.light_energy > 0.01


func _state() -> Dictionary:
	return {"terreno": terrain.snapshot(), "escada": ladder.bottom, "jogador": player.position, "giro": player.rotation.y,
		"recolhidas": finds.taken.duplicate(), "voando": finds.flying(), "maquinas": machines.state(), "sacos": sacks.state()}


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
	_sky.shader = load("res://shaders/sky.gdshader")
	_sky.set_shader_parameter("brush", load("res://assets/textures/pincel.png"))
	var sky := Sky.new()
	sky.sky_material = _sky
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	# Cor fixa: a luz do céu deixava o fundo do buraco azul.
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = AMBIENT[0][1]   # sombra fria contra o sol quente
	_env.ambient_light_energy = AMBIENT[0][2]
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR   # cores chapadas, como tinta
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.06
	_env.adjustment_saturation = 0.78
	# Sombra de contato: escurece cantos e onde as coisas encostam.
	_env.ssao_radius = 1.1
	_env.ssao_intensity = 2.6
	_env.ssao_light_affect = 0.3
	# Só o que passa do branco (cristal, lâmpada, sol) espalha luz.
	_env.glow_intensity = 0.7
	_env.glow_bloom = 0.02
	_env.glow_hdr_threshold = 1.15
	_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_density = 0.75
	_env.fog_sky_affect = 0.0
	_env.fog_light_color = AMBIENT[0][3]
	_env.fog_depth_begin = 26.0
	_env.fog_depth_end = 230.0
	_env.volumetric_fog_density = 0.0
	_env.volumetric_fog_length = 32.0
	_env.volumetric_fog_ambient_inject = 0.6
	_env.volumetric_fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.add_to_group("ambiente")
	we.environment = _env
	add_child(we)
	_sun.shadow_enabled = true
	_sun.add_to_group("sombra")
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 50.0
	_sun.light_cull_mask = ~(2 | Bunker.LAYER)   # as mãos têm luz própria (hands.gd), e no bunker não bate sol
	add_child(_sun)


func _build_yard() -> void:
	var grass := terrain.material
	# Quatro placas de gramado em volta do buraco de 16 x 16 m, até bem depois da cerca.
	for b: Array in [[Vector3(140, 0.6, 62.25), Vector3(0, -0.3, -38.87)], [Vector3(140, 0.6, 62.25), Vector3(0, -0.3, 38.87)],
			[Vector3(62.25, 0.6, 15.5), Vector3(-38.87, -0.3, 0)], [Vector3(62.25, 0.6, 15.5), Vector3(38.87, -0.3, 0)]]:
		Shape.add(self, Shape.box(b[0]), grass, b[1])
		Shape.solid(self, b[0], b[1])
	var boards: Array[Transform3D] = []
	var bricks: Array[Transform3D] = []
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2.0)
		if side == 1:   # o muro do vizinho
			for i in 12:
				bricks.append(Transform3D(turn, turn * Vector3(-17.0 + (i + 0.5) * 34.0 / 12.0, 0, -16.9)))
		else:
			for i in 17:
				var at := turn * Vector3(-16.0 + i * 2.0, 0, -16.9)
				if side != 2 or at.x < -4.0 or at.x > 8.0:   # a casa fecha o resto
					boards.append(Transform3D(turn, at))
		Shape.solid(self, Vector3(34, 5, 0.4), Vector3.ZERO).transform = Transform3D(turn, turn * Vector3(0, 2.5, -17.0))
	Models.many(self, "cerca", boards)
	Models.many(self, "muro", bricks)
	Models.put(self, "casa", Vector3(2, 0, 19.8), PI)
	Models.put(self, "casa", Vector3(-27, 0, -3), PI / 2.0, 1.05)   # a do vizinho
	for t: Array in [["arvore", Vector3(12.6, 0, -13), 1.1], ["bananeira", Vector3(-13.4, 0, 12.6), 1.25], ["arvore", Vector3(13, 0, 12), 0.85]]:
		Models.put(self, t[0], t[1], t[2] * 4.0, t[2])
		Shape.solid(self, Vector3(0.6, 3, 0.6), t[1] + Vector3.UP * 1.5)
	for t: Array in [["arvore", Vector3(-8, 0, -23), 1.5], ["bananeira", Vector3(3, 0, -20.5), 1.5], ["arvore", Vector3(23, 0, -4), 1.7], ["arvore", Vector3(-23, 0, 10), 1.4], ["bananeira", Vector3(20.5, 0, 8), 1.6]]:
		Models.put(self, t[0], t[1], t[2] * 5.0, t[2])
	# O radinho do vizinho, em cima do muro.
	radio = Radio.new()
	radio.player = player
	radio.position = Vector3(-17.0, 2.2, -3.9)
	add_child(radio)
	Shape.add(radio, Shape.box(Vector3(0.18, 0.32, 0.56)), Shape.mat(Color(0.9, 0.3, 0.25)), Vector3(0, 0.1, 0))
	for z: float in [-0.15, 0.15]:
		Shape.add(radio, Shape.rod(0.1, 0.1, 0.04, 14), Shape.mat(Color(0.98, 0.9, 0.72)), Vector3(0.1, 0.08, z), Vector3(0, 0, PI / 2.0))
		Shape.add(radio, Shape.rod(0.045, 0.045, 0.05, 10), Shape.mat(Color(0.2, 0.13, 0.12)), Vector3(0.11, 0.08, z), Vector3(0, 0, PI / 2.0))
	Shape.add(radio, Shape.rod(0.012, 0.012, 0.6, 5), Shape.mat(Color(0.75, 0.78, 0.85)), Vector3(0, 0.5, 0.33), Vector3(0.4, 0, 0))
	Models.put(self, "varal", Vector3(-7.4, 0, 13.4), PI)
	Models.put(self, "gnomo", Vector3(-3.6, 0, 9.3), PI - 0.3, 1.1)
	for t: Array in [["churrasqueira", Vector3(7.6, 0, 14.2), 0.4, Vector3(0.9, 1.2, 0.9)], ["cadeira", Vector3(5.6, 0, 13.4), 2.6, Vector3(0.6, 0.9, 0.6)], ["casinha", Vector3(14.6, 0, 3.0), -PI / 2.0, Vector3(1.2, 1.3, 1.2)]]:
		Models.put(self, t[0], t[1], t[2])
		Shape.solid(self, t[3], t[1] + Vector3.UP * t[3].y / 2.0)
	_mark_area()
	_plant()
	# De noite: a luz da porta, a do vizinho e dois postes, para dar para trabalhar.
	Day.lamp(self, Vector3(1.2, 2.6, 16.2), 11.0, 1.3)
	Day.lamp(self, Vector3(-23.2, 3.0, -3.8), 9.0, 1.2)
	for p: Array in [[Vector3(0.2, 0, -15.4), 0.0], [Vector3(9.6, 0, 10.4), -2.4], [Vector3(-10.4, 0, 9.6), 2.4]]:
		Models.put(self, "poste", p[0], p[1], 0.62)
		Day.lamp(self, p[0] + Vector3(0, 3.2, 1.6).rotated(Vector3.UP, p[1]), 15.0, 3.6)
	for c: Array in [[Vector3(-34, 47, -66), 3.8], [Vector3(30, 53, -74), 4.6], [Vector3(76, 48, 8), 4.0], [Vector3(-74, 53, 30), 4.8], [Vector3(26, 66, 84), 4.4], [Vector3(-22, 62, 52), 3.0]]:
		Models.shadeless(Models.put(self, "nuvem", c[0], atan2(-c[0].x, -c[0].z), c[1]))
	_mound = Models.put(self, "monte", Vector3(-13.0, 0, -13.0))
	_grow_mound()


## Faixa pintada, cones e letreiro em volta dos 16 x 16 m que cedem: dali para fora ninguém cava.
func _mark_area() -> void:
	var dashes: Array[Transform3D] = []
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2.0)
		for i in 9:
			dashes.append(Transform3D(turn, turn * Vector3(-8.2 + (i + 0.5) * 16.4 / 9.0, 0.012, -8.2)))
		Models.put(self, "cone", turn * Vector3(-8.3, 0, -8.3), side * 1.3, 1.15)
		var text := Station.plate(self, "CAVE AQUI DENTRO", turn * Vector3(4.6 if side % 2 == 0 else 0.0, 0.03, -8.75), 0.0042)
		text.rotation = Vector3(-PI / 2.0, side * PI / 2.0, 0)
		text.shaded = false
	Shape.many(self, Shape.box(Vector3(1.25, 0.03, 0.2)), Shape.mat(Color("fff4da")), dashes).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Enfeites comprados na banca aparecem no quintal.
func _furnish() -> void:
	for id: String in ["flamingo", "caramelo", "luzes", "piscina"]:
		if not Game.owned.has(id) or _bought.has(id):
			continue
		_bought[id] = true
		match id:
			"flamingo":
				for f: Array in [[Vector3(10.6, 0, 6.2), 0.4], [Vector3(11.5, 0, 7.0), -0.5], [Vector3(10.4, 0, 7.6), 1.4]]:
					Models.put(self, "flamingo", f[0], f[1] - PI / 2.0, 1.1)
			"caramelo":
				_dog = Models.put(self, "caramelo", Vector3(-10.0, 0, -7.4), 0.9, 1.15)
			"luzes":
				Models.put(self, "luzes", Vector3(0, 0, 10.4), 0.0)
				var glow := OmniLight3D.new()
				glow.position = Vector3(0, 2.8, 10.2)
				glow.light_color = Color(1.0, 0.8, 0.5)
				glow.omni_range = 9.0
				glow.light_energy = 0.5
				glow.light_cull_mask = ~2
				add_child(glow)
			"piscina":
				Models.put(self, "piscina", Vector3(12.4, 0, -4.6), 0.6)
				Shape.solid(self, Vector3(3.0, 0.45, 3.0), Vector3(12.4, 0.22, -4.6))


## Capim, flores e arbustos espalhados pelo gramado, longe do buraco e das bancas.
func _plant() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var tufts: Array[Transform3D] = []
	var flowers: Array[Transform3D] = []
	while tufts.size() < 280:
		var at := Vector3(rng.randf_range(-16.4, 16.4), 0, rng.randf_range(-16.4, 16.4))
		if absf(at.x) < 8.5 and absf(at.z) < 8.5 or absf(at.x) < 9.0 and at.z < -8.0 and at.z > -12.0:
			continue
		var place := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.4)), at)
		tufts.append(place)
		if tufts.size() % 6 == 0:
			flowers.append(place.translated(Vector3(0.2, 0, 0.1)))
	for id: String in ["tufo", "flor"]:
		var mm := Models.many(self, id, tufts if id == "tufo" else flowers)
		mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mm.add_to_group("mato")
	var bushes: Array[Transform3D] = []
	for at: Vector3 in [Vector3(-3.2, 0, 16.4), Vector3(7.6, 0, 16.5), Vector3(-11, 0, 16.0), Vector3(16, 0, -6), Vector3(16, 0, 7), Vector3(-15.9, 0, 3), Vector3(-15.8, 0, 7.5), Vector3(6, 0, -16), Vector3(-6, 0, -16)]:
		bushes.append(Transform3D(Basis(Vector3.UP, at.x).scaled(Vector3.ONE * (1.0 + 0.3 * sin(at.z))), at))
	Models.many(self, "arbusto", bushes)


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
