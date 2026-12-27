class_name Player
extends CharacterBody3D

signal said(text: String, seconds: float)
signal gained(value: float, lucky: bool)   # um golpe rendeu isto
signal warmed(stage: int)                  # o embalo subiu de degrau: 1, 2 ou 3

const RADIUS := 0.3
const RING := {"cristal": "cristal", "ouro": "metal", "ferro": "metal", "cobre": "metal", "ladrilho": "ladrilho"}

var terrain: Terrain
var fx: Fx
var ladder: Ladder
var stations: Array[Node3D] = []   # tudo que responde a E: in_reach, center, prompt e use

const SENSITIVITY := 0.0022
var pitch := -0.85
var can_reach := false
var aim := ""              # o que a mira encontra: "", "cava", "duro", "ocupado" ou "fora"
var gaze: Node3D           # numa conversa: o olhar vai para quem fala
var watch: Node3D          # cena final: o olhar segue isto e os controles esperam
var guide := Vector3.INF   # cena final: para onde ele anda sozinho
var rumble := 0.0          # tremor contínuo do chão
var machines: Machines
var sacks: Sacks
var near: Node3D           # banca ao alcance de E
var targets: Array[Node] = []   # o que a ferramenta acerta além da terra: struck(de, direção, alcance)
var water := -INF          # altura da água da enchente
var woozy := 0.0           # respirando gás
var tow := 0               # quem está puxando você pela corda; 0 = ninguém
var towed := 0.0           # s sem sair do lugar na corda
var rescue := 0.0          # 0..1 enquanto segura R
var packing := 0.0         # 0..1 enquanto segura X na escavadora
var stunned := 0.0
var knocked := 0.0         # s no chão depois de uma ferramentada de um amigo

var camera := Camera3D.new()
var hands := Hands.new()
var light := SpotLight3D.new()

var emote := ""             # gesto da roda: a câmera sai para mostrar você
var facing := Vector2.ZERO   # giro e inclinação de antes do gesto, que voltam no fim

var flying := false        # mochila a jato ligada
var warm := 0.0            # embalo, de 0 a 1

var _me: Avatar             # você, visto de fora
var _cool := 0.0           # s de folga antes de o embalo cair
var _stage := 0
var _air := 0.0            # s sem pisar no chão
var _flame := Fx.flame()
var _jet_sound := Sfx.loop_3d("jato")
var _swing := -1.0         # andamento do golpe; -1 = parado
var _landed := false       # o golpe atual já acertou
var _shake := 0.0
var _walk := 0.0
var _fall := 0.0
var _dip := 0.0            # joelhos ao cair
var _climb_sound := 0.0
var _climbing := false
var _exit := Vector3.INF   # saindo do topo da escada
var _roll := 0.0           # 0 em pé, 1 deitado
var _sway := 0.0           # o gás passando aos poucos
var _spare := 0.0          # s sem poder cair de novo


func _ready() -> void:
	floor_max_angle = deg_to_rad(58.0)
	floor_snap_length = 0.35
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = RADIUS
	capsule.height = 1.75
	shape.shape = capsule
	shape.position.y = 0.875
	add_child(shape)
	camera.fov = Game.fov
	camera.near = 0.05
	camera.far = 220
	add_child(camera)
	camera.add_child(hands)
	var ink := Shape.add(camera, QuadMesh.new(), ShaderMaterial.new(), Vector3(0, 0, -1))
	(ink.mesh.surface_get_material(0) as ShaderMaterial).shader = load("res://shaders/ink.gdshader")
	(ink.mesh.surface_get_material(0) as ShaderMaterial).render_priority = -100   # antes da poeira
	ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.extra_cull_margin = 16000.0
	light.position = Vector3(-0.25, 0.1, 0.1)
	light.light_color = Color(1.0, 0.93, 0.8)
	light.spot_attenuation = 0.45   # cai devagar: longe ainda clareia, perto não estoura
	light.spot_angle_attenuation = 1.6
	light.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
	light.shadow_enabled = true
	light.add_to_group("sombra")
	ink.add_to_group("contorno")
	_flame.position = Vector3(0, 0.75, 0.3)
	add_child(_flame)
	add_child(_jet_sound)
	hands.color = Avatar.CORES[Game.shirt]
	light.visible = Game.owned.has("lanterna")
	camera.add_child(light)
	_set_light()
	Game.bought.connect(func(id: String) -> void:
		if id == "lanterna":
			light.show())
	Game.changed.connect(_set_light)
	hands.show_tool(Game.tool)
	Game.changed.connect(func() -> void: hands.show_tool(Game.tool))


