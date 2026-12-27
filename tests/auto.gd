extends Node
## Robô que joga sozinho. Rode por tests/run.sh: controles e fotos, `ritmo [lento]` ou `fps`.

const LIMIT := 10800.0
const GIVE_UP := 900.0   # sem comprar nada por este tempo, o robô empacou

var main: Node3D
var player: Player
var clock := 0.0
var last_buy := 0.0
var trips := 0
var _layer := 1
var rescues := 0
var _slow := "lento" in OS.get_cmdline_user_args()
var _playing := false
var _rng := RandomNumberGenerator.new()
var _spot := Vector3.INF
var _spot_time := 0.0
var _stuck := 0.0
var _pause := 0.0
var _rescuing := false
var _load := 0.0
var _idle := 0.0           # tempo sem encher nada
var _dull := 0.0
var _leaving := 0.0        # tempo tentando sair com a mochila cheia
var _filling := 0.0          # s cavando desde a última mochila vazia
var _reach := 1.0          # raio do poço; alarga quando o fundo é duro demais
var _last := Vector3.ZERO


func _ready() -> void:
	_rng.seed = 3
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():   # outro sorteio do robô
			_rng.seed = int(a)
	# Nunca toca no jogo salvo de verdade.
	Game.save_path = "user://teste_%d.save" % OS.get_process_id()
	Game.erase_save()
	Game.config_path = "user://teste_%d.cfg" % OS.get_process_id()
	Game.load_config()   # começa nos padrões
	Feats.path = "user://teste_%d_feitos.cfg" % OS.get_process_id()
	Sfx.folder = "user://teste_%d_musicas" % OS.get_process_id()
	if not ("esconderijos" in OS.get_cmdline_user_args() or "fps" in OS.get_cmdline_user_args() or "radinho" in OS.get_cmdline_user_args()):
		Sfx.media = "user://nada"   # como em um computador sem os arquivos de terceiros
	Sfx.scan()
	Feats.load_file()
	Net.reload = _reopen
	var args := OS.get_cmdline_user_args()
	if "atualiza" not in args:
		Updater.api = ""   # só esse fala com o GitHub
	Game.title = "inicio" in args
	_open()
	if "inicio" in args:
		await _title()
		await _update()
	elif "atualiza" in args:
		await _real_update()
		return
	elif "dono" in args:
		await _coop_host()
	elif "visita" in args:
		await _coop_guest()
	elif "cheia_dono" in args:
		await _full_host()
	elif "cheia_visita" in args:
		await _full_guest()
	elif "cheia_sexta" in args:
		await _sixth()
	elif "bonecos" in args:
		await _dolls()
	elif "gestos" in args:
		await _gesture_photos()
	elif "novo" in args:
		await _news()
	elif "ritmo" in args:
		await _pace()
	elif "eventos" in args:
		await _events()
	elif "turma" in args:
		await _crew_and_board()
	elif "casa" in args:
		await _house()
	elif "turma_dono" in args:
		await _duo_host()
	elif "turma_visita" in args:
		await _duo_guest()
	elif "custo" in args:
		await _cost()
	elif "fps" in args:
		await _fps()
	elif "quintal" in args:
		await _yard()
	elif "final" in args:
		await _finale()
	elif "maos" in args:
		await _hands_photos()
	elif "segredo" in args:
		await _secret()
	elif "esconderijos" in args:
		await _dens()
	elif "radinho" in args:
		await _radio()
	elif "rua" in args:
		await _town_photos()
	elif "fotos" in args:
		await _photos()
	else:
		await _controls()
		await _sacks()
		await _machines()
		await _saving()
	_release()
	Game.world = Callable()
	Game.erase_save()
	Game.quit()


func _exit_tree() -> void:
	DirAccess.remove_absolute(Game.config_path)
	DirAccess.remove_absolute(Feats.path)


func _open() -> void:
	var t := Time.get_ticks_msec()
	main = load("res://scenes/main.tscn").instantiate()
	var made := Time.get_ticks_msec()
	add_child(main)
	print("abrir: terreno e peças %d ms, cena %d ms" % [made - t, Time.get_ticks_msec() - made])
	player = main.player
	main.events.on = false   # sorteio no meio de outro teste atrapalharia; quem quer um evento chama begin()


## Tela inicial: jogo novo, páginas de dentro, começar, voltar, continuar e recomeçar.
func _title() -> void:
	var menu: Menu = main.hud.menu
	await _wait(2.5)
	_check(menu._page == "inicio" and get_tree().paused and not main.hud._root.visible, "o jogo abre na tela inicial, parado")
	_check(menu._start.has_focus() and menu._start.text == "Começar a cavar" and not menu._wipe.visible and not menu._progress.visible, "sem jogo salvo, só dá para começar")
	var cars: float = main.find_children("*", "Street", false, false)[0]._cars[0].node.position.x
	await _shot_if("inicio_novo")
	_check(cars != main.find_children("*", "Street", false, false)[0]._cars[0].node.position.x, "a rua anda atrás do menu")
	await _tap(KEY_ESCAPE)
	_check(menu._page == "inicio", "Esc não sai da tela inicial")
	for page: String in ["ajustes", "conquistas", "amigos"]:
		menu.open(page)
		await _wait(0.1)
		await _tap(KEY_ESCAPE)
		_check(menu._page == "inicio" and menu._start.has_focus(), "Esc em %s volta para a tela inicial" % page)
	_check(not FileAccess.file_exists(Game.save_path), "olhar o menu não cria jogo salvo")
	await _tap(KEY_ENTER)
	await _wait(0.6)
	_check(not get_tree().paused and player.camera.current and player.hands.visible and main.hud._root.visible and not Game.busy, "Enter começa o jogo")
	Game.money = 1520.0
	Game.played = 300.0
	_pit(9.0)
	player.position = Vector3(0, 0.1, 1.8)
	Game.refresh()
	await _wait(1.0)
	await _tap(KEY_ESCAPE)
	await _shot_if("pausa")
	main.hud.menu._leave.pressed.emit()
	await _wait(2.5)
	menu = main.hud.menu
	_check(menu._page == "inicio" and menu._start.text == "Continuar cavando" and menu._wipe.visible and menu._progress.text.ends_with("R$ 1.520"), "voltar ao início salva: %s" % menu._progress.text)
	await _shot_if("inicio")
	_rects(menu)
	var frames := Engine.get_frames_drawn()
	await _wait(3.0)
	print("tela inicial: %.0f FPS" % ((Engine.get_frames_drawn() - frames) / 3.0))
	var before := Game.record
	Net.host(false)
	await _wait(1.0)
	_check(Net.on and menu._page == "inicio" and not player.camera.current and Game.busy and not menu._wipe.visible, "abrir a sala pela tela inicial não sai dela")
	Net.leave()
	await _wait(0.5)
	# Com a sala aberta o jogo anda: caído no poço, o jogador bate o recorde de 10 m.
	var cash := 1520.0 + (Balance.record_value(Game.record) if Game.record > before else 0.0)
	_check(get_tree().paused and menu._page == "inicio", "fechar a sala volta a parar o jogo")
	menu._start.pressed.emit()
	await _wait(0.5)
	_check(is_equal_approx(Game.money, cash) and player.camera.current and not get_tree().paused, "continuar abre o buraco salvo")
	menu.open()
	menu._leave.pressed.emit()
	await _wait(1.5)
	menu = main.hud.menu
	menu._wipe.pressed.emit()
	_check(is_equal_approx(Game.money, cash) and menu._wipe_sure, "recomeçar pede um segundo clique")
	await _shot_if("inicio_apagar")
	menu._wipe.pressed.emit()
	await _wait(1.0)
	_check(Game.money == 0.0 and not get_tree().paused and main.hud.menu._page == "", "recomeçar vai direto para um buraco novo")


## Atualizador inteiro, com um .exe de mentira e um GitHub de mentira.
func _update() -> void:
	_check(Updater.newer("v1.0.1", "1.0.0") and Updater.newer("1.10.0", "1.9.9") and not Updater.newer("1.0.0", "1.0.0") and not Updater.newer("0.9.9", "1.0.0"), "compara versões")
	Game.title = true
	await _reopen()
	await _wait(1.0)
	var web: Node = load("res://tests/servidor.gd").new()
	add_child(web)
	var base := "http://127.0.0.1:%d/" % web.start()
	var fresh := "jogo novo".to_utf8_buffer()
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(fresh)
	var sum := ctx.finish().hex_encode()
	Updater.exe = ProjectSettings.globalize_path("user://teste_%d.exe" % OS.get_process_id())
	FileAccess.open(Updater.exe, FileAccess.WRITE).store_string("jogo velho")
	FileAccess.open(Updater.exe + ".antigo", FileAccess.WRITE).store_string("sobra")
	Updater.api = base + "latest"
	Updater.origin = base + "files/"
	var menu: Menu = main.hud.menu
	var news := func(tag: String, digest: String, url: String) -> void:
		web.files["/latest"] = JSON.stringify({"tag_name": tag, "assets": [{"name": Updater.FILE, "size": 9, "digest": digest, "browser_download_url": url}]}).to_utf8_buffer()
		Updater._asked = false
		await Updater.check()
	await news.call("v" + Updater.current(), "sha256:" + sum, base + "files/x")
	_check(Updater.state == "" and not menu._update.visible and not FileAccess.file_exists(Updater.exe + ".antigo"), "na versão atual não oferece nada, e limpa a sobra")
	await news.call("v9.0.0", "sha256:" + sum, "http://outro.lugar/x")
	_check(Updater.state == "", "só aceita arquivo do próprio repositório")
	web.files["/files/x"] = "arquivo ruim".to_utf8_buffer()
	await news.call("v9.0.0", "sha256:" + sum, base + "files/x")
	_check(Updater.state == "nova" and menu._update.is_visible_in_tree(), "oferece a versão nova: %s" % menu._update.text)
	_rects(menu)
	await _shot_if("inicio_atualiza")
	await Updater.download()
	_check(Updater.state == "erro" and not Updater.swap() and FileAccess.get_file_as_string(Updater.exe) == "jogo velho" and not FileAccess.file_exists(Updater.exe + ".novo"), "arquivo com defeito não entra: %s" % Updater.problem)
	await _shot_if("inicio_erro")
	web.files["/files/x"] = ""
	Updater.patience = 1.0
	await Updater.download()
	_check(Updater.state == "erro", "servidor mudo não prende o jogo")
	web.files["/files/x"] = fresh
	await Updater.download()
	_check(Updater.state == "pronta" and menu._update.text == "Reiniciar para atualizar" and FileAccess.get_file_as_string(Updater.exe) == "jogo velho", "baixa e espera o jogo fechar para trocar")
	_check(Updater.swap() and FileAccess.get_file_as_string(Updater.exe) == "jogo novo", "troca o jogo ao fechar")
	for rest: String in ["", ".antigo", ".novo"]:
		if FileAccess.file_exists(Updater.exe + rest):
			DirAccess.remove_absolute(Updater.exe + rest)
	web.queue_free()


## Só no .exe de teste, exportado com uma versão menor que a publicada: baixa a de verdade e reinicia nela.
func _real_update() -> void:
	await Updater.check()
	_check(Updater.state == "nova", "o GitHub tem versão nova: %s, %d MB" % [Updater.version, Updater.megabytes])
	var start := Time.get_ticks_msec()
	await Updater.download()
	_check(Updater.state == "pronta", "baixou e conferiu em %.0f s %s" % [(Time.get_ticks_msec() - start) / 1000.0, Updater.problem])
	Updater.restart()


func _reopen() -> void:
	var old := main
	old.queue_free()
	await old.tree_exited
	_open()


func _pace() -> void:
	if "heranca" in OS.get_cmdline_user_args():   # o segundo buraco, com um bônus
		Game.refill("preco")
		await _reopen()
	main.events.on = "eventos" in OS.get_cmdline_user_args()
	Game.bought.connect(func(id: String) -> void:
		print("%4d s  +%3d s  %-10s viagem %d, %.0f m" % [clock, clock - last_buy, id, trips, main.terrain.deepest])
		last_buy = clock)
	Game.sold.connect(func(_v: float, _k: float) -> void:
		trips += 1
		if trips == 1:
			print("%4d s  primeira venda" % clock))
	main.finds.coin_fell.connect(func(d: float) -> void: print("%4d s  moeda %.0f m" % [clock, d]))
	_playing = true
	while clock < LIMIT and (clock - last_buy < GIVE_UP or Game.next_offer() == "") and not main.finds.done:
		await get_tree().physics_frame
	_playing = false
	print("FIM %d s | viagens %d | resgates %d | dinheiro %.0f | fundo %.1f m | em %s" % [clock, trips, rescues, Game.money, main.terrain.deepest, player.position])


func _physics_process(delta: float) -> void:
	if not _playing:
		return
	clock += delta
	if _layer < Balance.CAMADAS.size() and main.terrain.deepest >= Balance.CAMADAS[_layer].de:
		print("%4d s  camada %d" % [clock, Balance.CAMADAS[_layer].de])
		_layer += 1
	if player.position.distance_to(_last) > 0.4 or Input.is_action_pressed("dig"):
		_last = player.position
		_stuck = 0.0
	_release()
	_stuck += delta
	var under := player.position.y < -0.25
	if Game.is_full() and _filling > 0.0:
		if _filling > 1.0:   # a esmola que coube depois de uma queda não conta
			print("%4d s    encheu em %d s: %s, %d kg" % [clock, _filling, Game.tool, Game.capacity()])
		_filling = 0.0
	elif Input.is_action_pressed("dig") or player.is_digging():
		_filling += delta
	# Cheio, ou quando a carga já paga a próxima compra: com elevador, a partir de 30% da mochila; sem ele, só se parou no que não quebra.
	var offer := Game.next_offer()
	var full: bool = Game.is_full() or (Game.load_kg() > Game.capacity() * 0.3 if main.machines.lift else main.terrain.blocked >= 0 and Game.load_kg() > 0.0) and offer != "" and Game.money + Game.load_value() >= Game.price(offer)
	_leaving = _leaving + delta if full else 0.0
	_pause -= delta
	var drill: Drill = main.machines.drill
	if drill and drill.fuel < drill.tank() * 0.2 and Game.money > 3000.0:   # uma pessoa abastece quando passa por ela
		drill.refuel()
	if _pause > 0.0:   # escolhendo na árvore
		_stuck = 0.0
		_idle = 0.0
		return
	_dull = 0.0 if Game.load_kg() != _load else _dull + delta
	if _dull > 60.0:   # uma pessoa já teria saído andando
		rescues += 1
		print("%4d s    resgate parado em %s" % [clock, player.position])
		player.to_surface()
		_spot = Vector3.INF
		_dull = 0.0
	if Game.load_kg() != _load or not under or full:
		_load = Game.load_kg()
		_idle = 0.0
	_idle += delta
	var lost: bool = _stuck > 5.0 or _leaving > 18.0 + main.terrain.deepest * 0.4 or not full and _idle > 9.0 + main.terrain.deepest * 0.15
	if under and (lost or _rescuing):
		if not _rescuing:
			rescues += 1
			print("%4d s    resgate em %s, escada até %.1f, cheio %s" % [clock, player.position, main.ladder.bottom, full])
		_rescuing = true   # segura R até chegar lá em cima
		Input.action_press("rescue")
	elif _rescuing:
		_rescuing = false
		_stuck = 0.0
		_leaving = 0.0
		_idle = 0.0
	elif full and main.machines.lift:
		_use_lift(under)
	elif full:
		if under:
			_climb()
		else:
			# Pela ponte: na diagonal cairia no buraco já alargado.
			_visit(Vector3(-2.6, 0, -8.9) if player.position.z < -8.2 else Vector3(0, 0, -8.7))
	elif main.machines.unbuilt() != "":   # monta antes de comprar outra coisa
		var plan: String = main.machines.unbuilt()
		var deep := minf(-main.terrain.deepest + 0.8, -2.0)
		if main.machines.pay_and_place(plan, Vector3(2.4, deep, 1.2) if plan == "elevador" else Vector3(-2.4, deep, 1.6)):
			print("%4d s    montou %s" % [clock, plan])
			_pause = 1.0
		else:
			_dig(delta)
	elif (not under or main.machines.lift) and Game.next_offer() != "" and Game.buy(Game.next_offer()):
		_pause = 5.0 if _slow else 2.0
	else:
		_dig(delta)


func _release() -> void:
	for a: String in ["forward", "jump", "dig", "rescue", "run", "back"]:
		Input.action_release(a)


