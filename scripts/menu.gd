class_name Menu
extends Control
## Tela inicial e menu do Esc: ajustes, conquistas e a sala com amigos. Uma página por vez.

signal begun                 # saiu da tela inicial para o jogo

const ON_OFF := {true: "sim", false: "não"}

var player: Player

var _pages := {}
var _page := ""
var _home := "pausa"         # para onde as páginas de dentro voltam
var _first := {}             # página -> quem recebe o foco
var _title: Label            # da pausa
var _start: Button
var _progress: Label
var _update: Button
var _update_problem: Label
var _friends: Array[Button] = []         # um na tela inicial, outro na pausa
var _feats_buttons: Array[Button] = []
var _leave: Button
var _quit: Button
var _wipe: Button
var _wipe_sure := false
var _video: VBoxContainer
var _songs := VBoxContainer.new()
var _only_mine: CheckButton
var _feats := GridContainer.new()
var _feats_title: Label
var _room: VBoxContainer
var _look := VBoxContainer.new()
var _doll := Node3D.new()
var _code_typed := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_build_title()
	_build_pause()
	_build_settings()
	_build_songs()
	_build_feats()
	_build_friends()
	Sfx.songs_changed.connect(func() -> void:
		if _page == "musicas":
			_fill_songs())
	Net.changed.connect(func() -> void:
		if _page == "amigos":
			_fill_friends()
		elif _page == _home:
			_fill_home())


func open(page := "pausa") -> void:
	if _page == "":
		_home = "inicio" if page == "inicio" else "pausa"
		if _home == "pausa":
			Game.save()
		Game.halt(true)
	_wipe_sure = false
	for n: String in _pages:
		_pages[n].visible = n == page
	_page = page
	match page:
		"inicio", "pausa": _fill_home()
		"conquistas": _fill_feats()
		"ajustes": _fill_video()
		"musicas":
			Sfx.scan()
			_fill_songs()
		"amigos": _fill_friends()
	if _first.has(page):
		_first[page].grab_focus()


func close() -> void:
	_page = ""
	for n: String in _pages:
		_pages[n].hide()
	Game.save_config()
	Game.halt(false)


## Esc: da página de dentro volta para a pausa ou a tela inicial; da pausa, para o jogo.
func back() -> void:
	if _page == "pausa":
		close()
	elif _page == "musicas":
		open("ajustes")
	elif _page != "inicio":
		if _page == "ajustes" or _page == "amigos":
			Game.save_config()
		open(_home)


func is_open() -> bool:
	return _page != ""


func _add_page(id: String, heading: String, width: float) -> VBoxContainer:
	var made := Ui.screen(self, heading, width)
	_pages[id] = made[0]
	return made[1]


func _build_title() -> void:
	var page := MarginContainer.new()
	page.set_anchors_preset(PRESET_FULL_RECT)
	page.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_theme_constant_override("margin_left", 96)
	page.hide()
	add_child(page)
	_pages.inicio = page
	var side := VBoxContainer.new()
	side.size_flags_horizontal = SIZE_SHRINK_BEGIN
	side.size_flags_vertical = SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 32)
	page.add_child(side)
	var name_label := Ui.label("All This\nfor a Coin", 128, Color.WHITE, 800)
	name_label.add_theme_constant_override("line_spacing", -84)
	name_label.add_theme_constant_override("outline_size", 36)
	name_label.add_theme_color_override("font_outline_color", Ui.INK)
	side.add_child(name_label)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = SIZE_SHRINK_BEGIN
	panel.add_theme_stylebox_override("panel", Ui.sticker(Ui.PAPER, 20, 32, 32))
	side.add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 440
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	_progress = Ui.label("", 22, Ui.SOFT, 600)
	col.add_child(_progress)
	_start = Ui.primary(Ui.button("", _begin))
	_first.inicio = _start
	col.add_child(_start)
	_update = Ui.button("", func() -> void:
		if Updater.state == "pronta":
			Updater.restart()
		else:
			Updater.download())
	col.add_child(_update)
	_update_problem = Ui.note("", Ui.INK)
	col.add_child(_update_problem)
	_add_common(col)
	col.add_child(Ui.button("Sair do jogo", Game.quit))
	_wipe = Ui.quiet(Ui.button("", _restart))   # apaga tudo: fica discreto
	col.add_child(_wipe)
	col.add_child(Ui.label("Versão %s" % Updater.current(), 18, Ui.SOFT, 500))
	Updater.changed.connect(_fill_update)
	_fill_update()


