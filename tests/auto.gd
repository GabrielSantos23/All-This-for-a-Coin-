extends Node
## Robô que joga sozinho. Rode por tests/run.sh: controles e fotos, `ritmo [lento]` ou `fps`.

const LIMIT := 1200.0
const GIVE_UP := 240.0   # sem comprar nada por este tempo, o robô empacou

var main: Node3D
var player: Player
var clock := 0.0
var last_buy := 0.0
var trips := 0
var rescues := 0
var _slow := "lento" in OS.get_cmdline_user_args()
var _playing := false
var _rng := RandomNumberGenerator.new()
var _spot := Vector3.INF
var _spot_time := 0.0
var _stuck := 0.0
var _last := Vector3.ZERO


func _ready() -> void:
	_rng.seed = 3
	Game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	player = main.player
	var args := OS.get_cmdline_user_args()
	if "ritmo" in args:
		await _pace()
	elif "fps" in args:
		await _fps()
	else:
		await _controls()
		await _photos()
	_release()
	Game.quit()


func _pace() -> void:
	Game.bought.connect(func(id: String) -> void:
		print("%4d s  +%3d s  %s (%d viagens, %.1f m)" % [clock, clock - last_buy, id, trips, main.terrain.deepest])
		last_buy = clock)
	Game.sold.connect(func(_v: float, _k: float) -> void:
		trips += 1
		if trips == 1:
			print("%4d s  primeira venda" % clock))
	main.finds.coin_fell.connect(func(d: float) -> void: print("%4d s  moeda foi para %.1f m" % [clock, d]))
	_playing = true
	while clock < LIMIT and clock - last_buy < GIVE_UP and not (Game.next_offer().is_empty() and Game.coin_step >= 3):
		await get_tree().physics_frame
	_playing = false
	print("FIM %d s | viagens %d | resgates %d | dinheiro %.0f | fundo %.1f m | em %s" % [clock, trips, rescues, Game.money, main.terrain.deepest, player.position])


func _physics_process(delta: float) -> void:
	if not _playing:
		return
	clock += delta
	_release()
	if player.position.distance_to(_last) > 0.4 or Input.is_action_pressed("dig"):
		_last = player.position
		_stuck = 0.0
	_stuck += delta
	var under := player.position.y < -0.4
	var offer := Game.next_offer()
	if _stuck > 5.0 and under:
		Input.action_press("rescue")
		if player.rescue > 0.97:
			rescues += 1
			print("%4d s  resgate em %s, escada até %.1f, cheio %s, golpe %s, alvo %s" % [clock, player.position, main.ladder.bottom, Game.is_full(), player._climbing, _spot])
			_stuck = 0.0
	elif Game.is_full():
		if under:
			_climb()
		else:
			_visit(Vector3(-2.6, 0, -8.9))
	elif not under and not offer.is_empty() and Game.money >= offer.custo:
		_visit(Vector3(2.6, 0, -8.9))
	else:
		_dig(delta)


func _release() -> void:
	for a: String in ["forward", "jump", "dig", "rescue", "run", "back"]:
		Input.action_release(a)


func _walk(to: Vector3) -> float:
	var way := Vector2(to.x - player.position.x, to.z - player.position.z)
	if way.length() > 0.25:
		player.rotation.y = atan2(-way.x, -way.y)
		Input.action_press("forward")
		if way.length() > 2.0:
			Input.action_press("run")
	return way.length()


func _climb() -> void:
	if player.ladder.touches(player.position):
		Input.action_press("jump")
	else:
		_walk(Ladder.AT)
		if _stuck > 0.7:
			Input.action_press("jump")


func _visit(at: Vector3) -> void:
	if _walk(at) < 1.0 and player.near:
		player.near.use()
	elif _stuck > 0.7:
		Input.action_press("jump")


func _dig(delta: float) -> void:
	_spot_time -= delta
	if _spot == Vector3.INF or _spot_time <= 0.0:
		# O ponto mais alto entre alguns sorteados: o fundo desce por igual.
		var best := -INF
		for i in 6:
			var p := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf() * 1.7
			var y: float = main.terrain.floor_below(p.x, p.y + 0.4)
			if y > best:
				best = y
				_spot = Vector3(p.x, y, p.y + 0.4)
		_spot_time = 1.6
	var eye := player.camera.global_position
	var way := _spot - eye
	if Vector2(way.x, way.z).length() > 1.5 or way.length() > 2.4:
		_walk(_spot)
		if _stuck > 0.7:
			Input.action_press("jump")
	player.rotation.y = atan2(-way.x, -way.z)
	player.pitch = clampf(atan2(way.y, Vector2(way.x, way.z).length()), -1.5, 1.5)
	if not _slow or fmod(clock, 4.0) < 2.0:
		Input.action_press("dig")


func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)