func _unhandled_input(event: InputEvent) -> void:
	if watch or Game.busy:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= event.screen_relative.x * SENSITIVITY * Game.mouse
		pitch = clampf(pitch - event.screen_relative.y * SENSITIVITY * Game.mouse, -1.5, 1.5)
		hands.sway += Vector2(-event.screen_relative.x, event.screen_relative.y)
	elif event.is_action_pressed("use") and near and stunned <= 0.0 and knocked <= 0.0:
		near.use()
	elif event.is_action_pressed("drop") and _free():
		sacks.drop()
	elif event.is_action_pressed("refuel") and near is Drill:
		near.refuel()
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var mine := Balance.FERRAMENTAS.keys().filter(func(id: String) -> bool: return id == "colher" or Game.owned.has(id))
		_pick(mine[posmod(mine.find(Game.tool) + (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), mine.size())])
	elif event.is_action_pressed("light") and Game.owned.has("lanterna"):
		light.visible = not light.visible
		Sfx.play("clique", 0.5)
	elif _free():
		for i in Balance.USOS.size():
			if event.is_action_pressed("item%d" % (i + 1)):
				_use_item(Balance.USOS.keys()[i])
	for i in Balance.FERRAMENTAS.size():
		if event.is_action_pressed("tool%d" % (i + 1)):
			_pick(Balance.FERRAMENTAS.keys()[i])


func _set_light() -> void:
	var far := Game.mult("luz")
	light.spot_range = 16.0 * far
	light.spot_angle = 44.0 if far == 1.0 else 54.0
	light.light_energy = 1.7 * far


func _pick(id: String) -> void:
	if _swing < 0.0:
		Game.pick_tool(id)


func _physics_process(delta: float) -> void:
	stunned = maxf(stunned - delta, 0.0)
	_rescue(delta)
	_perform(delta)
	if watch:
		_look_at(watch.global_position, delta)
	elif gaze:
		_look_at(gaze.global_position, delta)
	knocked = maxf(knocked - delta, 0.0)
	_spare -= delta
	if _exit != Vector3.INF:
		_leave_ladder(delta)
	elif tow:
		_be_towed(delta)
	else:
		_move(delta)
	_dig(delta)
	_flame.emitting = flying
	_jet_sound.stream_paused = not flying
	_find_station()
	_pack(delta)
	_view(delta)


## Tonto, na cena final ou com um menu aberto, ninguém anda.
func _free() -> bool:
	return stunned <= 0.0 and knocked <= 0.0 and not watch and not Game.busy and emote == ""


## Faz um gesto da roda. Você se vê de fora, de frente, e o mouse gira a câmera em volta.
func start_emote(id: String) -> void:
	stop_emote()
	if not _free() or _climbing or _exit != Vector3.INF or not is_on_floor():
		said.emit("Pare no chão para fazer um gesto", 2.5)
		return
	emote = id
	facing = Vector2(rotation.y, pitch)
	_swing = -1.0
	_me = Avatar.new()
	_me.look = Net.me()
	_me.position = position
	_me.goal = position
	_me.yaw = facing.x
	_me.pitch = facing.y
	get_parent().add_child(_me)
	_me._tag.hide()
	_me.act(id)
	rotation.y += PI - 0.45
	pitch = -0.12
	if Net.on:
		Net.gesture.rpc(id)


func stop_emote() -> void:
	if emote == "":
		return
	emote = ""
	guide = Vector3.INF
	_me.queue_free()
	_me = null
	rotation.y = facing.x
	pitch = facing.y
	camera.position = Vector3(0, Balance.JOGADOR.olhos, 0)
	if Net.on:
		Net.gesture.rpc("")


