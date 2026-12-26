class_name Hud
extends CanvasLayer

const COIN_LINES := [
	"Quase! A moeda caiu mais um pouco",
	"Ela escorregou de novo. Coincidência",
	"Isso já é pessoal",
	"A moeda vale um real. A pá custou oitenta",
	"Desistir agora seria admitir",
	"Está logo ali. Sempre está logo ali",
	"Dá para ouvir ela rindo. Ou é o eco",
	"Tecnicamente, você está mais perto",
	"Quem cava, acha. Acha outra coisa",
	"Um geólogo cobraria para ver isso",
	"A moeda já rodou mais que muito carro",
	"Ela caiu numa caverna. Claro que caiu",
	"Os cogumelos viram para onde ela foi",
	"Já dá para pagar aluguel aqui embaixo",
	"Alguém varreu este chão. Não pergunte",
	"A moeda entrou na cidade sem pagar pedágio",
	"Aqui ela talvez valha dois reais",
	"O troco disso tudo seria uma moeda",
	"Falta pouco. Desta vez é sério",
]

var player: Player
var finds: Finds
var shop: Shop

var _root := Control.new()
var _money := Ui.label("", 34, Ui.INK, 800)
var _depth := Ui.label("", 22, Ui.SOFT, 600)
var _goal := Ui.label("", 26, Ui.INK, 800)
var _next := Ui.label("", 20, Ui.SOFT, 500)
var _bag := ProgressBar.new()
var _bag_text := Ui.label("", 22, Ui.INK, 700)
var _bag_value := Ui.label("", 20, Ui.SOFT, 500)
var _prompt := PanelContainer.new()
var _prompt_row := HBoxContainer.new()
var _prompt_shown := []
var _say := PanelContainer.new()
var _say_text := Ui.label("", 24, Ui.INK, 600)
var _say_tween: Tween
var _card := PanelContainer.new()       # fala de alguém ou descoberta
var _card_who := Ui.label("", 22, Ui.INK, 800)
var _card_text := Ui.label("", 26, Ui.INK, 600)
var _card_tween: Tween
var _reticle := Control.new()
var _pause: Control
var _ending: Control
var _ending_rows := GridContainer.new()
var _keep: Button
var _resume := Button.new()
var _wipe := Button.new()
var _wipe_sure := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = Ui.theme()
	add_child(_root)
	_reticle.set_anchors_preset(Control.PRESET_CENTER)
	_reticle.draw.connect(_draw_reticle)
	_root.add_child(_reticle)

	_corner(Control.PRESET_TOP_LEFT, [_goal, _next])
	_corner(Control.PRESET_TOP_RIGHT, [_money, _depth])
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bag.show_percentage = false
	_bag.custom_minimum_size = Vector2(260, 20)
	var top := HBoxContainer.new()
	_bag_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_bag_text)
	top.add_child(_bag_value)
	_corner(Control.PRESET_BOTTOM_LEFT, [top, _bag])

	var middle := VBoxContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 32)
	middle.grow_horizontal = Control.GROW_DIRECTION_BOTH
	middle.grow_vertical = Control.GROW_DIRECTION_BEGIN
	middle.add_theme_constant_override("separation", 12)
	_root.add_child(middle)
	for p: PanelContainer in [_say, _prompt]:
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		middle.add_child(p)
	_say.add_child(_say_text)
	_prompt.add_child(_prompt_row)
	_prompt.hide()

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var tag := PanelContainer.new()
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tag.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color("8fdcc4"), 10, 12, 0), 3))
	tag.add_child(_card_who)
	_card_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(tag)
	col.add_child(_card_text)
	_card.add_child(col)
	_root.add_child(_card)
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 32)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.hide()

	_root.add_child(shop)
	_build_pause()
	_build_ending()
	Game.shop_opened.connect(shop.open_shop)
	Game.changed.connect(_refresh)
	Game.bought.connect(_on_bought)
	Game.sold.connect(func(_v: float, _kg: float) -> void: _pop(_money))
	Game.sold.connect(func(v: float, kg: float) -> void: say("Vendeu %s kg por %s. Tem gente para tudo" % [Game.milhar(kg), Game.reais(v)], 4.0))
	player.said.connect(say)
	finds.coin_fell.connect(func(_d: float) -> void: say(COIN_LINES[(Game.coin_step - 1) % COIN_LINES.size()], 4.0))
	finds.discovered.connect(func(i: int) -> void:
		tell("Descoberta %d de %d: %s" % [Game.found.size(), Texts.ACHADOS.size(), Texts.ACHADOS[i].nome], Texts.ACHADOS[i].fala))
	_refresh()
	if Game.played < 5.0:
		say("Sua moeda caiu no buraquinho. Segure o botão esquerdo para cavar")
	else:
		say("O buraco esperou por você", 4.0)