func _fill_update() -> void:
	_update.visible = Updater.state != ""
	_update_problem.visible = Updater.state == "erro"
	_update_problem.text = Updater.problem
	match Updater.state:
		"nova": _update.text = "Atualizar para a versão %s, %d MB" % [Updater.version, Updater.megabytes]
		"baixando": _update.text = "Baixando a versão %s: %d%%" % [Updater.version, Updater.percent()]
		"pronta": _update.text = "Reiniciar para atualizar"
		"erro": _update.text = "Tentar atualizar de novo"


func _begin() -> void:
	close()
	begun.emit()
	var veil := ColorRect.new()   # disfarça o corte da câmera
	veil.color = Ui.INK
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	veil.set_anchors_preset(PRESET_FULL_RECT)
	add_child(veil)
	var tw := create_tween()
	tw.tween_property(veil, "color:a", 0.0, 0.4)
	tw.tween_callback(veil.queue_free)


## O que a tela inicial e a pausa têm em comum.
func _add_common(col: VBoxContainer) -> void:
	_friends.append(Ui.button("", open.bind("amigos")))
	col.add_child(_friends[-1])
	_feats_buttons.append(Ui.button("", open.bind("conquistas")))
	col.add_child(_feats_buttons[-1])
	col.add_child(Ui.button("Ajustes", open.bind("ajustes")))


func _build_pause() -> void:
	var col := _add_page("pausa", "Jogo pausado", 440)
	_title = col.get_child(0)
	var resume := Ui.primary(Ui.button("Continuar", close))
	_first.pausa = resume
	col.add_child(resume)
	_add_common(col)
	_leave = Ui.button("Voltar à tela inicial", _to_title)
	col.add_child(_leave)
	_quit = Ui.button("", Game.quit)
	col.add_child(_quit)


func _fill_home() -> void:
	# Com gente na sala o buraco não para, e o menu não pode dizer que parou.
	_title.text = "Menu" if Net.on else "Jogo pausado"
	for b in _friends:
		b.text = "Sala com amigos, %d de %d" % [Net.people.size(), Net.MOST] if Net.on else "Jogar com amigos"
	for b in _feats_buttons:
		b.text = "Conquistas, %d de %d" % [Feats.done.size(), FeatList.TODAS.size()]
	_leave.visible = not Net.on   # com a sala aberta, sair dela vem antes
	_quit.text = "Sair do jogo" if Net.guest else "Salvar e sair"
	_wipe.text = "Começar de novo"
	var begun_before := Game.played >= 5.0
	_wipe.visible = begun_before and not Net.on
	_start.text = "Continuar cavando" if begun_before else "Começar a cavar"
	_progress.visible = begun_before
	_progress.text = "Seu buraco: %s de fundura, %s" % [Game.metros(player.terrain.deepest), Game.reais(Game.money)]


func _to_title() -> void:
	Game.save()
	Game.save_config()
	Game.title = true
	Game.halt(false)
	Net.reload.call()


## Pede um segundo clique: apaga o buraco inteiro.
func _restart() -> void:
	if not _wipe_sure:
		_wipe_sure = true
		_wipe.text = "Clique de novo para apagar tudo"
		return
	Game.world = Callable()
	Game.erase_save()
	Game.save_config()
	Game.halt(false)
	Net.reload.call()


# ---------------------------------------------------------------- ajustes