## Qualquer tecla de agir acaba com o gesto e já vale: ninguém fica preso dançando.
func _perform(delta: float) -> void:
	if emote == "":
		return
	_me.goal = position
	if _me.partner and is_instance_valid(_me.partner):   # os dois chegam perto e se olham
		var way := _me.partner.position - position
		facing.x = atan2(-way.x, -way.z)
		_me.yaw = facing.x
		guide = _me.spot - Vector3(way.x, 0, way.z).normalized() * (0.36 if emote == "toca" else 0.3)
		if _me.met < Emote.BATE:
			Feats.reach("dupla", 1.0)
	var act := ["forward", "back", "left", "right", "jump", "dig", "use", "drop", "rescue"].any(func(a: String) -> bool: return Input.is_action_just_pressed(a)) and not Game.busy
	if act or _me.emote == "" or knocked > 0.0 or watch or gaze or _air > 0.3:
		stop_emote()


## Recua a câmera até 2,8 m, ou até a parede.
func _orbit() -> void:
	var pivot := position + Vector3.UP * 1.25
	var back := camera.global_basis.z
	var far := 0.3
	while far < 2.8 and not sacks.is_solid(pivot + back * (far + 0.3)):
		far += 0.1
	var ray := PhysicsRayQueryParameters3D.create(pivot, pivot + back * (far + 0.25), 1, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit:
		far = maxf(pivot.distance_to(hit.position) - 0.25, 0.3)
	camera.global_position = pivot + back * far


func can_fly() -> bool:
	return Game.owned.has("jato") and Game.fuel > 0.0


func is_digging() -> bool:
	return _swing >= 0.0


func _move(delta: float) -> void:
	var input := Input.get_vector("left", "right", "forward", "back") if _free() else Vector2.ZERO
	var run := Input.is_action_pressed("run")
	var jump := Input.is_action_pressed("jump") and _free()
	if ladder.touches(position) and not can_fly():
		if jump and not _climbing:
			_climbing = true
		if _climbing:
			_climb(input, jump, run, delta)
			return
	_climbing = false
	var on_rope := ladder.touches(position)
	if on_rope:   # escorrega pela corda em vez de cair
		velocity.y = maxf(velocity.y, -Balance.JOGADOR.escorrega * Game.mult("escada"))

	var wish := basis * Vector3(input.x, 0, input.y) * (Balance.JOGADOR.corre if run else Balance.JOGADOR.anda) * Game.mult("anda") * (1.0 - 0.45 * woozy)
	if guide != Vector3.INF:
		var way := Vector3(guide.x - position.x, 0, guide.z - position.z)
		wish = way.limit_length(1.0) * Balance.JOGADOR.anda * 0.7
	var grip := 12.0 if is_on_floor() else 4.0
	if knocked > 0.0:   # rola em vez de parar na hora
		grip = 1.5
	var flat := Vector3(velocity.x, 0, velocity.z).lerp(wish, 1.0 - exp(-grip * delta))
	velocity = Vector3(flat.x, velocity.y - 14.0 * delta, flat.z)
	var wet := position.y + 0.3 < water
	if position.y + 1.2 < water:   # boia até a cabeça ficar de fora; Espaço nada mais rápido
		velocity.y = move_toward(velocity.y, 4.5 if jump else 1.8, 40.0 * delta)
	_air = 0.0 if is_on_floor() else _air + delta
	if is_on_floor() and jump:
		velocity.y = Balance.JOGADOR.pulo * Game.mult("pulo")
	_fly(jump, delta)
	_fall = minf(velocity.y, 0.0) * float(not wet)   # a água amortece
	move_and_slide()
	if _bounce():
		return
	if is_on_floor():
		if _fall < -4.0:
			_land(minf(-_fall, Balance.JOGADOR.queda_ruim) if on_rope else -_fall)
		var before := _walk
		_walk += flat.length() * delta / 1.6 * float(knocked <= 0.0)
		if int(_walk) != int(before):
			if position.y > -15.0:
				Sfx.play("passo", 0.16)
			else:
				Sfx.play("passo_pedra", 0.13)
	# Segurança: nunca atravessa o fundo nem sai do quintal.
	if position.y < -201.0 or (absf(position.x) > 17.0 or absf(position.z) > 17.0) and not Hideout.holds(position):
		to_surface()


## Um amigo puxa pela corda: sobe e depois vai até ele. Espaço solta; se enroscar, solta sozinha.
func _be_towed(delta: float) -> void:
	var friend: Avatar = Net.avatars.get(tow)
	if friend == null or not _free() or Input.is_action_just_pressed("jump"):
		tow = 0
		return
	var way := friend.goal - position
	var flat := Vector3(way.x, 0, way.z)
	velocity = flat.limit_length(1.5) + Vector3.UP * 7.0 if way.y > -0.3 else flat.normalized() * 5.0
	var before := position
	move_and_slide()
	_air = 0.0
	flying = false
	_climbing = false
	towed = towed + delta if position.distance_to(before) < 0.4 * delta else 0.0
	if way.y < 0.2 and flat.length() < 0.9:   # ao lado do amigo, com chão embaixo
		tow = 0
		velocity = Vector3.ZERO
	elif towed > 1.5:
		tow = 0
		said.emit("A corda enroscou e soltou", 3.0)


## Segurar Espaço no ar liga o jato.
func _fly(jump: bool, delta: float) -> void:
	flying = jump and _air > 0.18 and can_fly()
	if not flying:
		return
	Game.fuel -= Balance.JATO.gasta * Game.mult("gasta") * delta
	Feats.add("voo", delta)
	var top: float = Balance.JATO.sobe * Game.mult("jato") if position.y < 4.0 else 0.0   # não passa do muro
	velocity.y = move_toward(velocity.y, top, 34.0 * delta)
	_shake = maxf(_shake, 0.3)
	if Game.fuel <= 0.0:
		Game.fuel = 0.0
		Feats.add("pane")
		said.emit("Acabou a gasolina. Boa sorte com a parte de baixo", 4.0)
		Sfx.play("clique", 0.6, 0.6)


## Cogumelo gigante: devolve a queda para cima.
func _bounce() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if _fall < -2.0 and c.get_normal().y > 0.5 and (c.get_collider() as Node).is_in_group("trampolim"):
			velocity.y = clampf(-_fall * 0.95, 7.5, 15.0)
			_dip = 0.15
			_air = 0.0
			Feats.add("quique")
			Sfx.play("boing", 0.3)
			return true
	return false


func _climb(input: Vector2, jump: bool, run: bool, delta: float) -> void:
	var up := 1.0 if jump or input.y < -0.1 else (-1.0 if input.y > 0.1 else 0.0)
	if up < 0.0 and position.y <= ladder.bottom + 0.35 or absf(input.x) > 0.5 and not jump:
		_climbing = false
		return
	var speed: float = Balance.JOGADOR.escada * Game.mult("escada") * (1.7 if run else 1.0)
	velocity = Vector3((ladder.AT.x - position.x) * 5.0, up * speed, (ladder.AT.z + 0.32 - position.z) * 5.0)
	move_and_slide()
	_climb_sound -= absf(up) * speed * delta
	if _climb_sound <= 0.0:
		_climb_sound = 0.75
		Sfx.play("corda", 0.25)
	if position.y > 0.25 and up > 0.0:
		_climbing = false
		_exit = ladder.EXIT


func _leave_ladder(delta: float) -> void:
	position = position.move_toward(_exit, 5.0 * delta)
	velocity = Vector3.ZERO
	if position.distance_to(_exit) < 0.05:
		_exit = Vector3.INF


func _land(speed: float) -> void:
	_dip = minf(speed * 0.02, 0.3)
	Sfx.play("queda", clampf(speed * 0.05, 0.1, 0.8))
	if speed > Balance.JOGADOR.queda_ruim:
		Feats.add("queda")
		if Game.mult("queda") == 0.0:
			return
		stunned = Balance.JOGADOR.tonto
		_shake = 1.0
		if Game.load_kg() > 0.0:
			Game.lose(Balance.JOGADOR.perde_queda)
			said.emit("Caiu feio e espalhou parte da carga", 3.0)
		else:
			said.emit("Caiu feio, mas o orgulho amorteceu", 3.0)


## Segurar R devolve à superfície, com parte da carga perdida.
func _rescue(delta: float) -> void:
	if not Input.is_action_pressed("rescue") or position.y > -0.2 or watch or Game.busy:
		rescue = 0.0
		return
	rescue += delta / Balance.JOGADOR.segura_resgate
	if rescue >= 1.0:
		rescue = 0.0
		Game.lose(Balance.JOGADOR.perde_resgate * Game.mult("resgate"))
		to_surface()
		said.emit("De volta ao quintal. Parte da carga ficou pelo caminho", 4.0)


## Segurar X guarda a escavadora.
func _pack(delta: float) -> void:
	if not (near is Drill and Input.is_action_pressed("stow") and _free()):
		packing = 0.0
		return
	packing += delta / 0.8
	if packing >= 1.0:
		packing = 0.0
		machines.stow()
		Sfx.play("item", 0.5, 0.7)
		said.emit("Escavadora guardada. Aperte B para montar em outro lugar", 4.0)


func to_surface() -> void:
	position = ladder.EXIT
	velocity = Vector3.ZERO
	_climbing = false


func _dig(delta: float) -> void:
	if emote != "":
		can_reach = false
		aim = ""
		fx.mark(position, Vector3.UP, 1.0, "")
		return
	var tool: Dictionary = Balance.FERRAMENTAS[Game.tool]
	var from := camera.global_position
	var dir := -camera.global_basis.z
	var hit := terrain.raycast(from, dir, tool.alcance)
	var sack := sacks.blocks(from, dir, minf(tool.alcance, from.distance_to(hit)))
	if sack:
		hit = Vector3.INF
	can_reach = hit != Vector3.INF
	aim = "saco" if sack else _aim_at(from, dir, hit, tool)
	fx.mark(hit, -dir, tool.raio * Game.mult("raio"), aim)
	_cool -= delta
	if _cool <= 0.0:
		warm = move_toward(warm, 0.0, delta * 0.35)
		_stage = mini(_stage, int(warm * 3.0))
	if _swing < 0.0:
		if not Input.is_action_pressed("dig") or machines.building != "" or _climbing or not _free():
			return
		_swing = 0.0
		_landed = false
	_swing += delta / tool.golpe * Game.mult("ritmo")
	if not _landed and _swing >= tool.impacto:
		_landed = true
		var reach: float = minf(tool.alcance, from.distance_to(hit)) if can_reach else tool.alcance
		if _whack(from, dir, tool, hit) or targets.any(func(t: Node) -> bool: return t.struck(from, dir, reach)):
			_shake = maxf(_shake, tool.tremor)
		elif can_reach:
			_strike(hit, dir, tool)
		elif aim == "fora":
			Sfx.play("passo", 0.4)
			said.emit("O gramado fica. Cave dentro da faixa branca", 2.5)
		elif aim == "saco":
			Sfx.play("passo", 0.4)
			said.emit("Há um saco no caminho. Aperte E para pegar", 2.5)
	if _swing >= 1.0:
		_swing = -1.0


func _strike(hit: Vector3, dir: Vector3, tool: Dictionary) -> void:
	var kind := terrain.kind_at(hit)
	var stuff: String = Terrain.KINDS[kind]
	var hard: bool = Balance.MATERIAIS[stuff].dureza > 3.0
	fx.hit(hit, -dir, Terrain.COLORS[kind], tool.raio - 0.4)
	var wide: float = tool.raio * Game.mult("raio")
	_shake = maxf(_shake, tool.tremor)
	Sfx.play("pedra" if hard and tool.nivel == 1 else Game.tool, 0.22 if tool.has("continua") else 0.5, 1.0 + warm * 0.18)
	if RING.has(stuff):   # cada material responde do seu jeito
		Sfx.play(RING[stuff], 0.12 if tool.has("continua") else 0.3)
	if Game.is_full():
		_say_full()
		return
	_warm_up(tool.golpe / Game.mult("ritmo"))
	var lucky: bool = randf() < Balance.RECOMPENSA.sorte * tool.golpe * Game.mult("sorte")
	var force: float = tool.forca * Game.mult("forca") * (1.0 + Balance.RECOMPENSA.bonus * warm) * (2.0 if Game.fury > 0.0 else 1.0)
	var got := terrain.dig(hit + dir * wide * 0.25, wide * (1.35 if lucky else 1.0), force * (3.0 if lucky else 1.0), Game.room(), tool.nivel)
	if terrain.blocked >= 0:
		_too_hard(Terrain.KINDS[terrain.blocked], got.is_empty())
	if got.is_empty():
		return
	Game.collect(got)
	if lucky:
		Feats.add("sorte")
		fx.confetti(hit - dir * 0.3, true)
		Sfx.play("sorte", 0.5)
		_shake = 1.0
	gained.emit(Game.value_of(got, {}), lucky)
	if Game.tool != "colher":
		Sfx.play("terra", 0.12 if tool.has("continua") else 0.3)
	ladder.follow(hit)
	if Game.is_full():
		_say_full()


## O que aconteceria se você batesse aqui: a mira e o anel no chão mostram antes.
func _aim_at(from: Vector3, dir: Vector3, hit: Vector3, tool: Dictionary) -> String:
	if hit != Vector3.INF:
		if terrain.is_guarded(hit) or terrain.is_guarded(hit + dir * 0.3):
			return "ocupado"
		return "cava" if Balance.MATERIAIS[Terrain.KINDS[terrain.kind_at(hit)]].nivel <= tool.nivel else "duro"
	if dir.y < -0.01 and from.y > 0.0:
		var p := from - dir * from.y / dir.y
		if p.distance_to(from) < tool.alcance and maxf(absf(p.x), absf(p.z)) > 8.0:
			return "fora"
	return ""


## Acertou um amigo antes de acertar a terra? Ele desaba.
func _whack(from: Vector3, dir: Vector3, tool: Dictionary, hit: Vector3) -> bool:
	var reach: float = minf(tool.alcance, from.distance_to(hit)) if hit != Vector3.INF else tool.alcance
	for id: int in Net.avatars:
		var a: Avatar = Net.avatars[id]
		var near_points := Geometry3D.get_closest_points_between_segments(from, from + dir * reach, a.position + Vector3.UP * 0.3, a.position + Vector3.UP * 1.6)
		if a.limp <= 0.0 and near_points[0].distance_to(near_points[1]) < 0.42:
			Sfx.play("pancada", 0.6)
			_shake = maxf(_shake, 0.6)
			Net.whack.rpc_id(id, Vector3(dir.x, 0, dir.z).normalized() * 5.0 + Vector3.UP * 3.5)
			return true
	return false


## Um amigo acertou você: cai, rola e levanta sozinho.
func knock(push: Vector3) -> bool:
	if knocked > 0.0 or _spare > 0.0 or watch:
		return false
	stop_emote()
	knocked = 2.4
	_spare = 4.4
	velocity = push
	_climbing = false
	_exit = Vector3.INF
	_shake = 1.0
	Sfx.play("pancada", 0.8)
	return true


func _use_item(id: String) -> void:
	if not Game.use_item(id):
		said.emit("Sem %s. A banca vende" % (Balance.USOS[id].nome as String).to_lower(), 2.5)
		return
	match id:
		"energetico":
			Game.fury = Balance.RECOMPENSA.furia
			Sfx.play("embalo", 0.5, 1.4)
			said.emit("Fúria por %d segundos. Seu coração mandou um abraço" % Balance.RECOMPENSA.furia, 3.0)
		"rojao":
			fx.rocket(position)
		"dinamite":
			var stick := Dynamite.new()
			stick.player = self
			stick.position = camera.global_position - camera.global_basis.z * 0.5
			stick.speed = -camera.global_basis.z * 7.0 + Vector3.UP * 2.0
			get_parent().add_child(stick)


## O estouro: abre o rombo, enche a mochila com o que couber e perde o resto.
func blast(at: Vector3, radius: float = Balance.USOS.dinamite.raio) -> void:
	for t in targets:
		t.blast(at)
	var got := terrain.dig(at, radius, 50.0)
	var part := minf(Game.room() / maxf(Game.weight(got), 0.01), 1.0)
	for k: String in got:
		got[k] *= part
	fx.boom(at)
	_shake = maxf(_shake, 2.0 * (1.0 - clampf(position.distance_to(at) / 12.0, 0.0, 1.0)))
	if not got.is_empty():
		ladder.follow(at)
		Game.collect(got)
		gained.emit(Game.value_of(got, {}), false)
	if position.distance_to(at) < 3.0:
		knock((position - at).normalized() * 4.0 + Vector3.UP * 4.0)
		said.emit("Recuar faz parte do serviço", 3.0)


## Cavar sem parar dá embalo: mais força e um som que vai subindo.
func _warm_up(sec: float) -> void:
	_cool = 1.6
	warm = minf(warm + sec / Balance.RECOMPENSA.enche, 1.0)
	var stage := 3 if warm >= 1.0 else int(warm * 3.0)
	if stage > _stage:
		_stage = stage
		Sfx.play("embalo", 0.3 + stage * 0.08, 0.8 + stage * 0.2)
		warmed.emit(stage)
		if stage == 3:
			Feats.add("chamas")


func _say_full() -> void:
	said.emit("Mochila cheia. Chegue perto do elevador e aperte E, ou largue um saco com Q" if machines.lift else "Mochila cheia. Venda tudo na banca ou largue um saco com Q", 4.0)


func _look_at(at: Vector3, delta: float) -> void:
	var way := at - camera.global_position
	var k := 1.0 - exp(-4.0 * delta)
	rotation.y = lerp_angle(rotation.y, atan2(-way.x, -way.z), k)
	pitch = lerpf(pitch, atan2(way.y, Vector2(way.x, way.z).length()), k)


func _too_hard(stuff: String, nothing: bool) -> void:
	if not nothing:
		return
	Sfx.play("pedra", 0.35)
	var need := ""
	for id: String in Balance.FERRAMENTAS:
		if need == "" and Balance.FERRAMENTAS[id].nivel >= Balance.MATERIAIS[stuff].nivel:
			need = id
	var nome: String = Balance.FERRAMENTAS[need].nome
	said.emit(("Duro demais. Troque para a %s" if Game.owned.has(need) else "Duro demais. Isso pede uma %s") % nome, 2.5)


func _find_station() -> void:
	near = null
	if watch or emote != "":
		return
	var best := -INF
	for s in stations:
		if not s.in_reach(position):
			continue
		# Entre duas máquinas perto, vale a que você olha.
		var way: Vector3 = s.center(position) - camera.global_position
		var facing := way.normalized().dot(-camera.global_basis.z)
		if facing > best:
			best = facing
			near = s


func _view(delta: float) -> void:
	_shake = maxf(move_toward(_shake, 0.0, delta * 4.0), rumble)
	_dip = move_toward(_dip, 0.0, delta * 0.9)
	var moving := clampf(Vector2(velocity.x, velocity.z).length() / 4.0, 0.0, 1.5) if is_on_floor() else 0.0
	_roll = move_toward(_roll, 1.0 if knocked > 0.0 else 0.0, delta * (4.0 if knocked > 0.0 else 2.2))
	var lie := smoothstep(0.0, 1.0, _roll)
	_sway = move_toward(_sway, woozy, delta * 1.5)
	camera.position.y = lerpf(Balance.JOGADOR.olhos, 0.32, lie) - _dip * (1.0 - lie) + absf(sin(_walk * PI)) * 0.03 * moving
	camera.rotation.x = pitch * (1.0 - lie)
	camera.rotation.z = sin(Time.get_ticks_msec() * 0.006) * 0.12 * minf(stunned, 1.0) + sin(Time.get_ticks_msec() * 0.0021) * 0.14 * _sway + lie * 1.35
	hands.visible = lie < 0.3 and not gaze and emote == ""
	if emote != "":
		_orbit()
		return
	var amp := _shake * _shake * (1.0 if Game.shake else 0.0)
	camera.h_offset = randf_range(-0.03, 0.03) * amp
	camera.v_offset = randf_range(-0.03, 0.03) * amp
	hands.pose(_swing, Balance.FERRAMENTAS[Game.tool].impacto, _walk, moving, delta)