func _corner(preset: Control.LayoutPreset, content: Array) -> PanelContainer:
	var p := PanelContainer.new()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	p.add_child(col)
	for c: Control in content:
		col.add_child(c)
	_root.add_child(p)
	p.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 32)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN if preset == Control.PRESET_TOP_RIGHT else Control.GROW_DIRECTION_END
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN if preset == Control.PRESET_BOTTOM_LEFT else Control.GROW_DIRECTION_END
	return p


## Tela que cobre o jogo: devolve [tela, coluna do cartão].
func _build_screen(heading: String) -> Array:
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.hide()
	_root.add_child(screen)
	var shade := ColorRect.new()
	shade.color = Color(0.09, 0.06, 0.03, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.sticker(Ui.PAPER, 20, 32, 32))
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 440
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var title := Ui.label(heading, 40, Ui.INK, 800)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	return [screen, col]


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	return b


## Nome com o valor em cima da barra; vale na hora, sem confirmar.
func _slider(col: Control, low: float, high: float, step: float, value: float, text: Callable, apply: Callable) -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 0)
	var l := Ui.label(text.call(value), 22, Ui.INK, 700)
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = step
	s.value = value
	s.custom_minimum_size.y = 44
	s.value_changed.connect(func(v: float) -> void:
		apply.call(v)
		l.text = text.call(v))
	group.add_child(l)
	group.add_child(s)
	col.add_child(group)


func _build_pause() -> void:
	var made := _build_screen("Jogo pausado")
	_pause = made[0]
	var col: VBoxContainer = made[1]
	_resume.text = "Continuar"
	_resume.pressed.connect(set_paused.bind(false))
	col.add_child(Ui.primary(_resume))
	_slider(col, 0.0, 1.0, 0.05, Game.volume, func(v: float) -> String: return "Volume: %d%%" % roundi(v * 100.0), func(v: float) -> void:
		Game.volume = v
		AudioServer.set_bus_volume_linear(0, v)
		Sfx.play("moeda", 0.3))
	_slider(col, 0.2, 3.0, 0.1, Game.mouse, func(v: float) -> String: return "Sensibilidade do mouse: %d%%" % roundi(v * 100.0), func(v: float) -> void: Game.mouse = v)
	_slider(col, 70.0, 100.0, 1.0, Game.fov, func(v: float) -> String: return "Campo de visão: %d graus" % roundi(v), func(v: float) -> void:
		Game.fov = v
		player.camera.fov = v)
	var shake := CheckButton.new()
	var name_shake := func() -> void: shake.text = "Tremor da câmera: %s" % ("ligado" if Game.shake else "desligado")
	name_shake.call()
	shake.button_pressed = Game.shake
	shake.toggled.connect(func(on: bool) -> void:
		Game.shake = on
		name_shake.call())
	col.add_child(shake)
	col.add_child(_button("Salvar e sair", Game.quit))
	_wipe.pressed.connect(_restart)
	_wipe.add_theme_stylebox_override("normal", Ui.box(Color.TRANSPARENT, 12, 24, 8))   # apaga tudo: fica discreto
	col.add_child(_wipe)