func _build_settings() -> void:
	var col := _add_page("ajustes", "Ajustes", 960)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 48)
	col.add_child(row)
	var game := _column(row, "Jogo")
	_first.ajustes = Ui.slider(game, 0.0, 1.0, 0.05, Game.volume, func(v: float) -> String: return "Volume: %d%%" % roundi(v * 100.0), func(v: float) -> void:
		Game.volume = v
		AudioServer.set_bus_volume_linear(0, v)
		Sfx.play("moeda", 0.3))
	_switch(game, "Música de fundo", Game.tune_on, func(on: bool) -> void: Game.tune_on = on)
	Ui.slider(game, 0.0, 1.0, 0.05, Game.tune, func(v: float) -> String: return "Volume da música: %d%%" % roundi(v * 100.0), func(v: float) -> void: Game.tune = v)
	game.add_child(Ui.button("Escolher as músicas", open.bind("musicas")))
	Ui.slider(game, 0.0, 1.0, 0.05, Game.music, func(v: float) -> String: return "Radinho do Edemilson: %d%%" % roundi(v * 100.0), func(v: float) -> void:
		Game.music = v
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Musica"), v))
	Ui.slider(game, 0.2, 3.0, 0.1, Game.mouse, func(v: float) -> String: return "Sensibilidade do mouse: %d%%" % roundi(v * 100.0), func(v: float) -> void: Game.mouse = v)
	Ui.slider(game, 70.0, 100.0, 1.0, Game.fov, func(v: float) -> String: return "Campo de visão: %d graus" % roundi(v), func(v: float) -> void:
		Game.fov = v
		player.camera.fov = v)
	_switch(game, "Tremor da câmera", Game.shake, func(on: bool) -> void: Game.shake = on)
	_switch(game, "Tela cheia", not Game.video.janela, func(on: bool) -> void: _set_video("janela", not on))
	_switch(game, "Sincronia vertical", Game.video.vsync, func(on: bool) -> void: _set_video("vsync", on))
	_video = _column(row, "Gráficos")
	col.add_child(Ui.button("Voltar", back))


func _build_songs() -> void:
	var col := _add_page("musicas", "Músicas", 640)
	col.add_child(Ui.label("Suas músicas", 26, Ui.INK, 800))
	col.add_child(Ui.note("Ponha MP3, OGG ou WAV na pasta e volte ao jogo."))
	_songs.add_theme_constant_override("separation", 12)
	col.add_child(_songs)
	var folder := Ui.primary(Ui.button("Abrir a pasta", func() -> void:
		DirAccess.make_dir_recursive_absolute(Sfx.folder)
		OS.shell_open(ProjectSettings.globalize_path(Sfx.folder))))
	_first.musicas = folder
	col.add_child(folder)
	_only_mine = _switch(col, "Tocar só as suas", Game.tune_mine, func(on: bool) -> void:
		Game.tune_mine = on
		Sfx.reshuffle())
	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	col.add_child(gap)
	col.add_child(Ui.label("Músicas do jogo", 26, Ui.INK, 800))
	# A licença do Purrple Cat pede autor, link e aviso de mudança à vista de quem joga.
	col.add_child(Ui.note("Purrple Cat, purrplecat.com, com volume ajustado. Licença: creativecommons.org/licenses/by/4.0"))
	col.add_child(Ui.note("HoliznaCC0, em domínio público"))
	col.add_child(Ui.button("Voltar", back))


func _fill_songs() -> void:
	Ui.clear(_songs)
	var n := Sfx.mine.size() - Sfx.broken.size()
	_songs.add_child(Ui.label("Nenhuma música sua por enquanto" if n == 0 else "1 música sua no sorteio" if n == 1 else "%d músicas suas no sorteio" % n, 22, Ui.INK, 700))
	if not Sfx.broken.is_empty():
		var names := Sfx.broken.map(func(p: String) -> String: return p.get_file().left(40))
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color("ffc9b0"), 12, 16, 12), 3))
		p.add_child(Ui.note("Não deu para tocar %s%s. Tente salvar de novo como MP3." % [", ".join(names.slice(0, 2)), " e mais %d" % (names.size() - 2) if names.size() > 2 else ""], Ui.INK))
		_songs.add_child(p)
	_only_mine.visible = n > 0


func _column(row: Control, heading: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 12)
	col.add_child(Ui.label(heading, 26, Ui.INK, 800))
	row.add_child(col)
	return col


func _switch(col: Control, what: String, on: bool, apply: Callable) -> CheckButton:
	var b := CheckButton.new()
	b.text = "%s: %s" % [what, ON_OFF[on]]
	b.button_pressed = on
	Ui.point(b)
	b.toggled.connect(func(now: bool) -> void:
		b.text = "%s: %s" % [what, ON_OFF[now]]
		apply.call(now))
	col.add_child(b)
	return b


func _set_video(key: String, value: Variant) -> void:
	Game.video[key] = value
	Graphics.apply(get_tree(), Game.video)
	_name_quality()