func _use_lift(under: bool) -> void:
	var lift: Lift = main.machines.lift
	if not under:
		_dig(get_physics_process_delta_time())
	elif lift.in_reach(player.position):
		lift.use()   # com a cabine fora, não faz nada: espera ela voltar
		_stuck = 0.0
	elif _walk(Vector3(lift.column.x - 1.0, 0, lift.column.y)) > 0.0 and _stuck > 0.7:
		Input.action_press("jump")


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
		_reach = 1.0 if main.terrain.blocked < 0 else minf(_reach + 0.25, 6.5)
		var best := -INF
		for i in 6:
			var p := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf() * _reach
			var y: float = main.terrain.floor_below(p.x, p.y + 0.4, player.position.y + 1.0)
			if y > best:
				best = y
				_spot = Vector3(p.x, y, p.y + 0.4)
		if _idle > 4.0:   # nada ao alcance: cava onde está
			_spot = player.position + Vector3(0.2, -0.3, 0.3)
		_spot_time = 1.6
	if player.position.y < -192.0:   # perto da porta, vai atrás da moeda em vez de cavar por baixo dela
		_spot = main.finds._coin.position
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
	Game.collect({"terra": 1200.0})
	_key(KEY_F, true)
	_key(KEY_F, false)
	player.position = Vector3(-2.6, 0.1, -8.9)
	await _wait(0.3)
	_key(KEY_E, true)
	_key(KEY_E, false)
	await _wait(0.1)
	_check(Game.money > 80.0 and Game.load_kg() == 0.0, "E vende: %s" % Game.reais(Game.money))
	player.position = Vector3(2.6, 0.1, -8.9)
	await _wait(0.3)
	await _tap(KEY_E)
	_check(main.hud.shop.visible and get_tree().paused, "E abre as melhorias na bancada")
	await _tap(KEY_ENTER)
	_check(Game.tool == "pa", "Enter compra a pá, já em foco")
	await _tap(KEY_TAB)
	_check(not main.hud.shop.visible and not get_tree().paused, "Tab fecha")
	await _tap(KEY_1)
	_check(Game.tool == "colher", "1 volta para a colher")
	_key(KEY_2, true)
	_key(KEY_2, false)
	# Poço de 8 m: a escada acompanha, R resgata e a queda machuca.
	_pit(8.0)
	await _wait(1.5)
	_check(main.ladder.bottom < -7.0 and main.ladder.bottom > -9.0, "a escada desceu até %.1f m" % main.ladder.bottom)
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
	_rects(main.hud.menu)
	main.hud.menu.open("ajustes")
	await _shot("ajustes")
	_rects(main.hud.menu)
	var rows: Array = main.hud.menu._pages.ajustes.find_children("*", "CheckButton", true, false)
	var spot: Vector2 = (rows[1] as Control).get_global_rect().get_center()
	Input.warp_mouse(spot)
	var hover := InputEventMouseMotion.new()
	hover.position = spot
	hover.global_position = spot
	Input.parse_input_event(hover)
	await _wait(0.15)
	_check((rows[1] as Control).has_focus() and rows[1].get_theme_color("font_color") == Ui.PAPER, "o mouse destaca o item embaixo dele")
	await _shot("ajustes_mouse")
	main.hud.menu._first.ajustes.grab_focus()
	# Ajustes pelo teclado: valem na hora, ficam no arquivo e sobrevivem a uma partida nova.
	await _tap(KEY_RIGHT)
	await _tap(KEY_DOWN)
	_check(Sfx._music.playing and Sfx.song != "", "a música de fundo toca: %s" % Sfx.song.get_file())
	await _tap(KEY_ENTER)
	await _wait(0.1)
	_check(not Game.tune_on and Sfx._music.stream_paused, "Enter desliga a música de fundo")
	await _tap(KEY_DOWN)
	await _tap(KEY_RIGHT)
	await _tap(KEY_DOWN)   # Escolher as músicas
	await _tap(KEY_DOWN)
	for i in 3:
		await _tap(KEY_RIGHT)
		await _tap(KEY_DOWN)
	_check(is_equal_approx(Game.tune, 0.55), "seta muda o volume da música")
	_check(is_equal_approx(Game.volume, 0.85) and is_equal_approx(AudioServer.get_bus_volume_linear(0), 0.85), "seta muda o volume")
	_check(is_equal_approx(Game.music, 0.55) and is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Musica")), 0.55), "seta muda o radinho")
	_check(is_equal_approx(Game.mouse, 1.1) and player.camera.fov == 81.0, "seta muda o mouse e o campo de visão")
	await _tap(KEY_ENTER)
	_check(not Game.shake, "Enter desliga o tremor")
	await _tap(KEY_ESCAPE)
	_check(main.hud.menu._page == "pausa" and get_tree().paused, "Esc volta dos ajustes para a pausa")
	await _tap(KEY_ESCAPE)
	_check(not get_tree().paused, "Esc de novo volta ao jogo")
	Game.volume = 0.0
	Game.fov = 80.0
	Game.reset()
	Game.load_config()
	_check(is_equal_approx(Game.volume, 0.85) and Game.fov == 81.0 and not Game.shake and not Game.tune_on and is_equal_approx(Game.tune, 0.55), "os ajustes voltam do arquivo")
	var f := FileAccess.open(Game.config_path, FileAccess.WRITE)
	f.store_string("[ajustes]\nvolume=\"alto\"\nmouse=99\nfov=null\n")
	f.close()
	Game.load_config()
	_check(Game.volume == 0.8 and Game.mouse == 3.0 and Game.fov == 80.0 and Game.shake, "ajuste estragado volta ao padrão")
	DirAccess.remove_absolute(Game.config_path)
	Game.load_config()
	await _wait(0.1)
	_check(not Sfx._music.stream_paused, "ligar de novo continua a música")
	Game.tune_mine = false
	Sfx.reshuffle()
	await _swap()   # a que já estava aberta
	var heard: Array[String] = []
	var again := false
	for i in Sfx.SONGS.size() * 2 - Sfx._queue.size() % Sfx.SONGS.size():
		var before := Sfx.song
		await _swap()
		again = again or Sfx.song == before
		heard.append(Sfx.song)
	_check(not again and Sfx.songs().all(func(p: String) -> bool: return p in heard), "as %d músicas trocam sem repetir" % Sfx.SONGS.size())
	await _own_songs()


func _swap() -> void:
	Sfx._music.finished.emit()
	for i in 600:
		await get_tree().process_frame
		if not Sfx._change:
			return


## A pasta de quem joga: entra no sorteio, pode tocar sozinha e um arquivo ruim não cala o jogo.
func _own_songs() -> void:
	DirAccess.make_dir_recursive_absolute(Sfx.folder)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var quiet := PackedByteArray()
	quiet.resize(22050 * 2 * 30)
	wav.data = quiet
	wav.save_to_wav(Sfx.folder + "/a.wav")
	wav.save_to_wav(Sfx.folder + "/b.wav")
	FileAccess.open(Sfx.folder + "/capa.jpg", FileAccess.WRITE).store_string("x")
	main.hud.menu.open("ajustes")
	main.hud.menu.open("musicas")
	_check(Sfx.mine.size() == 2 and Sfx.songs().size() == Sfx.SONGS.size() + 2, "as músicas da pasta entram no sorteio")
	main.hud.menu._only_mine.button_pressed = true
	for i in 3:
		await _swap()
	_check(Sfx.song in Sfx.mine and Sfx._music.playing, "tocar só as suas")
	FileAccess.open(Sfx.folder + "/c.wav", FileAccess.WRITE).store_string("isto não é música")
	Sfx.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	for i in 4:
		await _swap()
	_check(Sfx.broken == [Sfx.folder + "/c.wav"] and Sfx.song in Sfx.mine, "arquivo que não abre é pulado")
	await _shot("musicas")
	_rects(main.hud.menu)
	await _tap(KEY_ESCAPE)
	_check(main.hud.menu._page == "ajustes", "Esc volta das músicas para os ajustes")
	Game.save_config()
	Game.tune_mine = false
	Game.load_config()
	_check(Game.tune_mine, "a escolha fica no arquivo")
	_drop_songs()
	Sfx.scan()
	await _swap()
	_check(Sfx.song.begins_with("res://") and Sfx._music.playing, "com a pasta vazia voltam as do jogo")
	main.hud.menu.open("musicas")
	await _shot("musicas_vazia")
	main.hud.menu.close()
	DirAccess.remove_absolute(Game.config_path)
	Game.load_config()


func _drop_songs() -> void:
	for f in DirAccess.get_files_at(Sfx.folder) if DirAccess.dir_exists_absolute(Sfx.folder) else PackedStringArray():
		DirAccess.remove_absolute(Sfx.folder.path_join(f))
	DirAccess.remove_absolute(Sfx.folder)


## Constrói as três com B e clique, anda, despacha e confere o apoio.
func _machines() -> void:
	var m: Machines = main.machines
	Game.bag = {}
	Game.trinkets = {}
	Game.owned.merge({"elevador": true, "esteira": true, "broca": true, "mochila3": true})
	Game.refresh()
	_look(Vector3(0.0, -7.0, 1.0), -PI / 2.0, -0.5)
	await _wait(1.2)
	Game.money = 400.0
	await _tap(KEY_B)
	await _click_once()
	_check(m.lift == null and m.hint.begins_with("Montar custa"), "sem dinheiro não monta: %s" % m.hint)
	Game.money = 20000.0
	await _wait(0.1)
	_check(m.building == "elevador" and m.hint == "", "B mostra o elevador (%s)" % m.hint)
	await _shot("construir")
	await _click_once()
	_check(m.lift != null and Game.money == 20000.0 - Balance.OBRA.elevador, "clique monta o elevador e cobra a obra")
	await _wait(2.0)
	_check(m.lift.bottom < -7.0, "o elevador abriu o poço até %.1f m" % m.lift.bottom)
	_check(m.lift.at_bottom(), "a cabine desce junto com o poço")
	Game.collect({"terra": 1000.0})
	_look(Vector3(m.lift.column.x - 4.0, -7.0, m.lift.column.y), -PI / 2.0, -0.2)
	await _wait(0.6)
	_check(not m.lift.in_reach(player.position), "a 4 m da cabine não dá para mandar carga")
	_look(Vector3(m.lift.column.x - 1.9, m.lift.bottom + 0.4, m.lift.column.y), -PI / 2.0, -0.2)
	await _wait(0.6)
	var had := Game.money
	var worth := Game.load_value() + 60.0
	await _wait(0.1)
	await _shot("elevador_pede")
	await _tap(KEY_E)
	_check(Game.load_kg() == 0.0 and player.position.y < -6.0, "E manda a carga e você fica")
	await _shot("elevador_carga")
	Game.collect({"terra": 500.0})
	m.lift.use()
	_check(Game.load_kg() == 500.0 and not m.lift.prompt()[1], "com a cabine fora, a carga fica com você: %s" % m.lift.prompt()[0])
	await _until(func() -> bool: return m.lift.prompt()[1])
	m.lift.use()
	await _until(func() -> bool: return m.lift.loads().is_empty() and m.lift.at_bottom())
	_check(absf(Game.money - had - worth * 0.7) < 1.0, "as duas cargas viram %s, já sem o frete" % Game.reais(Game.money - had))
	Game.money = 40000.0
	_look(Vector3(0.0, -7.8, 1.2), PI / 2.0, -0.4)
	await _tap(KEY_B)
	_check(m.building == "esteira", "B passa para a esteira")
	await _click_once()
	await _tap(KEY_B)
	_check(m.building == "broca" and m.hint == "", "B passa para a escavadora (%s)" % m.hint)
	await _click_once()
	_check(m.belt != null and m.drill != null, "esteira e escavadora construídas")
	if m.drill == null:
		return
	await _wait(0.3)
	await _shot("broca")
	var under: Vector3 = m.drill.position + Vector3.DOWN * 0.7
	_check(main.terrain.dig(under, 0.8, 9.0).is_empty(), "ninguém cava sob a escavadora")
	_check(await _until(func() -> bool: return m.drill.kg() > 300.0, 12.0) and m.drill.kg() < 1500.0, "no começo ela é lenta: %.0f kg na primeira mordida" % m.drill.kg())
	await _wait(1.0)
	_check( absf(m.drill.position.y - main.terrain.floor_below(m.drill.position.x, m.drill.position.z, m.drill.position.y + 0.6)) < 0.8, "a escavadora desce junto e fica apoiada")
	var cash := Game.money
	m.drill.hopper = {}
	Game.take_load()
	Game.collect({"terra": 1000.0})
	cash = Game.money
	_look(Vector3(m.lift.column.x - 2.0, m.lift.bottom + 0.4, m.lift.column.y), -PI / 2.0, 0.0)
	await _until(func() -> bool: return m.lift.prompt()[1])   # a escavadora também usa a cabine
	await _wait(0.1)
	await _tap(KEY_E)
	_check(Game.load_kg() == 0.0 and not m.lift.loads().is_empty(), "E despacha a carga com a esteira")
	_look(Vector3(4.5, 0.1, -8.6), 0.1 - PI / 4.0, -0.2)
	await _wait(3.5)
	await _shot("esteira")
	await _wait(8.0)
	var line := Belt.bend(Belt.route(m.lift.column))
	var sharp := 0.0
	for i in range(1, line.size() - 1):
		sharp = maxf(sharp, line[i - 1].direction_to(line[i]).angle_to(line[i].direction_to(line[i + 1])))
	_check(sharp < 0.2, "a esteira faz curva: a maior quina tem %.0f graus" % rad_to_deg(sharp))
	_check(absf(Game.money - cash - 120.0) < 1.0, "a esteira vendeu por %s" % Game.reais(Game.money - cash))
	await _upgraded_machines(m)
	await _excavator(m)
	m.drill.set_physics_process(false)   # parada, para comparar o jogo salvo


## Cabine que divide a carga, braço comprido e esteira que valoriza.
func _upgraded_machines(m: Machines) -> void:
	var had: Dictionary = Game.owned.duplicate()
	m.drill.set_physics_process(false)
	Game.money = 0.0
	m.lift.take({"mochila": {"terra": 58000.0}, "tralhas": {"latinha": 2}})
	await _until(func() -> bool: return m.lift.target == 1, 3.0)
	_check(absf(Game.weight(m.lift.cargo.mochila) - Balance.CABINE) < 1.0 and absf(Game.weight(m.lift.waiting.mochila) - 18000.0) < 1.0, "a cabine sobe 40 t e o resto espera")
	Game.owned.merge({"rolete": true, "motor": true, "motor2": true})
	Game.refresh()
	await _until(func() -> bool: return Game.money >= 6969.0, 25.0)
	_check(absf(Game.money - 6970.0) < 1.0, "e em todas as viagens nada se perde: %s" % Game.reais(Game.money))
	Game.money = 0.0
	Game.owned.merge({"peneira": true, "cabine": true, "arremesso": true})
	Game.collect({"terra": 10.0})
	var far := Vector3(m.lift.column.x - 4.5, m.lift.bottom, m.lift.column.y)
	var near := m.lift.in_reach(far)
	Game.owned.erase("arremesso")
	Game.refresh()
	_check(near and not m.lift.in_reach(far), "o braço de goleiro alcança a 4,5 m")
	Game.bag = {}
	m.belt.arrived.emit({"mochila": {"terra": 1000.0}, "tralhas": {}})
	_check(absf(Game.money - 138.0) < 0.1, "com a peneira, 1 t de terra vale %s" % Game.reais(Game.money))
	m.lift.take({"mochila": {"terra": 100000.0}, "tralhas": {}})
	await _until(func() -> bool: return m.lift.target == 1, 3.0)
	_check(m.lift.waiting.is_empty(), "a cabine reforçada sobe 100 t de uma vez")
	await _until(func() -> bool: return m.lift.loads().is_empty() and m.belt.pending().is_empty(), 15.0)
	Game.owned = had
	Game.refresh()
	await _deep_lift(m)
	m.drill.set_physics_process(true)


## A cabine leva só o que aguenta, e o poço acompanha qualquer ferramenta até o chão.
func _deep_lift(m: Machines) -> void:
	var lift := m.lift
	await _until(func() -> bool: return lift.prompt()[1])
	_look(Vector3(lift.column.x - 1.9, lift.bottom + 0.4, lift.column.y), -PI / 2.0, -0.2)
	Game.money = 0.0
	Game.bag = {"terra": 45000.0, "pedra": 15000.0}
	await _wait(0.4)
	await _shot("elevador_limite")
	await _tap(KEY_E)
	_check(absf(Game.load_kg() - 20000.0) < 1.0 and absf(Game.bag.terra - 15000.0) < 1.0 and lift.waiting.is_empty(), "a cabine leva 40 t e o resto fica na mochila: %.0f kg" % Game.load_kg())
	await _until(func() -> bool: return lift.prompt()[1], 10.0)
	lift.use()
	_check(Game.load_kg() < 0.01, "na segunda viagem vai o resto")
	await _until(func() -> bool: return lift.loads().is_empty() and m.belt.pending().is_empty() and lift.at_bottom(), 15.0)
	var from := lift.bottom
	for i in 5:   # raio do laser, na sorte: passa do limite que o elevador ignorava
		main.terrain.dig(Vector3(lift.column.x, from - 0.6 - i * 1.2, lift.column.y), 1.96, 50.0)
	var ground: float = main.terrain.floor_below(lift.column.x, lift.column.y, from)
	await _wait(2.5)
	ground = main.terrain.floor_below(lift.column.x, lift.column.y, lift.bottom)
	_check(from - lift.bottom > 5.0 and lift.bottom - ground < 0.9 and lift.at_bottom(), "cavar embaixo com o laser leva o elevador de %.1f a %.1f m, com o chão em %.1f" % [from, lift.bottom, ground])
	var there := lift.bottom
	await _wait(1.5)
	_check(absf(lift.bottom - there) < 0.3, "e ele para no chão, sem continuar cavando sozinho")
	_look(Vector3(lift.column.x - 2.2, lift.bottom + 1.0, lift.column.y), -PI / 2.0, -0.4)
	await _wait(0.5)
	await _shot("elevador_chao")


## Gasolina, pedal, ponta fraca, guardar e montar em outro lugar.
func _excavator(m: Machines) -> void:
	var d := m.drill
	var pace := func(litres: float) -> float:   # kg que ela cava em 4 s, sem o arredondamento das mordidas
		d.hopper = {}
		d.fuel = litres
		d._due = -1e6
		await _wait(4.0)
		return d._due + 1e6
	var full: float = await pace.call(10.0)
	_check(d.fuel < 10.0 and d.fuel > 9.6, "trabalhar gasta pouca gasolina: %.2f L em 4 s" % (10.0 - d.fuel))
	var slow: float = await pace.call(0.0)
	_check(slow > 0.0 and absf(slow / full - Balance.BROCA.pedal) < 0.1, "sem gasolina ela segue no pedal, a %d%%" % (slow / full * 100.0))
	d.set_physics_process(false)
	_look(d.position + Vector3(1.9, 0.2, 0.4), PI / 2.0, -0.1)
	Game.money = 5000.0
	await _wait(0.4)
	_check(player.near == d, "dá para mexer nela de perto")
	await _shot("escavadora_vazia")
	await _tap(KEY_G)
	_check(is_equal_approx(d.fuel, d.tank()) and is_equal_approx(Game.money, 5000.0 - d.tank() * Balance.JATO.litro), "G enche o tanque e cobra %s" % Game.reais(5000.0 - Game.money))
	d.fuel = 0.0
	Game.money = 60.0
	await _tap(KEY_G)
	_check(absf(d.fuel - 1.0) < 0.01 and Game.money < 0.01, "com pouco dinheiro, enche o que dá")
	Game.owned["mangueira"] = true
	Game.money = 5000.0
	d.fuel = 0.0
	d.set_physics_process(true)
	await _wait(0.8)
	_check(d.fuel > d.tank() * 0.9 and Game.money < 5000.0, "a mangueira abastece sozinha")
	Game.owned.erase("mangueira")
	# Ponta fraca: avisa em vez de rodar à toa, e volta a cavar com a ponta certa.
	var at := d.position
	d.position = Vector3(at.x, -60.0, at.z)
	d._ground = -60.0
	d.lift = null   # senão ela despacha a terra antes da conferência
	var stopped: bool = await _until(func() -> bool:   # antes da rocha pode vir um veio de cobre, que ela fura
		d.hopper = {}
		d._due = 1e4
		return d.stuck, 10.0)
	Game.owned["ponta"] = true
	Game.refresh()
	d._due = 1e4
	await _wait(1.2)
	_check(stopped and not d.stuck and d.kg() > 0.0, "a ponta comum para na rocha das cavernas e a de aço fura")
	Game.owned.erase("ponta")
	Game.refresh()
	d.position = at
	d._ground = at.y
	d.lift = m.lift
	d.stuck = false
	# Guardar leva junto o que tem dentro.
	d.hopper = {"terra": 700.0}
	d.fuel = 7.0
	d.set_physics_process(false)
	_look(at + Vector3(1.9, 0.2, 0.4), PI / 2.0, -0.1)
	await _wait(0.4)
	_key(KEY_X, true)
	await _wait(0.3)
	_check(m.drill != null and player.packing > 0.0, "um toque em X não guarda por engano")
	await _wait(1.0)
	_key(KEY_X, false)
	_check(m.drill == null and m.kept.deposito.terra == 700.0 and m.kept.gasolina == 7.0, "segurar X guarda a escavadora com a terra e a gasolina")
	Game.save()
	Game.wait_save()
	m.rebuild(m.state())
	_check(m.drill == null and m.kept.gasolina == 7.0 and m.unbuilt() == "broca", "guardada, ela continua no jogo salvo")
	Game.money = 9000.0
	_look(at + Vector3(2.4, 0.2, 0.0), PI / 2.0, -0.5)
	await _tap(KEY_B)
	_check(m.building == "broca", "B oferece montar a que está guardada")
	await _wait(0.2)
	await _click_once()
	_check(m.drill != null and m.kept.is_empty() and m.drill.hopper.terra >= 700.0 and m.drill.fuel > 6.8, "e ela volta com tudo (%s)" % m.hint)


## Vizinho, estante, descobertas e o que acontece com quem perde o chão.
func _yard() -> void:
	_pit(8.0)
	_look(Vector3(-13.0, 0.1, -6.0), PI / 2.0, 0.0)
	await _wait(3.0)
	_check(Game.heard.size() > 0 and main.hud._card.visible, "o vizinho comenta sozinho: %s" % main.hud._card_text.text)
	await _wait(4.0)
	main.hud._card.hide()
	await _tap(KEY_E)
	var talk: Talk = main.hud.talk
	_check(talk.visible and Game.busy and not get_tree().paused, "E abre a conversa com o vizinho")
	await _wait(0.6)
	await _shot("conversa")
	_rects(talk)
	var npc: Npc = talk._npc
	var bill := Game.money
	for i in 4:   # cada tom dá uma cara diferente
		await _tap(KEY_1 + i as Key)
		await _wait(0.45)
		await _shot("conversa_%s" % npc.mood)
		_check(npc.mood == Texts.PAPOS[npc.topic].respostas[i][2] and talk._options.get_child_count() == 2, "resposta %d: %s" % [i + 1, npc.mood])
		if npc.mood == "joga":
			await _wait(0.4)
			_check(main.hud._stain > 0.0 and not npc._mug.visible, "o café acerta a tela")
			await _shot("conversa_cafe")
		npc.topic = -1
		if i < 3:
			await _tap(KEY_1)
	await _tap(KEY_ESCAPE)
	_check(not talk.visible and not Game.busy and Game.money == bill, "Esc encerra a conversa e nada mudou no jogo")
	var spot: Vector3 = Texts.ACHADOS[1].lugar
	main.terrain.dig(spot, 1.6, 50.0)
	_look(spot + Vector3(0.6, -0.8, 0.6), 0.0, 0.0)
	await _wait(0.4)
	_check(Game.found.has(1), "a descoberta vem para a mão")
	await _shot("descoberta")
	_look(Vector3(-6.4, 0.1, -7.6), 0.0, 0.0)
	await _wait(0.4)
	_check(player.near == main.shelf and main.shelf._shown.has(1), "a estante mostra: %s" % main.shelf.prompt()[0])
	Game.save()
	await _reopen()
	_check(Game.found.has(1) and not Game.heard.is_empty() and main.shelf._shown.has(1) and not main.finds._wonders.has(1), "descoberta e conversas voltam ao abrir")
	# Morador: ninguém cava o chão dele nem monta máquina em cima.
	var h: Vector3 = main.decor.home
	_check(main.terrain.dig(h + Vector3.DOWN * 0.6, 0.8, 9.0).is_empty(), "ninguém cava o chão do morador")
	_check(main.machines._blocked("broca", h) != "", "máquina em cima da casa: %s" % main.machines._blocked("broca", h))
	player.light.visible = false
	_look(main.decor.resident.global_position + main.decor.resident.global_basis * Vector3(0, 0.1, 2.2), main.decor.resident.rotation.y, 0.0)
	await _wait(0.5)
	await _tap(KEY_E)
	_check(player.near == main.decor.resident and main.hud._card_who.text == "Morador", "o morador responde: %s" % main.hud._card_text.text)
	var ruin: Node3D = main.decor._props[0].node
	var high := ruin.position.y
	for i in 6:
		main.terrain.dig(ruin.position + Vector3(0, -i * 0.5, 0), 1.6, 50.0)
	await _wait(2.0)
	_check(ruin.position.y < high - 1.0 and main.decor.floating() == 0, "ruína sem chão cai %.1f m e nada flutua" % (high - ruin.position.y))


## Da última moeda ao cartão final, e o que sobra depois.
func _finale() -> void:
	Game.owned = {"pa": true, "picareta": true, "britadeira": true, "lanterna": true}
	Game.tool = "britadeira"
	Game.coin_step = Balance.MOEDA.size() - 1
	Game.sold_kg = 512000.0
	Game.played = 1130.0
	Game.refresh()
	main.finds._place_coin()
	main.terrain.deepest = 196.0
	Game.record = 190.0
	player.light.show()
	var g: Gate = main.gate
	var hall := Vector3(0.6, -195.6, 1.8)
	_look(hall, 0.0, 0.1)
	await _wait(1.2)
	await _shot("final_0_porta")
	_check(g._open == 0.0 and not Game.ended, "a porta espera fechada")
	_check(main.terrain.dig(Gate.SPOT + Vector3(0, -0.6, 2.0), 1.0, 50.0).is_empty(), "ninguém cava o chão da porta")
	_check(main.machines._blocked("elevador", Vector3(2.4, -20, -5)) != "", "máquina em cima da porta: %s" % main.machines._blocked("elevador", Vector3(2.4, -20, -5)))
	player.position = Vector3(0.3, -195.6, 0.4)
	await _wait(0.2)
	_check(player.watch != null and Game.ended, "chegar perto da última moeda começa o final")
	await _tap(KEY_TAB)
	_check(not main.hud.shop.visible, "a cena não abre a loja no meio")
	for i in 34:
		if main.hud._ending.visible:
			break
		await _shot("final_%02d" % i)
		await _wait(0.55)
	await _wait(0.2)
	_check(main.hud._ending.visible and get_tree().paused and player.watch == null, "o cartão final aparece")
	await _shot("final_cartao")
	_rects(main.hud._ending)
	await _tap(KEY_ENTER)
	_check(not get_tree().paused and not main.hud._ending.visible, "Enter continua a partida")
	var before := player.position
	_look(before, 0.0, -0.45)
	await _wait(0.4)
	await _shot("final_magma")
	Input.action_press("forward")
	Input.action_press("run")
	await _wait(1.5)
	_check(player.position.y > -196.2 and player.position.z > Gate.SPOT.z + Gate.EDGE - 0.5, "ninguém cai no magma: %s" % player.position)
	Input.action_release("run")
	Input.action_release("forward")
	_look(Vector3(1.0, -195.6, -10.5), PI, 0.15)
	await _wait(0.4)
	await _shot("final_volta")
	_look(Vector3(0.3, -195.6, 0.5), 0.0, 0.05)
	await _wait(0.4)
	await _shot("final_aberta")
	Game.save()
	await _reopen()
	await _wait(0.5)
	_check(Game.ended and main.gate._open == 1.0 and not main.finds._coin.visible and player.watch == null and not main.hud._ending.visible, "reabrir mantém a porta aberta, sem repetir a cena")
	_check(player.position.distance_to(Vector3(0.3, -196.0, 0.5)) < 0.5, "e o jogador no mesmo lugar")


## Baú, jato, quique, embalo, sorte, conquistas, menus e gráficos.
func _nudge(way: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = way
	e.screen_relative = way
	Input.parse_input_event(e)


## A roda de gestos com teclas e mouse de verdade.
func _emotes() -> void:
	var wheel: Wheel = main.hud.wheel
	_look(Vector3(11, 0.1, 6), 0.4, -0.3)
	await _wait(0.4)
	_key(KEY_T, true)
	await _wait(0.2)
	_check(wheel.visible, "segurar T abre a roda")
	_nudge(Vector2(10, 0))
	await _wait(0.1)
	_check(wheel.picked < 0, "um esbarrão no mouse não escolhe nada")
	await _shot_if("roda_vazia")
	_key(KEY_T, false)
	await _wait(0.1)
	_check(not wheel.visible and player.emote == "", "soltar sem escolher só fecha")
	for i in Emote.TODOS.size():
		var id: String = Emote.TODOS.keys()[i]
		_key(KEY_T, true)
		await _wait(0.1)
		_nudge(Vector2.from_angle(i * TAU / Emote.TODOS.size() - PI / 2.0) * 60.0)
		await _wait(0.1)
		if id == "danca":
			await _shot_if("roda")
		_key(KEY_T, false)
		await _wait(0.75)
		_check(player.emote == id and player._me.emote == id and not player.hands.visible, "o mouse escolhe e soltar faz: %s" % Emote.TODOS[id].nome)
		await _shot_if("gesto_" + id)
		if id == "aceno":
			_check(player.camera.global_position.distance_to(player.position) > 1.5, "a câmera sai para mostrar você")
			await _wait(2.2)
			_check(player.emote == "" and player._me == null and player.hands.visible and absf(player.rotation.y - 0.4) < 0.01 and absf(player.pitch + 0.3) < 0.01, "acaba sozinho e o olhar volta para onde estava")
	await _wait(1.0)
	_check(player.emote == "abraco" and player._me.met < 0.0, "sem ninguém por perto, o abraço espera de braços abertos")
	player.start_emote("soneca")
	await _wait(3.5)
	_check(player.emote == "soneca", "a soneca dura até você se mexer")
	Input.action_press("forward")
	await _wait(0.3)
	Input.action_release("forward")
	_check(player.emote == "" and player.position.z < 5.95, "andar acaba com o gesto e já anda")
	_key(KEY_T, true)
	await _wait(0.1)
	await _tap(KEY_2)
	_check(player.emote == "aponta" and Game.tool == "colher" and not wheel.visible, "com a roda aberta, 2 aponta e não troca de ferramenta")
	_key(KEY_T, false)
	player.position.y = 3.0
	await _wait(0.45)
	_check(player.emote == "", "cair acaba com o gesto")
	player.start_emote("danca")
	_check(player.emote == "", "no ar não dá")
	await _wait(1.0)
	main.terrain.dig(Vector3(-5, -1.2, 5), 1.3, 50.0)   # num buraco apertado a câmera não atravessa a parede
	_look(Vector3(-5, -1.9, 5), 0.0, 0.0)
	await _wait(0.6)
	player.start_emote("danca")
	await _wait(0.2)
	var clear := true
	for i in 12:
		player.rotation.y += TAU / 12.0
		await get_tree().physics_frame
		await get_tree().physics_frame
		clear = clear and main.terrain.sample(player.camera.global_position) < 128.0
	_check(player.emote == "danca" and clear, "num buraco apertado a câmera fica fora da parede")
	player.stop_emote()


## Cada gesto em cinco momentos, a roda e as caras do vizinho: tests/run.sh gestos
func _gesture_photos() -> void:
	var moments := {"aceno": [0.1, 0.3, 0.6, 0.75, 1.0], "aponta": [0.15, 0.3, 0.45, 0.9, 1.8], "palmas": [0.35, 0.68, 0.76, 0.85, 1.02], "viva": [0.09, 0.8, 0.95, 1.12, 1.4],
		"danca": [0.1, 0.69, 1.15, 2.1, 3.4], "sei_la": [0.1, 0.3, 0.8, 1.2, 2.4], "choro": [0.4, 0.9, 1.35, 2.0, 2.6], "soneca": [0.5, 1.2, 1.45, 3.0, 4.6]}
	main.hud._root.hide()
	_look(Vector3(11, 0.1, 6), 0.4, 0.0)
	await _wait(0.5)
	for id: String in moments:
		player.start_emote(id)
		player.hands.hide()
		await _wait(0.15)
		player._me.set_process(false)
		player.set_physics_process(false)
		for i in 5:
			player._me._emote_t = moments[id][i]
			player._me._perform(0.0)
			await _wait(0.12)
			await _shot("passo_%s_%d" % [id, i])
		player.set_physics_process(true)
		player.stop_emote()
	for i in 4:   # desabando, um de cada chapéu
		var a := Avatar.new()
		a.look = {"nome": "", "cor": i + 1, "chapeu": i}
		a.position = player.position + player.global_basis * Vector3(-1.8 + i * 1.2, 0, -3.2)
		a.goal = a.position
		a.yaw = 0.4 + PI
		main.add_child(a)
		await _wait(0.05)
		a.flop(Vector3(1.5 * (i % 2 * 2 - 1), 2.0, 1.0))
	for i in 3:
		await _wait(0.35)
		await _shot("tombo_%d" % i)
	main.hud._root.show()
	for i: int in [4, 7]:
		var t := Time.get_ticks_usec()
		main.hud.wheel.open()
		print("abrir a roda: %.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
		main.hud.wheel.set_process(false)
		main.hud.wheel._choose(i)
		main.hud.wheel._cast[i]._perform(1.15 if i == 4 else 3.0)
		main.hud.wheel.queue_redraw()
		await _wait(0.2)
		await _shot("roda_%d" % i)
		main.hud.wheel.close()
	main.hud.wheel.set_process(true)
	main.terrain.deepest = 3.0
	_look(Vector3(-14.6, 0.1, -6.0), PI / 2.0, 0.28)
	await _wait(1.6)
	player.camera.fov = 45.0
	for npc: Npc in main.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is Npc and n.kind == "vizinho"):
		for m: String in ["", "feliz", "bravo", "susto", "vergonha"]:
			npc.mood = m
			npc._mood_left = 9.0
			npc._face_up()
			await _wait(0.6)
			await _shot("cara_" + (m if m else "normal"))


func _news() -> void:
	await _emotes()
	Game.money = 500.0
	Game.owned = {"pa": true, "picareta": true, "britadeira": true, "lanterna": true, "jato": true, "mochila4": true}
	Game.tool = "picareta"
	Game.fuel = Game.tank()
	Game.record = 200.0
	Game.layer = 5
	Game.refresh()
	player.light.show()
	await _wait(0.5)
	# Baú
	var c: Treasure = main._chests[1]
	_look(c.position + c.global_basis.z * 1.5 + Vector3.UP * 0.1, c.rotation.y, -0.35)
	await _wait(0.8)
	await _shot("novo_bau")
	_check(player.near == c, "o baú está ao alcance")
	Game._stats["premio"] = 1.0
	var cash := Game.money
	await _tap(KEY_E)
	await _wait(0.7)
	await _shot("novo_bau_aberto")
	_check(Game.money == cash + Balance.chest_value(-c.position.y) and Game.chests.has(1), "E abre o baú: +%s" % Game.reais(Game.money - cash))
	_check(Feats.done.has("bau") and main.hud._toast.visible, "a primeira conquista aparece")
	await _tap(KEY_E)
	_check(Game.money == cash + Balance.chest_value(-c.position.y), "o baú só paga uma vez")
	await _wait(1.6)
	_check(not c.visible and player.near != c and (c._solid.get_child(0) as CollisionShape3D).disabled, "o baú aberto some")
	await _day_and_town()
	await _items_and_offers()
	await _tools_and_tabs()
	var far: Dictionary = main.finds._items.filter(func(it: Dictionary) -> bool: return it.kind == "trilobita" and it.node.position.distance_to(player.position) > 8.0)[0]
	var hung: float = far.node.position.y
	for i in 3:
		main.terrain.dig(far.node.position + Vector3.DOWN * i, 1.5, 50.0)
	_check(await _until(func() -> bool: return is_instance_valid(far.node) and far.node.position.y < hung - 1.0, 2.0), "tralha longe cai quando cavam em volta")
	for i in main._chests.size():
		var at: Vector3 = main._chests[i].position
		if absf(at.x) > 8.0 or absf(at.z) > 8.0:   # no chão de uma sala secreta, não na terra
			continue
		if absf(main.terrain.floor_below(at.x, at.z, at.y + 0.5) - at.y) > 0.3 or main.terrain.sample(at + Vector3.UP * 0.9) > 100.0:
			_check(false, "baú %d mal apoiado em %s" % [i, at])
	main.terrain.dig(main._chests[0].position + Vector3.DOWN * 0.5, 1.5, 50.0)
	await _wait(1.0)
	_check(main._chests[0].position.y < -9.5, "baú sem chão cai até %.1f m" % main._chests[0].position.y)
	# Lugares novos
	var mine := Terrain.MINE.get_center()
	_look(Vector3(-4.6, Terrain.MINE.position.y + 0.1, mine.z - 0.6), -PI / 2.0, -0.05)
	await _wait(0.8)
	await _shot("novo_mina")
	_look(Terrain.ROOMS[7][0] + Vector3(-2.4, 0.1, 2.4), -PI / 4.0, 0.0)
	await _wait(0.8)
	await _shot("novo_mamute")
	await _put_away()
	# Jato
	_pit(60.0)
	_look(Vector3(0.6, -50.0, 1.6), 0.4, -0.2)
	main.finds.set_process(false)   # um galão no caminho estragaria a conta
	Game.fuel = Game.tank()
	var low := player.position.y
	_key(KEY_SPACE, true)
	await _wait(1.6)
	await _shot("novo_jato")
	_check(player.flying and player.position.y > low + 6.0, "Espaço no ar voa: subiu %.1f m" % (player.position.y - low))
	_check(Game.fuel < Game.tank() - 0.8, "e gasta gasolina: %.1f L" % Game.fuel)
	Game.fuel = 0.1
	await _wait(0.4)
	_check(not player.flying and Game.fuel == 0.0 and Feats.done.has("pane"), "sem gasolina o jato apaga")
	_key(KEY_SPACE, false)
	_look(Vector3(5.6, 0.1, -7.9), 0.0, -0.1)
	Game.money = 200.0
	await _wait(0.5)
	await _shot("novo_bomba")
	await _tap(KEY_E)
	_check(absf(Game.fuel - 200.0 / Balance.JATO.litro) < 0.05 and Game.money < 0.01, "a bomba vende o que o dinheiro dá: %.2f L" % Game.fuel)
	# Cogumelo
	var cap: Node3D = get_tree().get_nodes_in_group("trampolim")[0]
	_look(cap.global_position + Vector3(0.1, 1.3, 0.1), atan2(cap.global_position.x, cap.global_position.z), -0.3)
	player.velocity.y = -6.0
	var top := -INF
	for i in 70:
		await get_tree().physics_frame
		top = maxf(top, player.velocity.y)
	await _shot("novo_cogumelo")
	_check(top > 6.0 and Feats.counts.quique >= 1.0, "o cogumelo devolve a %.1f m/s" % top)
	# Embalo e sorte
	Game.bag = {}
	_look(Vector3(-4.5, 0.1, 4.5), 0.5, -0.9)
	player.warm = 0.97
	player._cool = 2.0
	Game._stats["sorte"] = 1000.0   # trevo de mentira
	Input.action_press("dig")
	await _wait(0.75)
	await _shot("novo_sorte")
	_check(Feats.counts.sorte >= 1.0 and player.warm > 0.9, "golpe de sorte (%d) e embalo em %d%%" % [Feats.counts.sorte, player.warm * 100.0])
	await _wait(3.0)
	_check(Feats.done.has("chamas"), "o embalo enche")
	Input.action_release("dig")
	Game.refresh()
	await _wait(5.0)
	_check(player.warm < 0.2, "e esfria sem cavar")
	# Recorde
	Game.record = 0.0
	player.position = Vector3(0.6, -34.0, 1.6)
	cash = Game.money
	await _wait(0.35)
	await _shot("novo_recorde")
	_check(Game.record == 30.0 and Game.money == cash + Balance.record_value(30.0), "recorde de 30 m paga %s" % Game.reais(Game.money - cash))
	# Conquistas ficam em arquivo próprio
	Feats.save_file()
	var had := Feats.done.keys()
	Feats.load_file()
	_check(Feats.done.keys().size() == had.size() and had.size() >= 5, "as conquistas voltam do arquivo: %d" % had.size())
	# Páginas do menu
	for page: String in ["pausa", "ajustes", "conquistas", "amigos"]:
		main.hud.menu.open(page)
		await _wait(0.2)
		await _shot("menu_" + page)
		print("PAGINA ", page)
		_rects(main.hud.menu)
	Net.join("ABCD-1234")
	await _wait(0.2)
	await _shot("menu_amigos_erro")
	main.hud.menu.close()
	_check(Graphics.clean({"sombras": 0}).efeitos == 0 and Graphics.clean({}).efeitos == 2, "ajuste salvo antes dos efeitos de luz segue as sombras")
	var env: Environment = (get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).environment
	for q: String in Graphics.QUALIDADE:
		Game.video.merge(Graphics.QUALIDADE[q], true)
		Graphics.apply(get_tree(), Game.video)
		_check(env.ssao_enabled == (q != "Baixa") and env.volumetric_fog_enabled == (q == "Alta"), "efeitos de luz em %s" % q)
		_look(Vector3(5.5, 0.1, 6.5), 0.75, -0.25)
		await _wait(0.4)
		await _shot("grafico_" + q.to_lower())
		_check(Graphics.quality(Game.video) == q and is_equal_approx(get_tree().root.scaling_3d_scale, Game.video.escala), "qualidade %s" % q)
	# Código da sala
	var code := Net.encode("187.45.3.200", "192.168.0.17", Net.PORT + 2)
	_check(Net.decode(code.to_lower().replace("-", " ")) == [["192.168.0.17", "187.45.3.200"], Net.PORT + 2], "o código vai e volta: %s" % code)
	var wrong := 0
	for i in 200:
		var bad := code
		var at := _rng.randi() % code.length()
		if bad[at] == "-":
			continue
		bad[at] = Net.LETTERS[(Net.LETTERS.find(bad[at]) + 1 + _rng.randi() % 30) % 32]
		wrong += int(not Net.decode(bad).is_empty())
	_check(wrong <= 3, "letra trocada é percebida (%d de 200 passaram)" % wrong)
	_check(Net.decode("").is_empty() and Net.decode("AAAA-0000-1111-OOOO").is_empty() and Net.decode("10.0.0.5") == [["10.0.0.5"], Net.PORT], "código vazio ou inventado é recusado e IP direto vale")


## Loja da banca, dinamite, aviso de compra, mochila cheia e onde dá para cavar.
## O relógio gira, as luzes obedecem e nenhum morro invade a rua: os carros atravessavam a pedra.
func _day_and_town() -> void:
	var before := Game.played
	var dark := 0
	for s in int(Day.DIA + Day.NOITE):
		dark += int(Day.at(s).noite > 0.5)
	_check(dark > 60 and dark < Day.DIA / 2.0, "a noite existe e dura menos que o dia (%d s de %d)" % [dark, Day.DIA + Day.NOITE])
	_check(Day.at(0.0).noite == 0.0 and Day.at(0.0)[4] > 0.9, "jogo novo começa de manhã")
	_pit(2.0)
	_look(Vector3(-3.0, 0.1, -6.0), 0.0, 0.0)
	Game.played = Day.DIA - Day.MANHA + Day.NOITE / 2.0
	await _wait(1.0)
	var lamps := get_tree().get_nodes_in_group("noite")
	_check(main._sun.light_energy < 0.5 and lamps.all(func(l: Light3D) -> bool: return l.visible) and Models._mats["janela"].emission_energy_multiplier > 1.0, "de noite a lua é fraca e postes e janelas acendem")
	_check(main._env.ambient_light_energy > 0.35, "de noite ainda dá para enxergar o quintal")
	Game.played = 100.0
	await _wait(1.0)
	_check(main._sun.light_energy > 0.9 and lamps.all(func(l: Light3D) -> bool: return not l.visible) and Models._mats["janela"].emission_energy_multiplier < 0.05, "de dia tudo se apaga")
	Game.played = before
	var hills: Hills = main.find_children("*", "Hills", false, false)[0]
	var clear := true
	for x in range(-59, 60):
		for z: float in [-42.0, -38.8, -35.5, 35.5, 38.8, 42.0]:
			clear = clear and hills.height(x, z) < Street.UP
	_check(clear, "nenhum morro invade as ruas entre os túneis")
	_check(hills.height(63.0, 38.8) > Street.UP + 8.6 and hills.height(-63.0, -38.8) > Street.UP + 8.6, "o morro passa por cima dos túneis")
	_check(main.find_children("*", "Street", false, false).size() == 2 and Street.FAR > Hills.MOUTH + 8.0, "são duas ruas, e o carro só some dentro do túnel")


func _items_and_offers() -> void:
	var before := {"dinheiro": Game.money, "tem": Game.owned.duplicate(), "saco": Game.bag.duplicate()}
	Game.money = 0.0
	Game.bag = {}
	Game.trinkets = {}
	Game.owned = {"pa": true, "jato": true}
	Game.refresh()
	main.hud._told = {"pa": true}
	_look(Vector3(-2.6, 0.1, -7.6), 0.0, -0.05)
	await _wait(0.5)
	Game.earn(3000.0)
	await _wait(0.5)
	_check(main.hud._deal.visible and "Picareta" in main.hud._deal_name.text, "avisa: %s" % main.hud._deal_name.text)
	await _shot("oferta")
	await _tap(KEY_E)
	var stall: Stall = main.hud.stall
	_check(stall.visible, "E na banca sem carga abre a loja")
	await _tap(KEY_ENTER)
	_check(Game.items.get("dinamite", 0) == 1 and Game.money == 2400.0, "Enter compra a dinamite")
	stall._press("flamingo")
	_check(Game.owned.has("flamingo") and main._bought.has("flamingo"), "o flamingo vai para o quintal")
	stall._press("rojao")
	await _wait(0.2)
	await _shot("loja")
	_rects(stall)
	await _tap(KEY_ESCAPE)
	_check(not stall.visible and not get_tree().paused, "Esc fecha a loja")
	_look(Vector3(5.5, 0.1, 4.5), 0.6, -0.75)
	await _wait(0.3)
	_check(player.aim == "cava", "a mira diz que dá para cavar")
	await _shot("mira_cava")
	await _tap(KEY_8)
	await _wait(0.4)
	await _shot("dinamite")
	await _until(func() -> bool: return Game.load_kg() > 0.0, 3.0)
	await _shot("explosao")
	_check(Game.is_full() and Game.items.dinamite == 0 and main.terrain.floor_below(4.3, 2.6) < -1.0, "a dinamite abre %.1f m e enche a mochila" % -main.terrain.floor_below(4.3, 2.6))
	_check(main.hud._was_full and main.hud._big.visible, "mochila cheia grita na tela")
	await _shot("mochila_cheia")
	await _wait(2.5)
	_look(Vector3(0.0, 0.1, 9.0), PI, -0.7)
	await _wait(0.2)
	_check(player.aim == "fora", "fora da faixa a mira vira X")
	await _shot("mira_fora")
	Game.bag = {}
	Game.tool = "colher"
	_look(Terrain.ROOMS[1][0] + Vector3(0, 0.2, 0), 0.0, -1.2)
	await _wait(0.3)
	_check(player.aim == "duro", "na pedra, a colher mostra X")
	await _shot("mira_duro")
	Game.money = before.dinheiro
	Game.owned = before.tem
	Game.bag = before.saco
	Game.tool = "picareta"
	Game.refresh()


## Cada ferramenta para onde deve, a roda troca de mão e a loja tem duas páginas.
func _tools_and_tabs() -> void:
	var had := [Game.owned.duplicate(), Game.tool, Game.money, Game.bag.duplicate()]
	Game.owned = {"pa": true, "picareta": true, "marreta": true, "britadeira": true, "macarico": true, "laser": true, "mochila5": true}
	Game.refresh()
	var order := Balance.FERRAMENTAS.keys()
	Game.tool = "colher"
	for id: String in order.slice(1) + [order[0]]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = true
		Input.parse_input_event(e)
		await _wait(0.1)
		if Game.tool != id:
			_check(false, "a roda deveria trazer %s e trouxe %s" % [id, Game.tool])
	for i in order.size():
		await _tap(KEY_1 + i as Key)
		if Game.tool != order[i]:
			_check(false, "%d deveria trazer %s e trouxe %s" % [i + 1, order[i], Game.tool])
	_check(Game.tool == "colher" or Game.tool == "laser", "a roda e as teclas 1 a 7 passam pelas sete ferramentas")
	for p: Array in [["macarico", "britadeira", -100.0], ["macarico", "britadeira", -140.0], ["laser", "macarico", -172.0]]:
		var at := Vector3(5.5, p[2], 5.5)
		while main.terrain.sample(at) < 200.0:   # numa caverna não há o que cavar
			at.x -= 0.5
		var weak: Dictionary = main.terrain.dig(at, 0.7, 50.0, INF, Balance.FERRAMENTAS[p[1]].nivel)
		var strong: Dictionary = main.terrain.dig(at, 0.7, 50.0, INF, Balance.FERRAMENTAS[p[0]].nivel)
		_check(weak.is_empty() and not strong.is_empty(), "a %d m a ferramenta %s não cava e a %s cava" % [-p[2], p[1], p[0]])
	Game.owned = {"pa": true, "picareta": true, "mochila": true, "lanterna": true, "fio": true, "luvas": true, "mochila2": true}
	Game.refresh()
	await _tap(KEY_TAB)
	var shop: Shop = main.hud.shop
	_check(shop.visible and shop._pages["Máquinas"][1].visible and not shop._pages["Você"][1].visible, "a loja abre na página da próxima compra")
	(shop._pages["Você"][0] as Button).pressed.emit()
	_check(shop._pages["Você"][1].visible and shop._cards["pa"].is_visible_in_tree() and not shop._cards["broca"].is_visible_in_tree(), "o botão troca de página")
	Game.pick_tool("picareta")
	(shop._cards["pa"] as Button).pressed.emit()
	_check(Game.tool == "pa" and Game.money == had[2] and shop.visible, "clicar na pá já comprada põe a pá na mão, sem cobrar")
	(shop._cards["pa"] as Button).grab_focus()
	await _wait(0.2)
	await _shot("loja_trocar")
	(shop._cards["colher"] as Button).pressed.emit()
	_check(Game.tool == "colher", "e dá para voltar até a colher")
	(shop._cards["laser"] as Button).pressed.emit()
	_check(Game.tool == "colher" and not Game.owned.has("laser"), "ferramenta bloqueada não vai para a mão")
	await _tap(KEY_TAB)
	Game.owned = had[0]
	Game.tool = had[1]
	Game.money = had[2]
	Game.bag = had[3]
	Game.refresh()


## O que atrapalha a escavação some com E, continua sumido ao abrir o jogo de novo e não muda os outros de lugar.
func _put_away() -> void:
	var decor: Decor = main.decor
	var kinds := func(k: String) -> Array: return main.decor._props.filter(func(p: Dictionary) -> bool: return p.kind == k)
	var cart: Node3D = kinds.call("vagonete")[0].node
	var spot := cart.position
	_look(spot + Vector3(-1.7, 0, 0), -PI / 2.0, -0.6)
	await _wait(0.4)
	_check(player.near == decor and decor.prompt()[0] == "Guardar o carrinho", "perto do carrinho, E mostra: %s" % (player.near.prompt()[0] if player.near else "nada"))
	await _shot("guardar")
	await _tap(KEY_E)
	await _wait(0.6)
	_check(kinds.call("vagonete").is_empty() and not is_instance_valid(cart), "E guarda o carrinho e ele some")
	await _shot("guardado")
	_look(spot + Vector3(-1.4, 0.1, 0), -PI / 2.0, 0.0)
	Input.action_press("forward")
	await _wait(0.9)
	Input.action_release("forward")
	_check(player.position.x > spot.x + 0.5, "e o caminho fica livre")
	_look(spot + Vector3(0, 0.1, 0), -PI / 2.0, -1.2)
	await _wait(0.3)
	await _tap(KEY_E)
	await _wait(0.5)
	_check(kinds.call("trilho").is_empty() and kinds.call("escora").size() == 5, "os trilhos saem todos de uma vez, e só eles")
	for k: String in ["mamute", "idolo", "trampolim"]:
		var n: Node3D = kinds.call(k)[0].node
		var many: int = kinds.call(k).size()
		player.set_physics_process(false)
		player.position = n.position + Vector3(1.5, 0.2, 1.5)
		player.rotation.y = PI / 4.0
		player.camera.rotation.x = -0.2
		_check(decor.in_reach(player.position), "alcança: %s" % k)
		decor.use()
		player.set_physics_process(true)
		_check(kinds.call(k).size() == many - 1, "%s: %s" % [k, Texts.GUARDAR[k][1]])
	for p: Dictionary in decor._props:
		if not Texts.GUARDAR.has(p.kind):
			_check(false, "sem texto para guardar %s" % p.kind)
	main.terrain.dig(kinds.call("trampolim")[0].node.position + Vector3(2, 1, 0), 2.5, 50.0)   # abre lugar novo na selva
	var where := func() -> Array: return main.decor._props.map(func(p: Dictionary) -> Array: return [p.id, p.kind, snappedf(p.node.position.x, 0.01), snappedf(p.node.position.z, 0.01)])
	var before: Array = where.call()
	Game.save()
	await _reopen()
	_check(where.call() == before and Game.cleared.size() == 18, "ao abrir de novo, os %d guardados não voltam e os outros estão no lugar" % Game.cleared.size())
	player.light.show()


## Q larga a mochila num saco que fecha o caminho até alguém pegar.
func _sacks() -> void:
	var had := [Game.bag, Game.trinkets, Game.money, player.position]
	var all: Dictionary = main.sacks.all
	Game.bag = {}
	Game.trinkets = {}
	_look(Vector3(-11.5, 0.1, 4), 0.0, -0.3)   # longe do relógio da corrida, que também usa E
	await _wait(0.2)
	await _tap(KEY_Q)
	_check(all.is_empty(), "de mochila vazia, Q não larga nada")
	Game.pocket({"mochila": {"terra": Game.capacity() * 0.8}, "tralhas": {"latinha": 2}})
	var worth := Game.load_value()
	await _tap(KEY_Q)
	await _wait(0.6)
	_check(all.size() == 1 and Game.load_value() == 0.0, "Q larga tudo num saco e a mochila esvazia")
	var s: Sack = all.values()[0]
	_check(absf(s.position.y) < 0.15 and s.position.z < 3.2 and s.solid, "ele para no chão, à frente: %s" % s.position)
	await _shot_if("saco")
	Input.action_press("forward")
	await _wait(1.2)
	Input.action_release("forward")
	_check(player.position.z > s.position.z + s.size * 0.45, "e fecha a passagem")
	_check(player.near == s and s.prompt()[0].begins_with("Pegar o saco"), "E mostra: %s" % s.prompt()[0])
	Game.pocket({"mochila": {"terra": Game.capacity() * 0.5}, "tralhas": {}})
	await _tap(KEY_E)
	_check(Game.is_full() and all.size() == 1 and absf(Game.weight(s.cargo.mochila) - Game.capacity() * 0.3) < 1.0, "só vem o que cabe: ficam %.0f kg" % Game.weight(s.cargo.mochila))
	await _wait(0.2)
	await _tap(KEY_E)
	_check(all.size() == 1 and not s.prompt()[1], "de mochila cheia: %s" % s.prompt()[0])
	Game.take_load()
	await _tap(KEY_E)
	_check(all.is_empty() and absf(Game.load_kg() - Game.capacity() * 0.3) < 1.0, "pegar o resto some com o saco")
	Game.take_load()
	# De costas para a parede do buraco: cai nos pés e não prende.
	main.terrain.dig(Vector3(-5, -1.0, 5), 1.2, 50.0)
	await _wait(0.4)
	_look(Vector3(-5, main.terrain.floor_below(-5, 5, -0.5) + 0.2, 5), 0.0, -1.4)
	await _wait(0.5)
	Game.pocket({"mochila": {"terra": 60.0}, "tralhas": {}})
	main.sacks.add(Game.take_load(), player.position + Vector3.UP * 0.2)
	await _wait(0.6)
	s = all.values()[0]
	_check(not s.solid, "saco nos pés não prende ninguém")
	_look(Vector3(-5, 0.6, 7.0), 0.0, -1.0)
	var low := s.position.y
	player.set_physics_process(false)
	await _wait(0.2)
	_check(s.solid and main.sacks.blocks(s.position + Vector3.UP * 2, Vector3.DOWN, 3.0) and not main.sacks.blocks(s.position + Vector3(1.5, 2, 0), Vector3.DOWN, 3.0), "não se cava através dele")
	main.terrain.dig(s.position, 1.4, 50.0)
	await _wait(1.0)
	_check(s.position.y < low - 0.6 and main.terrain.sample(s.position + Vector3.DOWN * 0.3) >= 128.0, "cavaram embaixo e ele caiu de %.1f para %.1f" % [low, s.position.y])
	player.set_physics_process(true)
	main.sacks.add({"mochila": {}, "tralhas": {"minhoca": 1}}, Vector3(12, 0.5, 4))   # os dois ficam para o teste de salvar
	await _wait(0.5)
	Game.bag = had[0]
	Game.trinkets = had[1]
	Game.money = had[2]
	_look(had[3], 0.0, 0.0)
	Game.changed.emit()
	_look(main.terrain.den_frame(0) * Vector3(0, 0.1, 4.2), Terrain.DENS[0][1], 0.0)
	Game.bag = {"terra": Game.capacity()}
	Game.changed.emit()
	await _wait(0.4)
	_check(main.hud._prompt_shown.back() == ["Q", "Largar num saco"], "mochila cheia no buraco: o aviso ensina o Q")
	await _shot_if("saco_cheia")
	Game.bag = had[0]
	_look(had[3], 0.0, 0.0)
	Game.changed.emit()
	_check(worth > 0.0 and all.size() == 2, "sobram dois sacos no quintal")


## Uma sala cheia: o dono e quatro visitas. A sexta pessoa fica de fora.
func _full_host() -> void:
	Net.host(false)
	_check(await _until(func() -> bool: return Net.people.size() == 5, 40.0), "[dono] %d pessoas na sala" % Net.people.size())
	await _wait(12.0)   # a sexta tenta agora
	_check(Net.people.size() == 5 and Net.avatars.size() == 4, "[dono] ninguém passou de 5")
	_check(Game.price("laser") == Balance.MELHORIAS.laser.custo * 3.0, "[dono] com cinco pessoas, 3x o preço")
	Net.leave()


func _full_guest() -> void:
	Net.join("127.0.0.1")
	_check(await _until(func() -> bool: return Net.guest and main.is_node_ready() and Net.people.size() == 5 and Net.avatars.size() == 4, 40.0), "[visita] vê os outros 4, lugar %d" % Net.slot())
	await _until(func() -> bool: return not Net.on, 30.0)


func _sixth() -> void:
	await _wait(14.0)
	Net.join("127.0.0.1")
	_check(await _until(func() -> bool: return Net.state == "" and Net.problem != "", 25.0) and not Net.on, "[sexta] fica de fora: %s" % Net.problem)


func _until(what: Callable, sec := 8.0) -> bool:
	var end := Time.get_ticks_msec() + sec * 1000.0
	while Time.get_ticks_msec() < end:
		if what.call():
			return true
		await get_tree().process_frame
	return false


## Os dois lados de uma sala, cada um no seu processo. Combinam pelo próprio jogo.
func _coop_host() -> void:
	Game.nick = "Ana"
	Game.shirt = 1
	Game.hat = 1
	Game.money = 90000.0
	Game.owned = {"pa": true, "elevador": true, "esteira": true, "mochila4": true, "jato": true}
	Game.refresh()
	Game.record = 200.0
	_pit(8.0)
	main.machines.place("elevador", Vector3(2.4, -7.0, 1.0))
	main.sacks.add({"mochila": {"terra": 150.0}, "tralhas": {}}, Vector3(12, 0.5, 5))
	Net.host(false)
	print("CODIGO ", Net.code)
	_look(Vector3(-2.2, 0.1, 9.4), 0.3, -0.1)
	_check(await _until(func() -> bool: return Net.avatars.size() == 1, 20.0), "[dono] a visita entrou")
	for i in 12:   # cava enquanto a visita ainda carrega: não pode se perder
		main.terrain.dig(Vector3(-6, -i * 0.4, -6), 1.1, 9.0)
		await get_tree().process_frame
	var guest: Avatar = Net.avatars.values()[0]
	_check(await _until(func() -> bool: return guest.goal.distance_to(Vector3(-5.2, 0, 5.2)) < 1.5), "[dono] vê a visita andar até %s" % guest.goal)
	_check(await _until(func() -> bool: return Game.owned.has("picareta")), "[dono] a visita comprou a picareta e pagou: %s" % Game.reais(Game.money))
	_check(await _until(func() -> bool: return Game.chests.has(0)), "[dono] a visita abriu o baú")
	_check(await _until(func() -> bool: return Game.cleared.size() == 1) and main.decor._props.all(func(p: Dictionary) -> bool: return p.kind != "vagonete"), "[dono] a visita guardou o carrinho e ele sumiu aqui")
	_check(await _until(func() -> bool: return Game.sold_kg >= 500.0), "[dono] a visita vendeu %.0f kg" % Game.sold_kg)
	_check(await _until(func() -> bool: return main.sacks.all.size() == 2) and await _until(func() -> bool: return main.sacks.all.is_empty()), "[dono] a visita largou um saco e levou os dois")
	_check(await _until(func() -> bool: return guest.emote == "danca") and not guest._eyes.visible, "[dono] vê a visita dançar")
	player.start_emote("aceno")
	_check(await _until(func() -> bool: return guest.emote == "" and guest._eyes.visible), "[dono] e parar")
	_check(await _until(func() -> bool: return player.emote == "", 4.0), "[dono] o aceno acaba sozinho")
	_check(await _until(func() -> bool: return Game.sold_kg >= 800.0, 20.0), "[dono] a carga da visita subiu pelo elevador")
	_check(main.radio.clock > 0.0, "[dono] a visita ligou o radinho aqui também")
	main.machines.place("esteira", Vector3.ZERO)
	main.machines.place("broca", Vector3(-2.4, -7.0, 1.6))
	main.machines.drill.fuel = 2.0
	_check(await _until(func() -> bool: return main.machines.drill and main.machines.drill.fuel > 15.0), "[dono] a visita abasteceu a escavadora")
	_check(await _until(func() -> bool: return main.machines.drill == null and not main.machines.kept.is_empty()), "[dono] a visita guardou a escavadora")
	_check(await _until(func() -> bool: return Game.coin_step == 1, 15.0), "[dono] a moeda fugiu da visita")
	await _until(func() -> bool: return guest.goal.distance_to(Vector3(-3.4, 0, 6.6)) < 0.5)
	_look(Vector3(-3.4, 0.1, 9.0), 0.0, -0.3)
	await _wait(0.8)
	Input.action_press("dig")
	_check(await _until(func() -> bool: return guest.limp > 0.0, 4.0), "[dono] a ferramenta derruba a visita")
	Input.action_release("dig")
	if DisplayServer.get_name() != "headless":
		for i in 6:
			await _wait(0.22)
			await _shot("tombo_%d" % i)
	_check(await _until(func() -> bool: return guest.limp <= 0.0, 5.0) and guest._body.visible and guest._doll == null, "[dono] e ela levanta")
	await _shot_if("coop_dono")
	await _wait(2.0)
	Game.coin_step = Balance.MOEDA.size() - 1   # pula para a última; quem abriu a sala está no quintal
	Game.changed.emit()
	_check(await _until(func() -> bool: return Game.ended and player.position.y < -190.0, 15.0), "[dono] é levado para a cena final em %s" % player.position)
	_check(await _until(func() -> bool: return main.hud._ending.visible, 25.0) and not get_tree().paused, "[dono] vê o cartão final sem parar o jogo")
	main.hud._close_ending()
	await _wait(1.5)
	print("[dono] soma ", hash(main.terrain.density))
	_check(await _until(func() -> bool: return Net.avatars.is_empty(), 15.0), "[dono] a visita saiu e o boneco sumiu")
	_check(Game.price("pa") == Balance.MELHORIAS.pa.custo, "[dono] sozinho de novo, o preço volta ao normal")
	_check(Net.on and not get_tree().paused, "[dono] a sala continua aberta")
	Net.leave()
	_check(not Net.on, "[dono] fechou a sala")


func _coop_guest() -> void:
	Game.nick = "Beto"
	Game.shirt = 3
	Game.hat = 2
	Game.money = 77.0
	Game.refresh()
	await _wait(1.0)
	main.terrain.dig(Vector3(5, -1, 5), 1.0, 9.0)
	var mine := hash(main.terrain.density)
	Net.join("127.0.0.1")
	_check(await _until(func() -> bool: return Net.guest and main.is_node_ready() and main.machines.lift != null, 20.0), "[visita] entrou")
	await _wait(0.5)
	_check(Game.money == 90000.0 and Game.owned.has("jato") and Net.people.size() == 2, "[visita] dinheiro e melhorias são os da sala")
	_check(Net.avatars.size() == 1 and Net.avatars[1].look.nome == "Ana", "[visita] vê o boneco de quem abriu")
	Game.fuel = 3.0
	_look(Vector3(-5.2, 0.1, 5.2), 0.6, -0.9)
	Input.action_press("dig")
	await _wait(1.5)
	Input.action_release("dig")
	await _wait(0.6)
	_check(Game.load_kg() > 0.0, "[visita] cava %.0f kg" % Game.load_kg())
	_check(Game.price("picareta") == Balance.MELHORIAS.picareta.custo * 1.5 and Game.price("flamingo") == Balance.MELHORIAS.flamingo.custo, "[visita] com duas pessoas a melhoria custa 1,5x e o enfeite não muda")
	Game.buy("picareta")
	_check(await _until(func() -> bool: return Game.owned.has("picareta") and Game.tool == "picareta" and Game.money == 90000.0 - Balance.MELHORIAS.picareta.custo * 1.5), "[visita] compra pelo preço da sala e a picareta vem para a mão: sobram %s" % Game.reais(Game.money))
	main.hud.shop.open_shop()
	await _shot_if("loja_sala")
	_check(main.hud.shop._crowd.text.begins_with("2 pessoas"), "[visita] a loja explica: %s" % main.hud.shop._crowd.text)
	main.hud.shop.close_shop()
	Game.bag = {}
	main._chests[0].use()
	_check(await _until(func() -> bool: return Game.chests.has(0)) and Feats.done.has("bau"), "[visita] abre o baú e ganha a conquista dela")
	main.decor._seen = main.decor._props.filter(func(p: Dictionary) -> bool: return p.kind == "vagonete")[0]
	main.decor.use()
	Game.collect({"terra": 500.0})
	var kg := Game.sold_kg
	Game.sell()
	_check(await _until(func() -> bool: return Game.sold_kg >= kg + 500.0), "[visita] vende para o caixa comum")
	# Sacos: um meu que eu mesma pego de volta, e o que a Ana já tinha deixado no quintal.
	_check(await _until(func() -> bool: return main.sacks.all.size() == 1), "[visita] vê o saco que já estava no quintal")
	_look(Vector3(11, 0.1, 8), 0.0, -0.3)
	await _wait(0.4)
	Game.pocket({"mochila": {"terra": 200.0}, "tralhas": {"latinha": 1}})
	main.sacks.drop()
	_check(Game.load_kg() == 0.0 and await _until(func() -> bool: return main.sacks.all.size() == 2), "[visita] larga um saco")
	for i in 2:
		main.sacks.all.values()[0].use()
		await _until(func() -> bool: return main.sacks.all.size() == 1 - i)
	_check(main.sacks.all.is_empty() and Game.load_kg() == 350.0 and Game.trinkets == {"latinha": 1}, "[visita] pega os dois, o dela e o da Ana: %.0f kg" % Game.load_kg())
	Game.take_load()
	var lift: Lift = main.machines.lift
	_look(Vector3(lift.column.x - 2.0, lift.bottom + 0.4, lift.column.y), -PI / 2.0, 0.0)
	Game.collect({"terra": 300.0})
	await _wait(0.6)
	_check(lift.in_reach(player.position), "[visita] alcança o elevador")
	player.start_emote("danca")
	_check(await _until(func() -> bool: return Net.avatars[1].emote == "aceno"), "[visita] vê a Ana acenar de volta")
	player.stop_emote()
	player.position = Vector3(-14, 0.1, -4)
	_check(await _until(func() -> bool: return main.radio.on and main.radio.song.playing), "[visita] chega perto do radinho e ele começa")
	player.position = Vector3(lift.column.x - 2.0, lift.bottom + 0.4, lift.column.y)
	await _wait(0.4)
	lift.use()
	_check(Game.load_kg() == 0.0 and await _until(func() -> bool: return Game.sold_kg >= kg + 800.0, 15.0), "[visita] manda a carga e ela é vendida")
	_check(await _until(func() -> bool: return main.machines.belt != null), "[visita] vê a esteira que o dono montou")
	_check(await _until(func() -> bool: return main.machines.drill != null and main.machines.drill.fuel < 5.0), "[visita] vê a escavadora quase sem gasolina")
	main.machines.drill.refuel()
	_check(await _until(func() -> bool: return main.machines.drill.fuel > 15.0), "[visita] abastece")
	main.machines.stow()
	_check(await _until(func() -> bool: return main.machines.drill == null and not main.machines.kept.is_empty()), "[visita] guarda a escavadora")
	player.position = main.finds._coin.position + Vector3(0, 0.3, 0.4)
	_check(await _until(func() -> bool: return Game.coin_step == 1), "[visita] espanta a moeda")
	player.position = Vector3(-3.4, 0.1, 6.6)
	player.rotation.y = -2.7
	player.pitch = -0.1
	_check(await _until(func() -> bool: return player.knocked > 0.0, 12.0) and not player._free(), "[visita] leva a ferramentada e cai")
	await _wait(0.6)
	await _shot_if("tombo_visita")
	_check(await _until(func() -> bool: return player._free() and player._roll == 0.0, 6.0), "[visita] e levanta sozinha")
	await _shot_if("coop_visita")
	_check(await _until(func() -> bool: return main.finds.is_last_coin(), 15.0), "[visita] recebe a última moeda")
	await _wait(0.3)
	player.position = main.finds._coin.position + Vector3(0.3, 0.2, 1.2)
	_check(await _until(func() -> bool: return main.hud._ending.visible, 25.0) and Feats.done.has("fim"), "[visita] assiste ao final")
	main.hud._close_ending()
	await _wait(2.5)
	print("[visita] soma ", hash(main.terrain.density))
	Net.leave()
	_check(await _until(func() -> bool: return not Net.on and is_instance_valid(main) and main.is_node_ready() and main.hud.is_node_ready()), "[visita] saiu")
	await _wait(0.5)
	_check(Game.money == 77.0 and hash(main.terrain.density) == mine and not Game.owned.has("picareta"), "[visita] voltou para o próprio buraco, intacto")
	_check(not Net.on and Feats.done.has("turma"), "[visita] as conquistas vieram junto")


## Os bonecos com cada ferramenta, de frente, de lado e de costas.
func _dolls() -> void:
	Game.owned = {"jato": true}
	Game.refresh()
	main.hud._root.hide()
	player.hands.hide()
	var all: Array[Avatar] = []
	for i in 4:
		var a := Avatar.new()
		a.look = {"nome": ["Ana", "Beto", "Caio", "Duda"][i], "cor": i + 1, "chapeu": i}
		a.goal = Vector3(-2.4 + i * 1.6, 0, 11.0)
		a.position = a.goal
		a.tool = Balance.FERRAMENTAS.keys()[i]
		a.pitch = -0.2
		main.add_child(a)
		all.append(a)
	player.set_physics_process(false)
	var eyes := player.camera.transform
	for a in all:   # de perto, parado e em três momentos do golpe
		a.yaw = PI
		a._body.rotation.y = PI
		a.set_process(false)
		for t: float in [-1.0, 0.3, 0.55, 0.8]:
			for k in 20:
				a._process(0.02)
			a._swing = t
			a._process(0.0001)
			for eye: Array in [["f", Vector3(0, 1.3, 2.0)], ["d", Vector3(-1.4, 1.9, 1.3)]]:
				player.camera.look_at_from_position(a.position + eye[1], a.position + Vector3(0, 1.1, 0.2))
				await _shot("braco_%s_%d_%s" % [a.tool, int(t * 100.0), eye[0]])
			a._swing = -1.0
		a.set_process(true)
	player.camera.transform = eyes
	player.set_physics_process(true)
	_look(Vector3(0, 0.0, 14.6), 0.0, -0.1)
	for side: Array in [["frente", PI], ["lado", PI / 2.0], ["costas", 0.0]]:
		for a in all:
			a.yaw = side[1]
			a.flying = side[0] == "costas"
		await _wait(0.8)
		await _shot("boneco_" + side[0])


func _shot_if(n: String) -> void:
	if DisplayServer.get_name() != "headless":
		await _wait(0.5)
		await _shot(n)


func _click_once() -> void:
	_click(true)
	await _wait(0.1)
	_click(false)
	await _wait(0.1)


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _wait(0.1)


func _machine_facts() -> Array:
	var m: Machines = main.machines
	return [m.lift.column, m.lift.bottom, m.belt != null, m.drill.position, m.drill.hopper] if m.drill and m.lift else []


## Fecha e abre: tudo que importa precisa voltar igual.
func _saving() -> void:
	Game.money = 1234.5
	Game.owned["lanterna"] = true
	Game.refresh()
	player.position = Vector3(0.6, -6.9, 1.4)
	await _wait(1.2)
	var t := Time.get_ticks_usec()
	Game.save()
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var live: PackedByteArray = main.terrain.density.duplicate()
	for i in 40:   # cavar enquanto grava não pode estragar o arquivo
		main.terrain.dig(Vector3(-5, -i * 0.2, -5), 1.3, 9.0)
	Game.wait_save()
	var before := [Game.money, Game.bag, Game.trinkets, Game.owned, Game.tool, Game.coin_step, Game.sold_kg, live, main.ladder.bottom, main.finds.taken, player.position, _machine_facts(), main.sacks.state()]
	Game.world = Callable()
	Game.reset()
	await _reopen()
	var after := [Game.money, Game.bag, Game.trinkets, Game.owned, Game.tool, Game.coin_step, Game.sold_kg, main.terrain.density, main.ladder.bottom, main.finds.taken, player.position, _machine_facts(), main.sacks.state()]
	_check(before == after, "fechar e abrir mantém tudo (salvar travou %.2f ms)" % ms)
	if before != after:
		for i in before.size():
			if before[i] != after[i]:
				print("  campo %d mudou" % i, before[i] if i != 7 else "", after[i] if i != 7 else "")
	Game.save()
	Game.wait_save()
	var f := FileAccess.open(Game.save_path, FileAccess.WRITE)
	f.store_string("lixo")
	f.close()
	_check(not Game.load_save().is_empty() and Game.money == 1234.5, "arquivo estragado volta para a cópia anterior")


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


## Foto a 2,2 m do primeiro ponto que tiver vista livre.
func _portrait(n: String, spots: Array) -> void:
	player.set_physics_process(false)
	for at: Vector3 in spots:
		for i in 8:
			var way := Vector3(sin(i * PI / 4.0), 0.25, cos(i * PI / 4.0))
			if range(3, 12).all(func(k: int) -> bool: return main.terrain.sample(at + way * k * 0.25) < 90.0):
				_look(at + way * 2.2 - Vector3.UP * Balance.JOGADOR.olhos, i * PI / 4.0, -0.2)
				player._view(0.016)
				await _wait(0.6)
				await _shot(n)
				player.set_physics_process(true)
				return
	player.set_physics_process(true)
	print("sem vista livre para ", n)


func _shot(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://tests/shots")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tests/shots/%s.png" % n)


## O golpe de cada ferramenta em 12 quadros. Com um nome no fim (`maos picareta`), só ela.
func _hands_photos() -> void:
	Game.owned = {"pa": true, "picareta": true, "marreta": true, "britadeira": true, "macarico": true, "laser": true, "lanterna": true}
	_pit(8.0)
	await _wait(1.0)
	var places := {"colher": Vector3(5, 0.1, 5), "pa": Vector3(0.3, -6.9, 1.9), "picareta": Vector3(5, 0.1, 5), "britadeira": Vector3(0.3, -6.9, 1.9), "marreta": Vector3(5, 0.1, 5), "macarico": Vector3(0.3, -6.9, 1.9), "laser": Vector3(0.3, -6.9, 1.9)}
	var only := OS.get_cmdline_user_args()[-1]
	for id: String in places:
		if only != "maos" and only != id:
			continue
		Game.tool = id
		Game.refresh()
		player.camera.fov = Game.fov
		_look(places[id], 0.6, -0.3)
		player._view(0.016)
		player.set_physics_process(false)
		for k in 20:   # termina a troca de ferramenta
			player.hands.pose(-1.0, 0.5, 0.0, 0.0, 0.05)
		for i in 12:
			player.hands.pose(i / 12.0, Balance.FERRAMENTAS[id].impacto, 0.0, 0.0, 0.05)
			await _wait(0.05)
			await _shot("mao_%s_%02d" % [id, i])
			if i in [0, 5]:   # nos extremos do campo de visão
				for wide: float in [70.0, 100.0]:
					player.camera.fov = wide
					await _wait(0.05)
					await _shot("fov%d_%s_%d" % [wide, id, i])
				player.camera.fov = Game.fov
		player.set_physics_process(true)


## Da gruta à casa do vizinho, a pé, com a conversa, o baú, a saída e o jogo salvo.
func _secret() -> void:
	var b: Bunker = main.bunker
	var npc: Npc = b.neighbor
	var wall := npc.position
	for i in 26:   # o caminho de sempre: um poço no meio, embaixo da escada
		main.terrain.dig(Vector3(0, -i * 0.3, 0), 1.2, 50.0)
	main.terrain.flush()
	_check(main.terrain.sample(Vector3(-1.4, -5.6, 0)) < 128.0, "quem cava no meio esbarra na gruta")
	var guard: Dictionary = main.terrain.dig(Vector3(-7.0, -7.6, 0), 1.0, 50.0)
	_check(guard.is_empty(), "ninguém cava o chão da porta")
	_look(Vector3(-1.2, -6.9, 0.2), PI / 2.0, -0.05)
	await _wait(1.2)
	await _shot("segredo_gruta")
	_check(b._hinted, "perto da porta, você ouve a música")
	_look(Vector3(-4.6, -6.9, 0.0), PI / 2.0, 0.0)
	await _wait(0.4)
	await _shot("segredo_porta")
	Input.action_press("forward")
	await _wait(1.2)
	Input.action_release("forward")
	_check(player.position.x > -7.5, "a porta fechada segura (x = %.1f)" % player.position.x)
	await _tap(KEY_E)
	_check(Game.heard.has(Bunker.KNOWN) and Feats.done.has("segredo"), "E abre a porta, e vira conquista")
	await _wait(1.6)
	await _shot("segredo_corredor")
	Input.action_press("forward")
	await _until(func() -> bool: return player.position.x < -13.2, 6.0)
	Input.action_release("forward")
	_check(player.position.x < -13.0 and npc.caught, "dá para andar até a sala, e o vizinho está em casa")
	await _wait(0.4)
	await _shot("segredo_sala")
	_look(Vector3(-13.5, -6.95, 0.6), 0.1, 0.0)
	await _wait(0.4)
	await _shot("segredo_estante")
	_look(Vector3(-13.6, -6.95, 0.0), PI + 0.35, -0.05)
	await _wait(0.4)
	await _shot("segredo_ouro")
	_look(Vector3(-18.5, -6.95, 0.3), PI + 0.15, -0.05)
	await _wait(0.4)
	await _shot("segredo_castigo")
	_look(Vector3(-17.4, -6.95, -1.3), 0.0, -0.1)
	await _wait(0.4)
	var before: int = b._photo
	await _tap(KEY_E)
	_check(b._photos.size() == 6 and b._photo == (before + 1) % 6, "E passa a foto da tevê: %s" % main.hud._card_text.text)
	await _wait(0.3)
	await _shot("segredo_tv")
	_look(Vector3(-17.7, -6.95, -0.2), 0.75, -0.1)
	await _wait(0.4)
	await _shot("segredo_reinaldo")
	_look(Vector3(-15.6, -6.95, -0.4), PI + 0.2, -0.1)
	await _wait(0.4)
	await _shot("segredo_banho")
	_look(Vector3(-13.6, -6.95, 0.0), PI / 2.0, 0.0)
	Input.action_press("forward")
	await _until(func() -> bool: return player.position.x < -26.0, 9.0)
	Input.action_release("forward")
	_check(player.position.x < -25.9 and player.position.y > Bunker.HOUSE - 0.2, "a escada leva à casa dele (%.1v)" % player.position)
	await _wait(0.8)
	await _shot("segredo_casa")
	_check(b.chest.locked and not b.chest.prompt()[1], "o baú dele não abre antes da conversa")
	_look(Vector3(-26.3, Bunker.HOUSE + 0.05, -0.3), PI / 2.0, 0.1)
	npc._talk = 0.0
	await _wait(0.4)
	await _tap(KEY_E)
	var talk: Talk = main.hud.talk
	_check(talk.visible and npc.papers() == Texts.FLAGRA, "E confronta o vizinho")
	await _wait(0.6)
	_rects(talk)
	await _tap(KEY_1)
	await _wait(0.8)
	_check(npc.mood == "vergonha" and Game.heard.has(Bunker.CONFESSED), "ele fica sem graça: %s" % talk._line.text)
	await _shot("segredo_vergonha")
	await _tap(KEY_ESCAPE)
	_look(Bunker.BRIBE + Vector3(1.4, 0.05, -0.6), PI / 2.0 + 0.4, -0.4)
	await _wait(0.4)
	var cash := Game.money
	await _tap(KEY_E)
	_check(Game.money == cash + Balance.SUBORNO, "e o baú paga o silêncio: +%s" % Game.reais(Game.money - cash))
	Game.save()
	await _reopen()
	b = main.bunker
	_check(player.position.x < -20.0 and not b._door.on and not b.chest.locked, "o jogo salvo lá dentro abre lá dentro, com a porta aberta")
	_look(Vector3(-26.6, Bunker.HOUSE + 0.05, 2.0), PI, 0.0)
	await _wait(0.5)
	await _shot("segredo_saida")
	await _tap(KEY_E)
	await _wait(0.4)
	_check(player.position.distance_to(Bunker.OUT) < 1.0 and not b.neighbor.caught and b.neighbor.position.is_equal_approx(wall), "a porta da frente dá no quintal, e ele volta ao muro")
	_check(b.neighbor.papers().size() == Texts.PAPOS.size() + Texts.DEPOIS.size(), "o assunto entra na conversa do muro")
	Game.heard.erase(Bunker.KNOWN)
	b.neighbor._quiet = 100.0
	b.neighbor._hint(true)
	_check(Game.heard.has(200) and main.hud._card_text.text == Texts.PISTAS[0], "sem novidade, ele solta uma pista: %s" % main.hud._card_text.text)


## Um esconderijo por camada: a gruta no caminho, a porta, a sala a pé, quem mora lá, o baú e o jogo salvo lá dentro.
## Radinho: começa quando alguém chega, para sem ninguém, segue de onde estava e recomeça no fim.
func _radio() -> void:
	var r: Radio = main.radio
	var have := FileAccess.file_exists(Sfx.media.path_join(Radio.FILE))
	_look(Vector3(12, 0.1, 10), 0.0, 0.0)
	await _wait(0.5)
	if have:
		_check(await _until(func() -> bool: return r.lent, 10.0), "o arquivo do radinho abriu")
	_check(not r.on and not r.song.playing and r.clock == 0.0, "sem ninguém perto, fica parado (%s, %s, %.2f s)" % [r.on, r.song.playing, r.clock])
	player.position = Vector3(-14, 0.1, -4)
	await _wait(2.0)
	_check(r.on and r.song.playing and absf(r.song.get_playback_position() - r.clock) < 0.5 and r.clock > 1.5, "alguém chegou: toca do começo (%.1f s)" % r.clock)
	player.position = Vector3(12, 0.1, 10)
	await _wait(0.3)
	var held := r.clock
	await _wait(1.0)
	_check(not r.on and not r.song.playing and r.clock == held, "foi embora: para em %.1f s" % held)
	player.position = Vector3(-14, 0.1, -4)
	await _wait(0.5)
	_check(r.on and r.clock > held and r.clock < held + 1.0 and absf(r.song.get_playback_position() - r.clock) < 0.5, "voltou: segue de onde estava")
	var whole := r.song.stream.get_length()
	r.tune(true, whole - 1.0)
	await _wait(2.5)
	_check(r.song.playing and r.song.get_playback_position() < 3.0, "no fim, aos %.0f s, recomeça" % whole)
	r.tune(true, whole * 2.0 + 30.0)
	await _wait(0.3)
	_check(absf(r.song.get_playback_position() - 30.3) < 0.6, "quem entra depois de duas voltas cai no ponto certo")
	print("OK    arquivos de terceiros nesta máquina: ", have)


func _dens() -> void:
	Game.owned = {"pa": true, "lanterna": true}
	Game.refresh()
	Game.heard[Hideout.KNOWN] = true   # o bunker tem teste próprio
	for den: Den in main.dens:
		var name_of: String = Den.PLACES[den.id].placa
		var frame := Terrain.den_frame(den.id)
		var yaw: float = Terrain.DENS[den.id][1]
		if Terrain.DENS[den.id][2]:
			_check(main.terrain.sample(frame * Vector3(0, 1.2, 6.4)) < 128.0, "%s: quem cava no meio esbarra na gruta" % name_of)
		_check(main.terrain.dig(frame * Vector3(0, -0.6, 1.0), 1.0, 50.0).is_empty(), "%s: ninguém cava o chão da porta" % name_of)
		_look(frame * Vector3(0, 0.1, 4.2), yaw, 0.0)
		await _wait(0.9)
		await _shot("den%d_porta" % den.id)
		_check(den._hinted, "%s: tem pista na porta: %s" % [name_of, main.hud._card_text.text])
		Input.action_press("forward")
		await _wait(1.3)
		_check((frame.affine_inverse() * player.position).z > 0.4 and den._door.on, "%s: a porta fechada segura" % name_of)
		Input.action_release("forward")
		await _tap(KEY_E)
		_check(Game.heard.has(Den.FIRST + den.id), "%s: E abre a porta" % name_of)
		await _wait(1.0)
		Input.action_press("forward")
		await _until(func() -> bool: return (frame.affine_inverse() * player.position).z < -1.4, 4.0)
		Input.action_release("forward")
		var at := frame.affine_inverse() * player.position
		_check(at.z < -1.3 and absf(at.y) < 0.3, "%s: dá para entrar andando (%.1v)" % [name_of, at])
		player.hands.hide()
		await _wait(0.3)
		await _shot("den%d_sala" % den.id)
		if den.id == 1:
			var ups := 0
			var low := true
			for i in 240:   # pulos em 4 s
				await get_tree().physics_frame
				var y: float = den._alive[1].position.y
				if low and y > 0.14:
					ups += 1
					low = false
				elif y < 0.08:
					low = true
			_check(ups >= 8 and ups <= 10, "BAILE DO FUNGO: %d pulos em 4 s, na batida de 135 por minuto" % ups)
			if den._film:
				var was := den._film.stream_position
				await _wait(1.0)
				_check(den._film.is_playing() and den._film.stream_position != was and den._film.get_video_texture().get_width() == 432, "BAILE DO FUNGO: o vídeo passa no telão")
				den._film.stream_position = 13.0
				await _wait(2.5)
				_check(den._film.is_playing() and den._film.stream_position < 5.0, "BAILE DO FUNGO: e recomeça sozinho")
				await _shot("baile_telao")
		player.hands.show()
		var who: Vector3 = Den.PLACES[den.id].onde
		_look(frame * Vector3(who.x, 0.05, who.z + 1.7), yaw, 0.0)
		await _wait(0.4)
		await _tap(KEY_E)
		_check(main.hud._card_text.text == Den.PLACES[den.id].fala[0], "%s: E puxa conversa: %s" % [name_of, main.hud._card_text.text])
		var chest: Treasure = main._chests[Treasure.places().find(Den.chest_spot(den.id))]
		var spot: Vector3 = Den.PLACES[den.id].bau
		var stand := Vector3(spot.x - signf(spot.x) * 1.3, 0.05, spot.z)
		_look(frame * stand, yaw - signf(spot.x) * PI / 2.0, -0.5)
		await _wait(0.4)
		await _shot("den%d_bau" % den.id)
		var cash := Game.money
		await _tap(KEY_E)
		_check(Game.chests.has(chest.id) and Game.money > cash, "%s: o baú paga %s" % [name_of, Game.reais(Game.money - cash)])
	Game.pocket({"mochila": {"terra": 50.0}, "tralhas": {}})
	main.sacks.drop()
	await _wait(1.0)
	var sack: Sack = main.sacks.all.values()[0]
	_check(absf(sack.position.y - player.position.y) < 0.2 and Hideout.holds(sack.position), "um saco largado na sala secreta para no chão dela: %.1v" % sack.position)
	_check(Feats.done.has("esconderijo"), "as seis portas abertas viram conquista")
	Game.save()
	await _reopen()
	_check(Hideout.holds(player.position) and main.dens.all(func(d: Den) -> bool: return not d._door.on), "o jogo salvo lá dentro abre lá dentro, com as portas abertas")
	await _wait(0.5)
	_check(main.sacks.all.size() == 1 and absf(main.sacks.all.values()[0].position.y - player.position.y) < 0.2, "e o saco continua no chão")


## As duas ruas, os túneis, a casa e as horas do dia.
func _town_photos() -> void:
	main.hud._root.hide()
	player.hands.hide()
	player.set_physics_process(false)
	for h: Array in [["dia", 150.0], ["poente", 368.0], ["noite", 480.0]]:
		Game.played = h[1]
		for p: Array in [["norte", Vector3(1.0, 0.1, -8.4), 0.0, 0.08], ["sul", Vector3(-12.0, 0.1, 2.0), PI, 0.12], ["sul_alto", Vector3(-3.0, 9.0, 4.0), PI, -0.02], ["tunel", Vector3(24.0, 5.5, -27.0), -1.2, 0.0], ["quintal", Vector3(-4.0, 0.1, -10.0), PI - 0.2, 0.0], ["casa", Vector3(-2.0, 0.1, 9.5), PI - 0.35, 0.12], ["norte_alto", Vector3(2.0, 7.0, -14.0), 0.35, -0.2]]:
			_look(p[1], p[2], p[3])
			player._view(0.016)
			await _wait(0.35)
			Game.played = h[1]
			await _shot("rua_%s_%s" % [h[0], p[0]])
	_pit(6.0)
	_look(Vector3(0.6, -5.4, 1.4), 0.4, -0.2)
	player._view(0.016)
	await _wait(1.0)
	await _shot("rua_noite_buraco")
	Game.played = Day.DIA - Day.MANHA + 45.0
	_look(Vector3(0.0, 0.1, 9.0), Day.at(Game.played).giro.y + PI, 0.5)
	player._view(0.016)
	await _wait(0.6)
	await _shot("rua_noite_lua")


func _photos() -> void:
	Game.owned = {"pa": true, "elevador": true, "esteira": true, "broca": true}
	Game.tool = "pa"
	Game.refresh()
	_pit(8.0)
	main.machines.place("elevador", Vector3(2.4, -7.0, 1.0))
	main.machines.place("esteira", Vector3.ZERO)
	main.machines.place("broca", Vector3(-2.4, -7.0, 1.6))
	main.machines.belt.send({"mochila": {"terra": 10.0}, "tralhas": {}})
	await _wait(2.0)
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
	_look(Vector3(1.0, 0.1, -8.4), 0.0, 0.08)
	await _wait(0.4)
	await _shot("rua")
	_look(Vector3(9.0, 0.1, 9.6), 0.72, -0.1)
	await _wait(0.4)
	await _shot("quintal_longe")
	_look(Vector3(-1.9, 0.1, -7.4), 0.35, -0.05)
	await _wait(0.4)
	await _shot("vendedor")
	for id: String in ["flamingo", "caramelo", "luzes", "piscina"]:
		Game.owned[id] = true
	Game.refresh()
	_look(Vector3(-9.0, 0.1, -9.2), 3.9, -0.12)
	await _wait(0.4)
	await _shot("enfeites")
	_look(Vector3(-7.8, 0.1, -6.6), 1.2, -0.45)
	await _wait(0.4)
	await _shot("cachorro")
	_look(Vector3(8.6, 0.1, 1.0), -1.4, -0.25)
	await _wait(0.4)
	await _shot("enfeites2")
	_look(Vector3(7.0, 0.1, -7.4), -0.5, -0.35)
	await _wait(0.4)
	await _shot("curva")
	_look(Vector3(0, 0.1, -9.0), PI, -0.3)
	await _wait(0.6)
	await _shot("casa")
	for i in 6:
		Game.found[i] = true
	Game.changed.emit()
	_look(Vector3(-6.4, 0.1, -7.6), 0.0, -0.1)
	await _wait(0.8)
	await _shot("estante")
	_look(Vector3(-13.6, 0.1, -5.2), PI / 2.0 + 0.25, 0.1)
	await _wait(1.5)
	await _shot("vizinho")
	_rects(main.hud._root)
	Game.found = {}
	# Árvore no meio da partida.
	Game.money = 1000.0
	Game.layer = 1
	Game.owned = {"pa": true, "mochila": true, "lanterna": true, "fio": true}
	Game.refresh()
	main.hud.shop.open_shop()
	await _wait(0.3)
	await _shot("arvore")
	_rects(main.hud.shop)
	main.hud.shop._turn_to("Máquinas")
	Game.money = 40000.0
	Game.owned.merge({"picareta": true, "elevador": true, "esteira": true, "broca": true, "broca2": true})
	Game.refresh()
	(main.hud.shop._cards["ponta"] as Button).grab_focus()
	await _wait(0.3)
	await _shot("arvore_maquinas")
	_rects(main.hud.shop)
	main.hud.shop.close_shop()
	for w: Node3D in main.finds._wonders.values():
		w.queue_free()
	main.finds._wonders.clear()
	# Uma foto por camada, com o poço até lá.
	_pit(170.0)
	Game.record = 200.0
	Game.owned = {"pa": true, "picareta": true, "britadeira": true, "macarico": true, "laser": true, "lanterna": true}
	Game.layer = 5
	main.hud._card.hide()
	for p: Array in [["pedra", 30.0, "picareta"], ["caverna", 68.0, "britadeira"], ["geleira", 100.0, "macarico"], ["selva", 140.0, "macarico"], ["cidade", 169.0, "laser"]]:
		Game.tool = p[2]
		Game.refresh()
		player.light.visible = true
		_look(Vector3(0.3, -p[1] + 1.0, 1.0), 2.4, -0.15)
		Input.action_press("dig")
		await _wait(1.2)
		await _shot(p[0])
		print("%s: em %s" % [p[0], player.position])
	Input.action_release("dig")
	await _portrait("cogumelo", main.finds._items.filter(func(it: Dictionary) -> bool: return it.kind == "cogumelo").map(func(it: Dictionary) -> Vector3: return it.node.position + Vector3.UP * 0.4))
	var gems: Array = []
	for slice in range(12, 19):
		for o: Array in main.decor._ores.get(slice, []):
			if o[0].mesh.resource_name.begins_with("cristal") and main.terrain.sample(o[2]) < 170.0:
				gems.append(o[2])
	print("cristais expostos: ", gems.size())
	await _portrait("cristal", gems)
	var h: Vector3 = main.decor.home
	_look(h + Vector3(-1.6, 0.3, 6.0), -0.25, -0.02)
	await _wait(1.0)
	await _shot("cidade_larga")
	_look(main.decor.resident.global_position + main.decor.resident.global_basis * Vector3(0.2, 0.2, 2.6), main.decor.resident.rotation.y, 0.0)
	await _wait(0.6)
	await _tap(KEY_E)
	await _wait(0.5)
	await _shot("morador")
	player.light.visible = false
	await _wait(0.8)
	await _shot("sem_lanterna")
	# Partida nova: a primeira coisa que o jogador vê.
	Game.world = Callable()
	Game.erase_save()
	await _reopen()
	await _wait(0.6)
	await _shot("comeco")
	Input.action_press("dig")
	await _wait(0.2)
	await _shot("colher")


## Retângulos da HUD, para conferir margens.
func _rects(c: Control) -> void:
	if c.is_visible_in_tree() and (c is Label or c is PanelContainer or c is ProgressBar or c is Button or c is Section):
		print("RECT %s %s %s" % [c.get_class(), c.get_global_rect(), (c as Label).text if c is Label else ""])
	for k in c.get_children():
		if k is Control:
			_rects(k)


func _fps() -> void:
	await get_tree().process_frame   # Game aplica o vídeo no fim do primeiro quadro
	if "baixa" in OS.get_cmdline_user_args():
		Game.video.merge(Graphics.QUALIDADE["Baixa"], true)
	Game.video.vsync = false
	Graphics.apply(get_tree(), Game.video)
	Game.owned = {"pa": true, "picareta": true, "britadeira": true, "lanterna": true, "mochila4": true}
	Game.tool = "britadeira"
	Game.refresh()
	player.light.show()
	main.terrain.stats = {"build_ms": [], "apply_ms": [], "wait_ms": []}
	await _wait(1.5)
	await _sample("parado no quintal", 4.0)
	for i in Sacks.MOST:
		main.sacks.add({"mochila": {"terra": 14000.0}, "tralhas": {}}, player.position + Vector3((i % 8 - 3.5) * 1.6, 0.5, -2.5 - i / 8 * 1.6))
	await _wait(1.0)
	await _sample("com %d sacos à vista" % main.sacks.all.size(), 4.0)
	for id: int in main.sacks.all.keys():
		main.sacks.pour(id, INF)
	_look(Vector3(-12.0, 0.1, 2.0), PI, 0.1)
	Game.played = Day.DIA - Day.MANHA - 3.0
	await _sample("virado para a cidade, na troca do sol pela lua", 6.0)
	Game.played = Day.DIA - Day.MANHA + 60.0
	await _wait(1.0)
	await _sample("parado no quintal, de noite", 4.0)
	Game.played = 60.0
	await _wait(1.0)
	_playing = true
	await _sample("britadeira na terra", 10.0)
	_pit(66.0)
	player.position = Vector3(0.3, -60.0, 1.0)
	Game.owned.merge({"elevador": true, "esteira": true, "broca": true, "broca2": true, "broca3": true, "broca4": true, "ponta": true, "deposito2": true})
	Game.refresh()
	main.machines.place("elevador", Vector3(2.4, -65.0, 1.0))
	main.machines.place("esteira", Vector3.ZERO)
	main.machines.place("broca", Vector3(-2.4, -65.0, 1.6))
	await _wait(12.0)   # o elevador abre o poço dele
	main.terrain.stats = {"build_ms": [], "apply_ms": [], "wait_ms": []}
	await _sample("britadeira e as três máquinas nas cavernas", 14.0)
	for what: String in ["desabamento", "enchente"]:
		main.events.begin(what, 1, player.position)
		await _sample("britadeira durante o evento %s" % what, 5.0)
	main.events.finish()
	_playing = false
	for id: String in Balance.MELHORIAS:
		if Balance.MELHORIAS[id].ramo == "casa":
			Game.owned[id] = true
	Game.refresh()
	_look(Home.AT + Vector3(-3.6, 0.1, 2.6), -0.7, -0.12)
	await _wait(1.0)
	await _sample("na casa mobiliada", 3.0)
	main.gate._swing(1.0)
	_look(Gate.SPOT + Vector3(0.5, 0.1, -3.5), 0.0, -0.5)
	await _wait(1.0)
	await _sample("na beirada do magma", 5.0)
	main.bunker.open_door(false)
	_look(Vector3(-13.6, -6.95, 0.0), PI / 2.0, 0.0)
	await _wait(1.0)
	await _sample("na sala vermelha", 4.0)
	for i in main.dens.size():
		main.dens[i].open_door(false)
		_look(Terrain.den_frame(i) * Vector3(0, 0.05, -0.9), Terrain.DENS[i][1], 0.0)
		await _wait(0.7)
		await _sample("no %s" % Den.PLACES[i].placa, 2.0)
	for n: String in main.terrain.stats:
		var l: Array = main.terrain.stats[n]
		l.sort()
		print("%s: 1%% pior %.2f ms, máx %.2f ms (%d)" % [n, l[int(l.size() * 0.99)], l[-1], l.size()])


## Quanto cada parte pesa: desliga uma por vez, em cada lugar, e compara com tudo ligado.
func _cost() -> void:
	await get_tree().process_frame
	Game.video.vsync = false
	Graphics.apply(get_tree(), Game.video)
	Game.owned = {"pa": true, "picareta": true, "britadeira": true, "lanterna": true, "elevador": true, "esteira": true, "broca": true, "jato": true}
	Game.tool = "britadeira"
	Game.record = 200.0
	Game.layer = 5
	Game.refresh()
	_pit(172.0)
	main.machines.place("elevador", Vector3(2.4, -65.0, 1.0))
	main.machines.place("esteira", Vector3.ZERO)
	main.machines.place("broca", Vector3(-2.4, -65.0, 1.6))
	player.light.show()
	player.set_physics_process(false)
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	var env: Environment = main._env
	var hide := func(n: Node) -> Callable: return func(on: bool) -> void: n.visible = on
	var group := func(g: String) -> Callable: return func(on: bool) -> void:
		for n: Node3D in get_tree().get_nodes_in_group(g):
			n.visible = on
	var parts := {
		"contorno": group.call("contorno"), "mato": group.call("mato"), "HUD": hide.call(main.hud._root), "terreno": hide.call(main.terrain), "maos": hide.call(player.hands),
		"decor": hide.call(main.decor), "lanterna": hide.call(player.light),
		"ssao": func(on: bool) -> void: env.ssao_enabled = on, "brilho": func(on: bool) -> void: env.glow_enabled = on,
		"nevoa": func(on: bool) -> void: Game.video.efeitos = 2 if on else 1,
		"sombra do sol": func(on: bool) -> void: main._sun.shadow_enabled = on,
		"sombra lanterna": func(on: bool) -> void: player.light.shadow_enabled = on,
		"SMAA": func(on: bool) -> void: get_tree().root.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if on else Viewport.SCREEN_SPACE_AA_DISABLED,
		"meia escala": func(on: bool) -> void: get_tree().root.scaling_3d_scale = 1.0 if on else 0.5,
	}
	await _wait(12.0)   # o elevador abre o poço dele
	var clock_in := []
	for n: Node in find_children("*", "", true, false) + [Game, Net, Sfx, Feats]:
		for f: String in ["_process", "_physics_process"]:
			if n.has_method(f) and n.can_process():
				var t := Time.get_ticks_usec()
				for i in 40:
					n.call(f, 0.0001)
				clock_in.append([(Time.get_ticks_usec() - t) / 40.0, "%s%s" % [(n.get_script() as Script).resource_path.get_file(), " (física)" if f == "_physics_process" else ""]])
	clock_in.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	print("scripts, µs por chamada: ", ", ".join(clock_in.slice(0, 14).map(func(a: Array) -> String: return "%s %.0f" % [a[1], a[0]])))
	for p: Array in [["quintal", Vector3(5.5, 0.1, 6.5), 0.75, -0.25], ["cavernas", Vector3(0.3, -63.0, 1.0), 2.4, -0.15], ["selva", Vector3(0.3, -139.0, 1.0), 2.4, -0.15]]:
		_look(p[1], p[2], p[3])
		player._view(0.016)
		await _wait(1.5)
		var base: Array = await _span(view)
		var info := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var shade := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		print("== %s: quadro %.2f ms | placa %.2f | desenho %.2f | desenhos %d + %d sombra | triângulos %d k" % [p[0], base[0], base[1], base[2], info, shade, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0])
		for part: String in parts:
			parts[part].call(false)
			await _wait(0.25)
			var off: Array = await _span(view)
			parts[part].call(true)
			await _wait(0.25)
			var again: Array = await _span(view)   # antes e depois: o relógio da placa varia
			base = [(base[0] + again[0]) / 2.0, (base[1] + again[1]) / 2.0, (base[2] + again[2]) / 2.0]
			print("   %-16s quadro %+.2f | placa %+.2f | desenho %+.2f" % [part, base[0] - off[0], base[1] - off[1], base[2] - off[2]])
			base = again


## Médias de 0,6 s: quadro, placa e preparo do desenho, em ms.
func _span(view: RID) -> Array:
	var sum := [0.0, 0.0, 0.0]
	var n := 0
	var start := Time.get_ticks_usec()
	while Time.get_ticks_usec() - start < 600000:
		await get_tree().process_frame
		sum[1] += RenderingServer.viewport_get_measured_render_time_gpu(view)
		sum[2] += RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu()
		n += 1
	sum[0] = (Time.get_ticks_usec() - start) / 1000.0
	return sum.map(func(v: float) -> float: return v / n)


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


# ---------------------------------------------------------------- 1.5.0

## Os cinco eventos, sozinho: tests/run.sh eventos
func _events() -> void:
	var ev: Events = main.events
	Game.owned = {"pa": true, "picareta": true, "mochila4": true, "jato": true}
	Game.tool = "picareta"
	Game.refresh()
	_pit(14.0)
	ev._draw_one()
	_check(ev.kind == "", "ninguém no buraco, nada acontece")
	_look(Vector3(0, -13.6, 0.7), 0.0, -0.2)
	await _wait(0.8)
	var floor_y := player.position.y
	var kinds := {}
	for i in 60:
		ev._draw_one()
		kinds[ev.kind] = true
		ev.finish()
	_check(kinds.has_all(Balance.EVENTO.keys()), "o sorteio sai em todos: %s" % ", ".join(kinds.keys()))
	for s: int in main.sacks.all.keys():
		main.sacks.pour(s, INF)
	# Desabamento: fica parado, leva pedrada, não perde nada e ganha um saco.
	Game.bag = {"terra": 100.0}
	ev.begin("desabamento", 1, player.position)
	_check(ev._rocks.size() >= 3 and ev.left > 0.0, "o desabamento tem %d pedras" % ev._rocks.size())
	await _wait(2.2)
	player.pitch = -0.55
	await _shot_if("evento_desabamento")
	await _wait(2.0)
	_check(await _until(func() -> bool: return ev.kind == "", 12.0) and main.sacks.all.size() == 1 and Game.bag == {"terra": 100.0}, "acaba, deixa um saco de minério e a mochila fica intacta")
	main.sacks.pour(main.sacks.all.keys()[0], INF)
	await _until(func() -> bool: return player._free())
	# Gás: tonteia, não prende e explode com fogo.
	ev.start("gas", player.position + Vector3(0.6, 1, 0), 1, 5)
	await _wait(0.4)
	_check(player.woozy == 1.0 and player._free() and ev.status() != "", "o gás deixa tonto, mas dá para andar: %s" % ev.status())
	await _shot_if("evento_gas")
	Game.bag = {}
	var solid := _solid_near(ev._at)
	player.blast(player.position + Vector3(0, 1, 0))
	_check(ev.kind == "" and _solid_near(player.position) < solid and Game.load_kg() > 100.0, "dinamite acende o gás e abre um salão: %.0f kg" % Game.load_kg())
	await _wait(0.2)
	_check(player.woozy == 0.0, "o gás some junto")
	await _until(func() -> bool: return player._free())
	# Ouro: só com a ferramenta, com limite, e some no prazo.
	Game.bag = {}
	_look(Vector3(0, floor_y, 0.7), 0.0, 0.0)
	await _wait(1.0)
	ev.begin("ouro", 1, player.position)
	_check(ev.kind == "ouro", "o veio aparece numa parede à vista")
	var gold := ev._at
	player.look_at(Vector3(gold.x, player.position.y, gold.z))
	var away := (player.camera.global_position - gold).normalized()
	player.set_physics_process(false)
	player.camera.look_at_from_position(gold + away * 1.6, gold)
	await _shot_if("evento_ouro")
	for i in 20:
		ev.struck(gold + away * 1.5, -away, 2.5)
	player.set_physics_process(true)
	var want: float = Balance.chest_value(-gold.y) * Balance.EVENTO.ouro.premio
	_check(absf(Game.bag.ouro * Balance.MATERIAIS.ouro.preco - want) < 1.0 and ev._hits == 14, "o veio paga %s e acaba em 14 golpes" % Game.reais(want))
	ev.left = 0.05
	await _wait(0.2)
	_check(ev.kind == "" and ev.get_child_count() == 0, "o tempo acaba e o veio some")
	# Enchente: boia até perto da boca e desce sem machucar.
	_look(Vector3(0, floor_y, 0.7), 0.0, 0.0)
	ev.begin("enchente", 1, player.position)
	await _wait(8.5)
	player.pitch = -0.5
	await _shot_if("evento_enchente")
	player.set_physics_process(false)
	player.position.y = ev._water.position.y + 1.2
	player.camera.look_at_from_position(ev._water.position + Vector3(2.2, 3.2, 2.2), ev._water.position + Vector3(-1, 0, -1))
	await _shot_if("evento_agua")
	player.position.y -= 2.2
	player.set_physics_process(true)
	_check(player.position.y > ev._at.y + 5.0 and player.position.y < ev._water.position.y, "a água leva você para cima: %s" % Game.metros(-player.position.y))
	ev._t = 30.0
	ev.left = 8.0
	_check(await _until(func() -> bool: return ev.kind == "", 12.0) and await _until(func() -> bool: return player.water == -INF, 0.5) and player.stunned == 0.0, "a água baixa e ninguém se machuca")
	# Toupeira: rouba da mochila, e três golpes trazem tudo de volta.
	await _until(func() -> bool: return player.is_on_floor())
	Game.bag = {"terra": 1000.0}
	ev.begin("toupeira", 1, player.position)
	_check(absf(Game.bag.terra - 750.0) < 0.1 and ev._mole_up > 0.0, "a toupeira leva um quarto da mochila")
	await _wait(0.4)
	player.look_at(Vector3(ev._at.x, player.position.y, ev._at.z))
	player.pitch = -0.45
	await _shot_if("evento_toupeira")
	for i in 3:
		await _until(func() -> bool: return ev._mole_up > 0.3)
		var at := ev._mole.position + Vector3.UP * 0.5
		_check(ev.struck(at + Vector3(0, 0.6, 0.6), Vector3(0, -0.7, -0.7), 2.0), "acertou a toupeira")
	_check(ev.kind == "" and main.sacks.all.values().any(func(s: Sack) -> bool: return absf(s.cargo.mochila.get("terra", 0.0) - 250.0) < 0.1) and main.sacks.all.size() == 2 and Feats.done.has("toupeira"), "ela devolve o saco e deixa outro")
	for s: int in main.sacks.all.keys():
		main.sacks.pour(s, INF)
	main.sacks.add({"mochila": {"terra": 90.0}, "tralhas": {}}, player.position + Vector3(1, 0.3, 0))
	ev.begin("toupeira", 1, player.position)
	_check(main.sacks.all.is_empty() and Game.bag.terra == 750.0, "se há um saco no chão, ela prefere o saco")
	ev._pops = 9
	_check(await _until(func() -> bool: return ev.kind == "", 6.0), "sem ninguém bater, ela foge")
	_check(Feats.counts.evento >= 5.0 and Feats.done.has("susto"), "cinco eventos dão a conquista")
	# Num bairro apertado nada trava: sorteia muitas vezes com o robô em volta.
	for i in 30:
		ev.begin(Balance.EVENTO.keys()[i % 5], 1, player.position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)))
		await get_tree().process_frame
		await get_tree().process_frame
	ev.finish()
	await _until(func() -> bool: return player._free(), 6.0)
	_check(player._free() and main.terrain.sample(player.position + Vector3.UP) < 128.0, "depois de 30 eventos seguidos ainda dá para andar")


func _solid_near(at: Vector3) -> int:
	var n := 0
	for x in range(-4, 5):
		for y in range(-4, 5):
			for z in range(-4, 5):
				n += int(main.terrain.sample(at + Vector3(x, y, z)) >= 128.0)
	return n


## Mural, pedregulhos e corrida, sozinho: tests/run.sh turma
func _crew_and_board() -> void:
	var board: Board = main.board
	var crew: Crew = main.crew
	await _wait(1.2)
	_check(Game.orders.all(func(o: Dictionary) -> bool: return not o.is_empty()), "o mural já abre com três pedidos")
	_check(Game.orders.all(func(o: Dictionary) -> bool: return Balance.MATERIAIS.get(o.item, {"nivel": 1}).nivel == 1), "de começo, só o que a colher alcança: %s" % ", ".join(Game.orders.map(func(o: Dictionary) -> String: return o.item)))
	_look(Vector3(9.4, 0.1, -7.6), 0.0, 0.0)
	await _wait(1.2)   # o mural se atualiza uma vez por segundo
	_check(player.near in board._spots and player.near.text.begins_with("Aceitar"), "E aceita: %s" % player.near.text)
	await _shot_if("mural")
	Game.orders[1] = {"quem": 0, "item": "latinha", "qtd": 3, "feito": 0, "paga": 80.0, "ate": Game.played + 300.0, "aceita": false}
	Game.changed.emit()
	await _wait(0.1)
	_tap(KEY_E)
	await _wait(0.2)
	_check(Game.orders[1].aceita and "latinhas" in board.status(), "aceitou, e o canto lembra: %s" % board.status())
	_check(not board._spots[1].ok and board._spots[1].text.begins_with("Traga"), "sem latinha, diz onde procurar: %s" % board._spots[1].text)
	Game.trinkets = {"latinha": 5}
	Game.bag = {"terra": 30.0}
	var money := Game.money
	Game.sell()
	_check(Game.trinkets == {"latinha": 3} and Game.money > money, "vender não leva o que a encomenda pede")
	money = Game.money
	_tap(KEY_E)
	await _wait(0.2)
	_check(Game.orders[1].is_empty() and Game.trinkets.is_empty() and Game.money == money + 80.0, "entregar paga o combinado")
	await _shot_if("mural_pago")
	Game.orders[0] = {"quem": 1, "item": "terra" if Texts.PEDIDOS.has("terra") else "argila", "qtd": 100, "feito": 40, "paga": 900.0, "ate": Game.played - 1.0, "aceita": true}
	money = Game.money
	_check(await _until(func() -> bool: return Game.money > money and Game.orders[0].get("feito", 0) == 0, 8.0), "prazo vencido paga só o que chegou: %s" % Game.reais(Game.money - money))
	Game.owned = {"pa": true, "picareta": true, "marreta": true, "mochila4": true}
	Game.refresh()
	main.terrain.deepest = 90.0
	var seen := {}
	for i in 200:
		var o := board.offer()
		seen[o.item] = true
		var plain := Board.worth(o.item, o.qtd)
		if o.paga < plain * 2.0 or o.qtd < 1 or Balance.PEDIDOS_KG.get(o.item, 0.0) > 90.0:
			_check(false, "pedido ruim: %s" % o)
	_check(seen.size() >= 6, "a 90 m pedem coisas de várias camadas: %s" % ", ".join(seen.keys()))
	for item: String in Texts.PEDIDOS:
		_check(Board.what(item, 2).length() > 4, Board.what(item, 2)) if item in ["minhoca", "ferro"] else null
	main.terrain.deepest = 0.0
	# Pedregulho: sozinho, só com dinamite.
	Game.tool = "picareta"
	var at: Vector3 = Crew.ROCKS[0]
	main.terrain.dig(at + Vector3(-1.6, 1, 0), 1.6, 50.0)
	main.terrain.dig(at + Vector3(-1.6, 0.2, 0), 1.6, 50.0)
	_look(at + Vector3(-1.9, -0.6, 0), -PI / 2.0, -0.05)
	await _wait(1.0)
	await _shot_if("pedregulho")
	Input.action_press("dig")
	await _wait(1.6)
	Input.action_release("dig")
	_check(crew._rocks.has(0) and "duas pessoas" in main.hud._say_text.text, "sozinho a pedra não sai: %s" % main.hud._say_text.text)
	money = Game.money
	player.blast(crew._rocks[0].position + Vector3(-1.4, 0.8, 0))
	_check(not crew._rocks.has(0) and Game.money > money and Game.cleared.has(Crew.FIRST), "dinamite quebra e paga %s" % Game.reais(Game.money - money))
	var low: Node3D = crew._rocks[1]
	main.terrain.dig(low.position + Vector3.DOWN * 1.2, 1.5, 50.0)
	var was := low.position.y
	await _wait(1.0)
	_check(low.position.y < was - 0.8, "cavar embaixo derruba o pedregulho: %s" % Game.metros(was - low.position.y))
	await _until(func() -> bool: return player._free())
	# Corrida.
	_look(Vector3(8.4, 0.1, 1.2), -PI / 2.0, -0.1)
	await _wait(0.5)
	_check(player.near == crew._watch, "o relógio responde a E")
	await _shot_if("corrida")
	_tap(KEY_E)
	_check(await _until(func() -> bool: return crew.race > 0.0, 7.0), "a corrida começa depois da contagem")
	Game.collect({"terra": 321.0})
	await _wait(0.2)
	_check("321 kg" in crew.status(), "o canto conta: %s" % crew.status().replace("\n", ", "))
	crew.race = 0.05
	await _wait(0.4)
	_check(crew.race < 0.0 and Feats.counts.corrida_kg == 321.0 and Feats.done.has("corrida"), "acaba e guarda o recorde")
	Feats.save_file()
	Feats.load_file()
	_check(Feats.counts.corrida_kg == 321.0, "o recorde volta depois de fechar")
	_key(KEY_C, true)
	await _wait(0.1)
	_key(KEY_C, false)
	_check("amigos" in main.hud._say_text.text and player.tow == 0, "sozinho, a corda só explica")


## A casa, o catálogo e tapar o buraco: tests/run.sh casa
func _house() -> void:
	var home: Home = main.home
	Game.money = 1000000.0
	Game.changed.emit()
	_look(Vector3(0.0, 0.1, 14.8), PI, 0.0)
	await _wait(0.6)
	_check(player.near is Spot and player.near.text == "Entrar em casa", "a porta responde a E")
	await _shot_if("casa_porta")
	_tap(KEY_E)
	await _wait(0.6)
	_check(Home.inside(player.position) and player.is_on_floor() and main.hud._depth.text == "Em casa", "entrou em casa")
	await _shot_if("casa_vazia")
	_check(not home._cup_spot.ok or Feats.done.size() > 0, "a estante segue as conquistas")
	_look(Home.AT + Vector3(1.75, 0.1, 2.4), PI, -0.1)
	await _wait(0.4)
	_check(player.near is Spot and player.near.text == "Ver catálogo de móveis", "o catálogo fica ao lado da porta")
	_tap(KEY_E)
	await _wait(0.3)
	var page: Stall = main.hud.catalog
	_check(page.visible and Game.busy and page._rows.size() == 14, "abre com 14 móveis")
	await _shot_if("catalogo")
	_tap(KEY_ESCAPE)
	await _wait(0.2)
	_check(not page.visible and not Game.busy, "Esc fecha")
	for id: String in page._rows:
		page._press(id)
	home._refresh()
	_check(page._rows.keys().all(func(id: String) -> bool: return Game.owned.has(id)) and home._put.size() == 14 and Feats.done.has("lar"), "comprou tudo, por %s" % Game.reais(1000000.0 - Game.money))
	Game.surcharge()
	await _wait(0.3)
	for eye: Array in [["casa_1", Vector3(3.2, 0.1, 2.2), 0.75], ["casa_2", Vector3(-3.6, 0.1, 2.6), -0.7], ["casa_3", Vector3(1.8, 0.1, -2.4), 2.6], ["casa_4", Vector3(-1.0, 0.1, -2.2), -2.5]]:
		_look(Home.AT + eye[1], eye[2], -0.12)
		await _shot_if(eye[0])
	# Dá para andar por tudo: do meio até a porta, sem móvel no caminho.
	_look(Home.AT + Vector3(0, 0.1, -2.4), PI, 0.0)
	Input.action_press("forward")
	await _wait(1.9)
	Input.action_release("forward")
	_check(player.near is Spot and player.near.text == "Voltar ao quintal", "a passagem até a porta está livre")
	home._zap()
	_check(home._channel == 1 and home._screen.text == Texts.CANAIS[1][1], "a tevê muda de canal")
	# Lembranças: uma de cada, e um prêmio no fim.
	for k: String in Home._kinds():
		Game.trinkets = {k: 2}
		Game.changed.emit()
		home._keep_one()
		home._refresh()
		_check(Game.kept.has(k) and Game.trinkets[k] == 1, "guardou %s" % k) if k == "minhoca" else null
	Game.trinkets = {}
	home._refresh()
	_check(Game.kept.size() == Home._kinds().size() and Feats.done.has("lembranca") and home._keepsakes.get_child_count() == Game.kept.size(), "a estante ficou completa")
	_look(Home.AT + Vector3(2.6, 0.1, -1.0), -PI / 2.0 + 0.5, 0.05)
	await _shot_if("casa_lembrancas")
	_look(Home.AT + Vector3(-2.6, 0.1, -1.0), PI / 2.0, 0.05)
	await _shot_if("casa_trofeus")
	# Fechar e abrir dentro de casa.
	var there := player.position
	Game.orders[2] = {"quem": 3, "item": "ferro", "qtd": 100, "feito": 10, "paga": 900.0, "ate": Game.played + 400.0, "aceita": true}
	var asked: Dictionary = Game.orders[2].duplicate()
	Game.save()
	Game.wait_save()
	Game.world = Callable()
	Game.reset()
	await _reopen()
	await _wait(0.4)
	_check(player.position.distance_to(there) < 0.3 and Game.kept.size() == Home._kinds().size() and main.home._put.size() == 14 and Game.orders[2] == asked, "fechar e abrir em casa mantém casa, estante e encomenda")
	main.home.go_out()
	await _wait(0.5)
	_check(absf(player.position.y) < 0.3 and player.is_on_floor(), "sai no quintal")
	# Tapar o buraco.
	_look(Vector3(-9.4, 0.1, -9.4), 0.7, -0.1)
	await _wait(0.4)
	_check(player.near != main._again, "antes do final não dá para tapar o buraco")
	Game.ended = true
	Game.owned["pa"] = true
	Game.found[2] = true
	Game.bag = {"terra": 40.0}
	Game.refresh()
	_pit(6.0)
	await _wait(0.4)
	_check(player.near == main._again, "depois do final, o monte de terra responde")
	_tap(KEY_E)
	await _wait(0.2)
	var form: Refill = main.hud.refill
	_check(form.visible and form._go.disabled and form._stay.has_focus(), "sem escolher um bônus não dá para tapar, e o foco está em ficar")
	await _shot_if("tapar_1")
	_tap(KEY_ENTER)
	await _wait(0.2)
	_check(not form.visible and Game.owned.has("pa"), "Enter sem querer só fecha")
	var before := hash(main.terrain.density)
	form.open()
	form._cards.preco.pressed.emit()
	await _shot_if("tapar_2")
	form._go.pressed.emit()
	await _wait(1.0)
	_check(is_instance_valid(main) and Game.hole() == 2 and Game.money == 0.0 and Game.bag.is_empty() and not Game.owned.has("pa") and not Game.ended and Game.coin_step == 0, "recomeçou do zero no buraco 2")
	main.home._refresh()
	_check(Game.owned.has("pato") and Game.found.has(2) and Game.kept.size() == Home._kinds().size() and main.home._put.size() == 14, "a casa, as descobertas e as lembranças ficaram")
	_check(is_equal_approx(Game.mult("preco"), 1.35) and Feats.done.has("tapado"), "o bônus vale: %.2fx" % Game.mult("preco"))
	_check(hash(main.terrain.density) != before and main.terrain.deepest < 2.0, "o terreno é outro")
	await _shot_if("buraco_2")
	var fresh := hash(main.terrain.density)
	Game.save()
	Game.wait_save()
	Game.world = Callable()
	Game.reset()
	await _reopen()
	await _wait(0.4)
	_check(Game.hole() == 2 and hash(main.terrain.density) == fresh and Game.legacy == {"preco": 1}, "fechar e abrir volta ao mesmo buraco 2")
	# Desligou o computador logo depois de tapar, antes de o buraco novo abrir.
	Game.refill("forca")
	Game.reset()
	await _reopen()
	await _wait(0.3)
	_check(Game.hole() == 3 and Game.legacy == {"preco": 1, "forca": 1} and Game.owned.has("sofa") and player.is_on_floor(), "cair a luz no meio não perde nada: buraco 3")
	await _wardrobe()


## Roupa: tudo que o editor oferece, e os chapéus trancados.
func _wardrobe() -> void:
	Feats.done.erase("magnata")
	Game.hat = 4
	_check(Net.me().chapeu == 0, "chapéu trancado não aparece")
	Feats.done["magnata"] = true
	_check(Net.me().chapeu == 4, "com a conquista, aparece")
	var menu: Menu = main.hud.menu
	menu.open("amigos")
	await _wait(0.2)
	await _shot_if("roupa")
	var rows := menu._look.get_child_count()
	(menu._look.get_child(2).get_child(3) as Button).pressed.emit()
	_check(Game.pants == 2 and menu._look.get_child_count() == rows and menu._look.get_child(2).get_child(3).has_focus(), "trocar a cor do macacão mantém o foco")
	var n := Game.beard
	(menu._look.get_child(4) as Button).pressed.emit()
	(menu._look.get_child(5) as Button).pressed.emit()
	_check(Game.beard == (n + 1) % 5 and Game.glasses == 1, "barba e óculos trocam")
	Feats.done.erase("magnata")
	for i in 12:
		(menu._look.get_child(3) as Button).pressed.emit()
		if not Avatar.hat_open(Game.hat):
			_check(false, "ofereceu chapéu trancado")
	menu.back()
	menu.close()
	var saved := [Game.pants, Game.beard, Game.glasses]
	Game.load_config()
	_check([Game.pants, Game.beard, Game.glasses] == saved, "a roupa fica salva")
	_check(Net._clean_look({"nome": "X", "cor": 99, "macacao": -3, "barba": 50, "oculos": 2}) == {"nome": "X", "cor": 5, "chapeu": 0, "macacao": 0, "barba": 4, "oculos": 2}, "roupa estranha vinda da rede é corrigida")


## Dois jogos: eventos, encomenda, pedregulho, corda, corrida, gestos em dupla e buraco novo: tests/run.sh turma2
func _duo_host() -> void:
	Game.nick = "Ana"
	Game.shirt = 1
	Game.pants = 2
	Game.glasses = 3
	Game.owned = {"pa": true, "picareta": true, "mochila4": true, "sofa": true}
	Game.tool = "picareta"
	Game.refresh()
	_pit(14.0)
	main.terrain.dig(Crew.ROCKS[0] + Vector3(-1.8, 0.6, 0), 2.0, 50.0)
	Net.host(false)
	_look(Vector3(11, 0.1, 6), 0.0, -0.1)
	_check(await _until(func() -> bool: return Net.avatars.size() == 1, 20.0), "[dono] a visita entrou")
	var id: int = Net.avatars.keys()[0]
	var guest: Avatar = Net.avatars[id]
	_check(guest.look.oculos == 2 and guest.look.macacao == 4, "[dono] vê a roupa nova da visita")
	_check(await _until(func() -> bool: return guest.emote == "toca", 12.0), "[dono] a visita chama para o toca aqui")
	player.start_emote("toca")
	await _wait(0.5)
	await _shot_if("dupla_toca")
	_check(player.emote == "toca" and player._me.met >= 0.0 and guest.met >= 0.0, "[dono] os dois bonecos se encontram")
	_check(await _until(func() -> bool: return player.emote == "", 4.0) and Feats.done.has("toca"), "[dono] acaba junto e dá a conquista")
	_check(await _until(func() -> bool: return guest.emote == "abraco", 8.0), "[dono] a visita pede um abraço")
	player.start_emote("abraco")
	await _wait(1.0)
	_check(player.position.distance_to(guest.goal) < 1.0, "[dono] o abraço chega perto: %.2f m" % player.position.distance_to(guest.goal))
	await _shot_if("dupla_abraco")
	await _until(func() -> bool: return player.emote == "", 4.0)
	# Encomenda que a visita aceita e entrega.
	Game.orders[0] = {"quem": 2, "item": "latinha", "qtd": 2, "feito": 0, "paga": 70.0, "ate": Game.played + 300.0, "aceita": false}
	Game.changed.emit()
	var money := Game.money
	_check(await _until(func() -> bool: return Game.money >= money + 70.0, 10.0), "[dono] a visita entregou a encomenda")
	_check(await _until(func() -> bool: return Game.kept.has("minhoca"), 8.0), "[dono] a visita pôs uma lembrança na estante")
	# Pedregulho a dois.
	var rock: Node3D = main.crew._rocks[0]
	_look(rock.position + Vector3(-1.7, 0.4, 0.4), -PI / 2.0, -0.2)
	money = Game.money
	await _until(func() -> bool: return guest.goal.y < -9.0, 10.0)
	Input.action_press("dig")
	await _wait(0.7)
	await _shot_if("dupla_pedra")
	_check(await _until(func() -> bool: return not main.crew._rocks.has(0), 12.0) and Game.money > money, "[dono] a pedra quebra com os dois batendo: %s" % Game.reais(Game.money - money))
	Input.action_release("dig")
	# Corda: a visita está no fundo, o dono puxa da beirada.
	_look(Vector3(-2.6, 0.1, 0.7), -PI / 2.0, -0.7)
	_check(await _until(func() -> bool: return main.crew.below() == id, 8.0), "[dono] a corda alcança a visita, a %s" % Game.metros(-guest.goal.y))
	_key(KEY_C, true)
	await _wait(0.9)
	await _shot_if("dupla_corda")
	_check(await _until(func() -> bool: return guest.goal.y > -0.6, 8.0), "[dono] puxou a visita até em cima: %s" % guest.goal)
	_key(KEY_C, false)
	await _wait(0.3)
	_check(main.crew._lines.is_empty(), "[dono] a corda some ao soltar")
	# Toupeira que rouba da visita.
	await _until(func() -> bool: return guest.goal.y < -10.0, 8.0)
	await _wait(0.4)
	main.events.begin("toupeira", id, guest.goal)
	_check(await _until(func() -> bool: return main.events._loot.get("mochila", {}).get("terra", 0.0) > 200.0, 4.0), "[dono] a toupeira roubou da mochila da visita")
	_check(await _until(func() -> bool: return main.events.kind == "", 30.0) and main.sacks.all.size() == 2, "[dono] a visita acertou a toupeira e o saco voltou")
	main.events.begin("gas", id, guest.goal)
	_check(await _until(func() -> bool: return main.events.kind == "", 8.0), "[dono] a visita acendeu o gás")
	# Corrida.
	_check(await _until(func() -> bool: return main.crew.race > 0.0, 12.0), "[dono] a visita deu a largada")
	Game.collect({"terra": 100.0})
	_check(await _until(func() -> bool: return main.crew.scores.get(id, 0.0) >= 250.0, 6.0), "[dono] o placar mostra os dois: %s" % main.crew.status().replace("\n", ", "))
	main.crew.race = 0.3
	_check(await _until(func() -> bool: return main.crew.champion != 0, 4.0) and main.crew.champion == id, "[dono] quem cavou mais ganhou")
	await _wait(1.0)
	print("[dono] soma ", hash(main.terrain.density))
	await _wait(1.0)
	# Buraco novo com a visita dentro.
	Game.ended = true
	Net.refill("mochila")
	_check(await _until(func() -> bool: return is_instance_valid(main) and main.is_node_ready() and Net.avatars.size() == 1 and Game.hole() == 2, 12.0), "[dono] tapou o buraco e a visita continua na sala")
	_check(await _until(func() -> bool: return Net.avatars.size() == 1 and Net.avatars.values()[0].emote == "aceno", 20.0), "[dono] a visita chegou ao buraco 2 e acenou")
	print("[dono] novo ", hash(main.terrain.density))
	_check(await _until(func() -> bool: return Net.avatars.is_empty(), 15.0), "[dono] a visita saiu")
	Net.leave()


func _duo_guest() -> void:
	Game.nick = "Beto"
	Game.shirt = 3
	Game.hat = 1
	Game.pants = 4
	Game.glasses = 2
	Game.money = 77.0
	Game.refresh()
	await _wait(1.0)
	var mine := hash(main.terrain.density)
	Net.join("127.0.0.1")
	_check(await _until(func() -> bool: return Net.guest and is_instance_valid(main) and main.is_node_ready() and Net.avatars.size() == 1, 20.0), "[visita] entrou")
	await _wait(0.5)
	main.home._refresh()
	_check(Net.avatars[1].look.macacao == 2 and Net.avatars[1].look.oculos == 3 and main.home._put.has("sofa"), "[visita] vê a roupa da Ana e o sofá da casa")
	_look(Vector3(11, 0.1, 4.6), PI, 0.0)
	await _wait(0.8)
	player.start_emote("toca")
	_check(await _until(func() -> bool: return player.emote == "toca" and player._me.met >= 0.0, 6.0), "[visita] a Ana respondeu ao toca aqui")
	_check(await _until(func() -> bool: return player.emote == "", 4.0) and Feats.done.has("toca"), "[visita] e a conquista também veio")
	await _wait(0.8)
	player.start_emote("abraco")
	_check(await _until(func() -> bool: return player.emote == "" and Net.avatars[1].emote == "", 9.0), "[visita] abraçou e soltou")
	_check(await _until(func() -> bool: return Game.orders[0].get("item") == "latinha" and Game.orders[0].paga == 70.0, 8.0), "[visita] vê a encomenda no mural")
	main.board._press(0)
	_check(await _until(func() -> bool: return Game.orders[0].get("aceita", false), 4.0), "[visita] aceita")
	Game.trinkets = {"latinha": 2, "minhoca": 1}
	Game.changed.emit()
	main.board._press(0)
	_check(await _until(func() -> bool: return Feats.counts.encomenda == 1.0, 4.0) and Game.trinkets == {"minhoca": 1}, "[visita] entrega e recebe o crédito")
	main.home._keep_one()
	_check(await _until(func() -> bool: return Game.kept.has("minhoca"), 4.0) and Game.trinkets.is_empty(), "[visita] guarda uma lembrança")
	await _wait(0.6)
	var rock: Node3D = main.crew._rocks[0]
	_look(rock.position + Vector3(-1.7, 0.4, -0.7), -PI / 2.0 - 0.3, -0.2)
	await _wait(0.6)
	Input.action_press("dig")
	_check(await _until(func() -> bool: return not main.crew._rocks.has(0), 14.0) and Feats.done.has("pedregulho"), "[visita] a pedra quebrou aqui também")
	Input.action_release("dig")
	_look(Vector3(0.6, -13.0, 0.7), 0.0, 0.3)
	_check(await _until(func() -> bool: return player.tow == 1, 12.0), "[visita] sente a corda")
	_check(await _until(func() -> bool: return player.tow == 0 and player.position.y > -1.0, 8.0) and player.stunned == 0.0, "[visita] chegou em cima inteira: %s" % player.position)
	await _wait(1.0)
	Game.bag = {"terra": 1000.0}
	_look(Vector3(0, -13.0, 0.7), 0.0, -0.2)
	_check(await _until(func() -> bool: return main.events.kind == "toupeira" and Game.bag.terra < 760.0, 12.0), "[visita] foi roubada: sobram %.0f kg" % Game.bag.terra)
	while main.events.kind == "toupeira":
		if main.events._mole_up > 0.3 and main.events._mole_up < 1.7:
			var at: Vector3 = main.events._mole.position + Vector3.UP * 0.5
			main.events.struck(at + Vector3(0, 0.6, 0.6), Vector3(0, -0.7, -0.7), 2.0)
			await _wait(0.5)
		await get_tree().process_frame
	_check(Feats.done.has("toupeira"), "[visita] pegou a toupeira")
	_check(await _until(func() -> bool: return main.events.kind == "gas", 6.0), "[visita] vê o gás")
	main.events.ignite()
	_check(main.events.kind == "", "[visita] acendeu")
	await _until(func() -> bool: return player._free(), 6.0)
	main.crew._ask_race()
	_check(await _until(func() -> bool: return main.crew.race > 0.0, 8.0), "[visita] corrida valendo")
	Game.collect({"terra": 250.0})
	await _wait(1.2)
	main.crew.race = minf(main.crew.race, 0.6)
	_check(await _until(func() -> bool: return main.crew.champion == multiplayer.get_unique_id(), 5.0), "[visita] ganhou a corrida")
	await _wait(0.8)
	print("[visita] soma ", hash(main.terrain.density))
	_check(await _until(func() -> bool: return is_instance_valid(main) and main.is_node_ready() and Net.main == main and not Game.busy and Game.hole() == 2 and Net.guest and Net.avatars.size() == 1, 20.0), "[visita] foi junto para o buraco 2")
	_check(Game.money == 0.0 and Game.bag.is_empty() and Game.owned.keys() == ["sofa"] and is_equal_approx(Game.mult("mochila"), 1.5) and not Game.busy, "[visita] com o bônus da sala, o sofá e mais nada: %s" % [[Game.money, Game.bag, Game.owned, Game.mult("mochila"), Game.busy]])
	await _wait(0.6)
	player.start_emote("aceno")
	await _wait(0.6)
	print("[visita] novo ", hash(main.terrain.density))
	await _wait(0.8)
	Net.leave()
	_check(await _until(func() -> bool: return not Net.on and is_instance_valid(main) and main.is_node_ready() and main.hud.is_node_ready()), "[visita] saiu")
	await _wait(0.5)
	_check(Game.money == 77.0 and hash(main.terrain.density) == mine and Game.hole() == 1, "[visita] voltou para o próprio buraco, intacto")