func _build_ending() -> void:
	var made := _build_screen("Sua moeda caiu no magma")
	_ending = made[0]
	var col: VBoxContainer = made[1]
	var next := Ui.label("Próxima camada: magma. Em breve", 24, Ui.INK, 700)
	next.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(next)
	_ending_rows.columns = 2
	_ending_rows.add_theme_constant_override("h_separation", 24)
	_ending_rows.add_theme_constant_override("v_separation", 8)
	col.add_child(_ending_rows)
	_keep = _button("Continuar cavando", _close_ending)
	col.add_child(Ui.primary(_keep))
	col.add_child(_button("Salvar e sair", Game.quit))


## O balanço da história, em números que ninguém pediu.
func show_ending() -> void:
	shop.close_shop()
	Ui.clear(_ending_rows)
	for r: Array in [["Tempo de jogo", "%d min" % maxi(roundi(Game.played / 60.0), 1)], ["Fundo do buraco", Game.metros(player.terrain.deepest)], ["Terra vendida", "%s toneladas" % Game.milhar(Game.sold_kg / 1000.0)],
			["Gasto em melhorias", Game.reais(Game.spent())], ["Valor da moeda", Game.reais(1.0)]]:
		var name_label := Ui.label(r[0], 22, Ui.SOFT, 600)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_ending_rows.add_child(name_label)
		var value := Ui.label(r[1], 22, Ui.INK, 800)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_ending_rows.add_child(value)
	Game.save()
	get_tree().paused = true
	_ending.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_keep.grab_focus()


func _close_ending() -> void:
	_ending.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	say("A moeda se foi. O buraco continua seu", 5.0)


## Pede um segundo clique: apaga o buraco inteiro.
func _restart() -> void:
	if not _wipe_sure:
		_wipe_sure = true
		_wipe.text = "Clique de novo para apagar tudo"
		return
	Game.world = Callable()
	Game.erase_save()
	Game.save_config()
	get_tree().paused = false
	get_tree().reload_current_scene()


func set_paused(on: bool) -> void:
	_wipe_sure = false
	_wipe.text = "Começar de novo"
	if on:
		Game.save()
	else:
		Game.save_config()
	get_tree().paused = on
	_pause.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		_resume.grab_focus()


## Antes dos botões, que usariam Tab para trocar o foco.
func _input(event: InputEvent) -> void:
	if shop.visible and (event.is_action_pressed("pause") or event.is_action_pressed("shop")):
		shop.close_shop()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _ending.visible:
		if event.is_action_pressed("pause"):
			_close_ending()
	elif event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)
	elif event.is_action_pressed("shop") and not get_tree().paused and not player.watch:
		shop.open_shop()


func _process(_delta: float) -> void:
	_reticle.queue_redraw()
	var under := maxf(-player.position.y, 0.0)
	_depth.text = "%s, %s" % [Game.metros(under), Balance.CAMADAS[layer_at(under)].nome] if under > 0.3 else "No quintal"
	var state := []
	if player.rescue > 0.0:
		state = ["R", "Segure para voltar ao quintal, %d%%" % int(player.rescue * 100.0), true]
	elif player.machines.building != "":
		var m := player.machines
		state = ["Clique", "Colocar %s. B troca ou cancela" % (Balance.MELHORIAS[m.building].nome as String).to_lower(), true] if m.hint == "" else ["B", m.hint, false]
	elif player.near:
		state = ["E"] + player.near.prompt()
	elif player.ladder.touches(player.position) and (Game.is_full() or player._climbing):
		state = ["Espaço", "Subir pela escada", true]
	elif Game.is_full() and under > 1.0:
		state = ["R", "Segure para voltar ao quintal e perder parte da carga", true]
	if state == _prompt_shown:
		return
	_prompt_shown = state
	_prompt.visible = not state.is_empty()
	if state.is_empty():
		return
	Ui.clear(_prompt_row)
	if state[2]:
		_prompt_row.add_child(Ui.key(state[0]))
	_prompt_row.add_child(Ui.label(state[1], 24, Ui.INK if state[2] else Ui.SOFT, 700))
	_prompt.reset_size()