## Refeita ao trocar de qualidade, porque ela muda todos os outros controles.
func _fill_video() -> void:
	for c in _video.get_children().slice(1):
		_video.remove_child(c)
		c.queue_free()
	var row := HBoxContainer.new()
	_video.add_child(row)
	for n: String in Graphics.QUALIDADE:
		var b := Ui.button(n, func() -> void:
			Game.video.merge(Graphics.QUALIDADE[n], true)
			Graphics.apply(get_tree(), Game.video)
			_fill_video()
			(_video.get_child(1).get_child(Graphics.QUALIDADE.keys().find(n)) as Button).grab_focus())
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(b)
	_name_quality()
	Ui.slider(_video, 50.0, 100.0, 5.0, Game.video.escala * 100.0, func(v: float) -> String: return "Resolução do buraco: %d%%" % roundi(v), func(v: float) -> void: _set_video("escala", v / 100.0))
	_cycle("Sombras", "sombras", [0, 1, 2], ["desligadas", "simples", "nítidas"])
	_cycle("Efeitos de luz", "efeitos", [0, 1, 2], ["desligados", "simples", "completos"])
	_cycle("Limite de quadros", "limite", Graphics.LIMITES, ["sem limite", "60 por segundo", "120 por segundo", "144 por segundo"])
	for s: Array in [["Contorno de desenho", "contorno"], ["Bordas suaves", "suave"], ["Poeira e confete", "particulas"], ["Mato e flores", "mato"]]:
		_switch(_video, s[0], Game.video[s[1]], func(on: bool) -> void: _set_video(s[1], on))


## A qualidade em uso fica em mostarda; mexer em um item só apaga as três.
func _name_quality() -> void:
	if _video.get_child_count() < 2:
		return
	var now := Graphics.quality(Game.video)
	(_video.get_child(0) as Label).text = "Gráficos: %s" % now.to_lower()
	for b: Button in _video.get_child(1).get_children():
		if b.text == now:
			Ui.primary(b)
		else:
			for s: String in ["normal", "hover", "pressed"]:
				b.remove_theme_stylebox_override(s)


func _cycle(what: String, key: String, values: Array, names: Array) -> void:
	var b := Button.new()
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Ui.point(b)
	b.text = "%s: %s" % [what, names[values.find(Game.video[key])]]
	b.pressed.connect(func() -> void:
		var i := (values.find(Game.video[key]) + 1) % values.size()
		_set_video(key, values[i])
		b.text = "%s: %s" % [what, names[i]])
	_video.add_child(b)


# ---------------------------------------------------------------- conquistas

func _build_feats() -> void:
	var col := _add_page("conquistas", "Conquistas", 1440)
	_feats_title = col.get_child(0)
	_feats.columns = 3
	_feats.add_theme_constant_override("h_separation", 12)
	_feats.add_theme_constant_override("v_separation", 5)
	col.add_child(_feats)
	var b := Ui.button("Voltar", back)
	_first.conquistas = b
	col.add_child(b)


func _fill_feats() -> void:
	_feats_title.text = "Suas conquistas, %d de %d" % [Feats.done.size(), FeatList.TODAS.size()]
	Ui.clear(_feats)
	for id: String in FeatList.TODAS:
		var f: Dictionary = FeatList.TODAS[id]
		var won: bool = Feats.done.has(id)
		var card := PanelContainer.new()
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color("ffe08a") if won else Color("e9d3a8"), 12, 16, 3), 3 if won else 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)
		row.add_child(Ui.medal(won, 44))
		var text := VBoxContainer.new()
		text.add_theme_constant_override("separation", 0)
		text.size_flags_horizontal = SIZE_EXPAND_FILL
		text.add_child(Ui.label(f.nome, 20, Ui.INK, 800))
		var line: String = f.texto
		if not won and f.meta > 1 and Feats.counts[f.conta] >= 1.0:
			line += ": %s de %s" % [Game.milhar(Feats.counts[f.conta]), Game.milhar(f.meta)]
		text.add_child(Ui.label(line, 18, Ui.INK if won else Ui.SOFT, 500))
		row.add_child(text)
		_feats.add_child(card)


# ---------------------------------------------------------------- amigos