func _click(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	Input.parse_input_event(e)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _check(ok: bool, what: String) -> void:
	print(("OK    " if ok else "FALHOU ") + what)


func _controls() -> void:
	await _wait(0.4)
	_click(true)
	await _wait(0.6)
	_click(false)
	_check(Game.load_kg() > 0.0, "o primeiro clique cava: %.0f kg" % Game.load_kg())
	var at := player.position
	_key(KEY_S, true)
	await _wait(0.5)
	_key(KEY_S, false)
	_check(player.position.z > at.z + 0.8, "S anda para trás")
	_key(KEY_SPACE, true)
	await _wait(0.15)
	_check(player.position.y > 0.3, "Espaço pula")
	_key(KEY_SPACE, false)
	var yaw := player.rotation.y
	var m := InputEventMouseMotion.new()
	m.screen_relative = Vector2(100, 0)
	Input.parse_input_event(m)
	await _wait(0.1)
	_check(player.rotation.y < yaw, "o mouse vira a câmera")
	# Venda e compra pela tecla E.
	Game.collect({"terra": 800.0})
	player.position = Vector3(-2.6, 0.1, -8.9)
	await _wait(0.3)
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(0.1)
	_check(Game.money > 80.0 and Game.load_kg() == 0.0, "E vende: %s" % Game.reais(Game.money))
	player.position = Vector3(2.6, 0.1, -8.9)
	await _wait(0.3)
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(0.1)
	_check(Game.tool == "pa", "E compra a pá")
	_key(KEY_1, true)
	_key(KEY_1, false)
	await _wait(0.1)
	_check(Game.tool == "colher", "1 volta para a colher")
	_key(KEY_2, true)
	_key(KEY_2, false)
	# Poço de 8 m: a escada acompanha, R resgata e a queda machuca.
	_pit(8.0)
	await _wait(1.5)
	_check(main.ladder.bottom < -7.0, "a escada desceu até %.1f m" % main.ladder.bottom)
	player.position = Vector3(0, -6.8, -0.4)
	await _wait(0.3)
	_key(KEY_SPACE, true)
	await _wait(3.5)
	_key(KEY_SPACE, false)
	_check(player.position.y > 0.0, "Espaço sobe a escada até %s" % player.position)
	Game.collect({"terra": 100.0})
	player.position = Vector3(0.5, -6.0, 1.2)
	await _wait(0.4)
	_key(KEY_R, true)
	await _wait(1.8)
	_key(KEY_R, false)
	_check(player.position.y > 0.0 and absf(Game.load_kg() - 70.0) < 1.0, "R resgata e sobram %.0f kg" % Game.load_kg())
	player.position = Vector3(0.6, 0.5, 1.5)
	player.velocity = Vector3.ZERO
	for i in 90:
		await get_tree().physics_frame
		if player.stunned > 0.0:
			break
	_check(player.stunned > 0.0 and Game.load_kg() < 70.0, "queda atordoa e sobram %.0f kg" % Game.load_kg())
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait(0.1)
	_check(get_tree().paused, "Esc pausa")
	await _shot("pausa")
	main.hud.set_paused(false)


func _pit(depth: float) -> void:
	var y := 0.0
	while y < depth:
		for a in 6:
			var p := Vector2.from_angle(a * TAU / 6.0) * 1.3
			main.terrain.dig(Vector3(p.x, -y, p.y + 0.7), 1.3, 3.0)
		y += 0.6
	main.ladder.follow(Vector3(0, -depth, 0))


func _look(at: Vector3, yaw: float, pitch: float) -> void:
	player.position = at
	player.velocity = Vector3.ZERO
	player.rotation.y = yaw
	player.pitch = pitch


func _shot(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://tests/shots")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tests/shots/%s.png" % n)


func _photos() -> void:
	_release()
	await _wait(1.0)
	_look(Vector3(0.6, -6.9, 2.0), 0.3, -0.5)
	Input.action_press("dig")
	await _wait(0.36)
	await _shot("pa_fundo")
	await _wait(0.4)
	Input.action_release("dig")
	_look(Vector3(0.3, -6.9, 1.9), 0.0, 0.9)
	await _wait(1.2)
	await _shot("olhando_cima")
	_look(Vector3(0.3, -6.9, 1.6), 0.0, 0.1)
	await _wait(0.6)
	await _shot("escada")
	_look(Vector3(-2.0, 0.1, -7.3), 0.0, -0.05)
	await _wait(1.2)
	await _shot("bancas")
	_look(Vector3(5.5, 0.1, 6.5), 0.75, -0.25)
	await _wait(0.8)
	await _shot("quintal")
	_look(Vector3(0, 0.1, -9.0), PI, -0.3)
	await _wait(0.6)
	await _shot("casa")
	# Partida nova: a primeira coisa que o jogador vê.
	main.queue_free()
	await main.tree_exited
	Game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	player = main.player
	await _wait(0.6)
	await _shot("comeco")
	_rects(main.hud._root)
	Input.action_press("dig")
	await _wait(0.2)
	await _shot("colher")


## Retângulos da HUD, para conferir margens.
func _rects(c: Control) -> void:
	if c.is_visible_in_tree() and (c is Label or c is PanelContainer or c is ProgressBar):
		print("RECT %s %s %s" % [c.get_class(), c.get_global_rect(), (c as Label).text if c is Label else ""])
	for k in c.get_children():
		if k is Control:
			_rects(k)


func _fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Game.owned = {"pa": true, "mochila": true, "mochila2": true}
	Game.tool = "pa"
	Game.changed.emit()
	main.terrain.stats = {"build_ms": [], "apply_ms": [], "wait_ms": []}
	await _wait(1.5)
	await _sample("parado no quintal", 4.0)
	_playing = true
	await _sample("robô cavando", 20.0)
	_playing = false
	for n: String in main.terrain.stats:
		var l: Array = main.terrain.stats[n]
		l.sort()
		print("%s: 1%% pior %.2f ms, máx %.2f ms (%d)" % [n, l[int(l.size() * 0.99)], l[-1], l.size()])


func _sample(what: String, sec: float) -> void:
	var times := []
	var last := Time.get_ticks_usec()
	var end := last + int(sec * 1e6)
	while last < end:
		await get_tree().process_frame
		if _playing and Game.is_full():
			Game.bag = {}   # mede cavar, não caminhar até a venda
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	times.sort()
	print("%s: %.0f FPS | 1%% pior %.1f ms | máx %.1f ms | acima de 16,7 ms: %d de %d" % [what, times.size() / sec, times[int(times.size() * 0.99)], times[-1], times.filter(func(t: float) -> bool: return t > 16.7).size(), times.size()])