static func layer_at(depth: float) -> int:
	var i := 0
	while i + 1 < Balance.CAMADAS.size() and depth >= Balance.CAMADAS[i + 1].de:
		i += 1
	return i


func _draw_reticle() -> void:
	var r := 4.0 if player.can_reach else 2.5
	_reticle.draw_circle(Vector2.ZERO, r + 2.0, Color(0.1, 0.06, 0.03, 0.7))
	_reticle.draw_circle(Vector2.ZERO, r, Color.WHITE if player.can_reach else Color(1, 1, 1, 0.6))


func _refresh() -> void:
	_money.text = Game.reais(Game.money)
	_goal.text = "Pegue a moeda, a %s" % Game.metros(finds.coin_depth()) if not finds.done else "Próxima camada: magma. Em breve"
	var offer := Game.next_offer()
	_next.visible = offer != ""
	if offer != "":
		var info: Dictionary = Balance.MELHORIAS[offer]
		if Game.money >= info.custo:
			_next.text = "Aperte Tab para comprar: %s" % info.nome.to_lower()
		else:
			_next.text = "Próxima compra: %s, %s" % [info.nome.to_lower(), Game.reais(info.custo)]
	_next.add_theme_color_override("font_color", Ui.INK if offer != "" and Game.money >= Balance.MELHORIAS[offer].custo else Ui.SOFT)
	_bag.max_value = Game.capacity()
	_bag.value = Game.load_kg()
	_bag_text.text = "Mochila cheia" if Game.is_full() else "%s de %s kg" % [Game.milhar(Game.load_kg()), Game.milhar(Game.capacity())]
	_bag_value.text = Game.reais(Game.load_value())


## Um pulo rápido para o olho achar o que mudou.
func _pop(c: Control) -> void:
	c.pivot_offset = Vector2(c.size.x, c.size.y / 2.0)
	c.scale = Vector2.ONE * 1.3
	create_tween().tween_property(c, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_bought(id: String) -> void:
	var info: Dictionary = Balance.MELHORIAS[id]
	if id in Machines.ORDER:
		say("%s: aperte B para colocar" % info.nome, 8.0)
	elif Balance.FERRAMENTAS.has(id):
		say("%s na mão. Troque de ferramenta com 1 a 4" % info.nome, 5.0)
	else:
		say(info.efeito, 5.0)


func say(text: String, seconds := 0.0) -> void:
	if _say_tween:
		_say_tween.kill()
	_say_text.text = text
	_say.reset_size()
	_say.show()
	_say.modulate.a = 1.0
	if seconds > 0.0:
		_say_tween = create_tween()
		_say_tween.tween_interval(seconds)
		_say_tween.tween_property(_say, "modulate:a", 0.0, 0.4)
		_say_tween.tween_callback(_say.hide)


## Alguém fala, ou uma descoberta se apresenta: no alto, sem cobrir a mira nem o que E faz.
func tell(who: String, text: String) -> void:
	if _card_tween:
		_card_tween.kill()
	_card_who.text = who
	_card_text.text = text
	_card.reset_size()
	_card.show()
	_card.modulate.a = 1.0
	_card.pivot_offset = _card.size / 2.0
	_card.scale = Vector2.ONE * 0.85
	_card_tween = create_tween()
	_card_tween.tween_property(_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_card_tween.tween_interval(3.0 + text.length() * 0.05)
	_card_tween.tween_property(_card, "modulate:a", 0.0, 0.4)
	_card_tween.tween_callback(_card.hide)