func _build_friends() -> void:
	var col := _add_page("amigos", "Jogar com amigos", 1000)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 48)
	col.add_child(row)
	var left := _column(row, "Você")
	left.size_flags_stretch_ratio = 0.8
	var box := SubViewportContainer.new()
	box.stretch = true
	box.custom_minimum_size = Vector2(0, 300)
	left.add_child(box)
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	box.add_child(view)
	var eye := Camera3D.new()
	eye.position = Vector3(0, 1.25, 4.0)
	eye.fov = 38.0
	view.add_child(eye)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, 0.5, 0)
	view.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(1, 0.95, 0.88)
	env.environment.ambient_light_energy = 0.45
	view.add_child(env)
	_doll.rotation.y = PI - 0.5
	view.add_child(_doll)
	_look.add_theme_constant_override("separation", 12)
	left.add_child(_look)
	_room = VBoxContainer.new()
	_room.size_flags_horizontal = SIZE_EXPAND_FILL
	_room.add_theme_constant_override("separation", 12)
	row.add_child(_room)
	col.add_child(Ui.button("Voltar", back))


func _process(delta: float) -> void:
	if _page == "amigos":
		_doll.rotate_y(delta * 0.6)


func _dress() -> void:
	Ui.clear(_doll)
	var a := Avatar.new()
	a.look = Net.me()
	_doll.add_child(a)
	player.hands.wear(Avatar.CORES[Game.shirt])


func _fill_friends() -> void:
	_dress()
	Ui.clear(_look)
	Ui.clear(_room)
	if Net.on:   # a roupa fica como todos já viram
		_look.add_child(Ui.label(Net.me().nome, 26, Ui.INK, 800))
	else:
		var field := _field("Seu nome", Game.nick, 14, func(t: String) -> void: Game.nick = Game.clean_nick(t))
		_look.add_child(field)
		_swatches("Camisa", Avatar.CORES, Game.shirt, func(i: int) -> void: Game.shirt = i)
		_swatches("Macacão", Avatar.MACACOES, Game.pants, func(i: int) -> void: Game.pants = i)
		var hats := range(Avatar.CHAPEUS.size()).filter(Avatar.hat_open)
		_wear("Chapéu", Avatar.CHAPEUS, hats, Game.hat, func(i: int) -> void: Game.hat = i)
		_wear("Barba", Avatar.BARBAS, range(Avatar.BARBAS.size()), Game.beard, func(i: int) -> void: Game.beard = i)
		_wear("Óculos", Avatar.OCULOS, range(Avatar.OCULOS.size()), Game.glasses, func(i: int) -> void: Game.glasses = i)
		for i: int in Avatar.PREMIO:
			if i not in hats:
				_look.add_child(Ui.note("Próximo chapéu: %s, com a conquista %s" % [(Avatar.CHAPEUS[i] as String).to_lower(), FeatList.TODAS[Avatar.PREMIO[i]].nome]))
				break
	match Net.state:
		"": _offer_room()
		"abrindo", "aberta": _show_code()
		"procurando":
			_room.add_child(Ui.label("Entrando na sala", 26, Ui.INK, 800))
			_room.add_child(Ui.note("Procurando o buraco do seu amigo. Pode levar alguns segundos."))
			_focus_on(Ui.button("Cancelar", Net.cancel))
		"dentro":
			_room.add_child(Ui.label("Você está no buraco de %s" % Net.people[1].nome, 26, Ui.INK, 800))
			_list_people()
			_room.add_child(Ui.note("O dinheiro e as melhorias são de todos. A mochila, a gasolina e as conquistas são suas."))
			_focus_on(Ui.button("Sair da sala", Net.leave))


## Uma fileira de cores com o nome na frente.
func _swatches(what: String, colors: Array, now: int, pick: Callable) -> void:
	var row := HBoxContainer.new()
	var title := Ui.label(what, 22, Ui.INK, 700)
	title.custom_minimum_size.x = 104
	row.add_child(title)
	var at := _look.get_child_count()
	for i in colors.size():
		var b := Ui.button("", func() -> void:
			pick.call(i)
			_fill_friends()
			(_look.get_child(at).get_child(i + 1) as Button).grab_focus())
		b.custom_minimum_size = Vector2(40, 40)
		b.tooltip_text = "%s, cor %d" % [what, i + 1]
		for s: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, Ui.inked(Ui.box(colors[i], 20, 0, 0), 6 if i == now else 2))
		row.add_child(b)
	_look.add_child(row)


## Um botão que passa pelas opções, uma por clique.
func _wear(what: String, names: Array, open_ones: Array, now: int, pick: Callable) -> void:
	var at := _look.get_child_count()
	var i: int = maxi(open_ones.find(now), 0)
	var text: String = names[open_ones[i]]
	_look.add_child(Ui.button(text if text.begins_with("Sem ") else "%s: %s" % [what, text.to_lower()], func() -> void:
		pick.call(open_ones[(i + 1) % open_ones.size()])
		_fill_friends()
		(_look.get_child(at) as Button).grab_focus()))


func _focus_on(b: Button) -> void:
	_room.add_child(b)
	b.grab_focus()


func _offer_room() -> void:
	_room.add_child(Ui.label("Abrir o seu buraco", 26, Ui.INK, 800))
	_room.add_child(Ui.note("Você recebe um código para mandar aos amigos. Cabem %d pessoas." % Net.MOST))
	_focus_on(Ui.primary(Ui.button("Abrir sala", Net.host)))
	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	_room.add_child(gap)
	_room.add_child(Ui.label("Entrar no buraco de alguém", 26, Ui.INK, 800))
	_room.add_child(Ui.note("O seu buraco fica salvo e espera você voltar."))
	var field := _field("Código da sala", _code_typed, 19, func(t: String) -> void: _code_typed = t)
	var edit := field.get_child(1) as LineEdit
	edit.placeholder_text = "XXXX-XXXX-XXXX-XXXX"
	edit.text_submitted.connect(func(_t: String) -> void: Net.join(_code_typed))
	_room.add_child(field)
	if Net.problem != "":
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color("ffc9b0"), 12, 16, 12), 3))
		p.add_child(Ui.note(Net.problem, Ui.INK))
		_room.add_child(p)
	_room.add_child(Ui.button("Entrar", func() -> void: Net.join(_code_typed)))


func _show_code() -> void:
	if Net.state == "abrindo":
		_room.add_child(Ui.label("Abrindo a sala", 26, Ui.INK, 800))
		_room.add_child(Ui.note("Pedindo passagem ao seu roteador. Leva uns segundos."))
		_focus_on(Ui.button("Cancelar", Net.leave))
		return
	_room.add_child(Ui.label("Mande este código", 26, Ui.INK, 800))
	var slip := PanelContainer.new()
	slip.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color.WHITE, 12, 16, 12), 3))
	var code := Ui.label(Net.code, 34, Ui.INK, 800)
	code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slip.add_child(code)
	_room.add_child(slip)
	var copy := Ui.primary(Ui.button("Copiar código", func() -> void: DisplayServer.clipboard_set(Net.code)))
	copy.pressed.connect(func() -> void: copy.text = "Código copiado")
	_focus_on(copy)
	_room.add_child(Ui.note("Vale para amigos em qualquer lugar. O código contém o endereço da sua internet: mande só para quem você conhece." if Net.internet else "Este código só vale na mesma rede da casa: seu roteador não abriu passagem. De longe, usem o Radmin VPN ou o Tailscale e digitem, no lugar do código, o endereço que ele mostra."))
	_list_people()
	_room.add_child(Ui.button("Fechar a sala", Net.leave))


func _list_people() -> void:
	for id: int in Net.people:
		var row := HBoxContainer.new()
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(24, 24)
		dot.size_flags_vertical = SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Avatar.CORES[Net.people[id].cor], 12, 0, 0), 2))
		row.add_child(dot)
		var line: String = Net.people[id].nome
		if id == multiplayer.get_unique_id():
			line += ", você"
		elif id == 1:
			line += ", dono da sala"
		row.add_child(Ui.label(line, 22, Ui.INK, 700))
		_room.add_child(row)
	if Net.people.size() == 1:
		_room.add_child(Ui.note("Ninguém entrou ainda. Pode voltar a cavar enquanto espera."))


## Campo de texto com o nome em cima.
func _field(what: String, value: String, most: int, apply: Callable) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.add_child(Ui.label(what, 22, Ui.INK, 700))
	var e := LineEdit.new()
	e.text = value
	e.max_length = most
	e.custom_minimum_size.y = 48
	e.text_changed.connect(apply)
	group.add_child(e)
	return group
