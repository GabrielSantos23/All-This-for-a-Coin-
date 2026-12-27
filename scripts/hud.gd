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
	"A moeda patinou no gelo com muita elegância",
	"Ela já fez amizade com o mamute",
	"Um sapo engoliu a moeda. E devolveu",
	"Ela quicou num cogumelo e foi embora",
	"Alguém varreu este chão. Não pergunte",
	"A moeda entrou na cidade sem pagar pedágio",
	"Aqui ela talvez valha dois reais",
	"O troco disso tudo seria uma moeda",
	"Falta pouco. Desta vez é sério",
]

var player: Player
var finds: Finds
var shop: Shop
var events: Events
var crew: Crew
var board: Board

var _root := Control.new()
var _money := Ui.label("", 34, Ui.INK, 800)
var _depth := Ui.label("", 22, Ui.SOFT, 600)
var _goal := Ui.label("", 26, Ui.INK, 800)
var _next := Ui.label("", 20, Ui.SOFT, 500)
var _status := Ui.label("", 20, Ui.INK, 700)   # evento, corrida e encomendas
var _goal_panel: PanelContainer
var _water := ColorRect.new()            # a cabeça debaixo d'água, ou no gás
var _dark := ColorRect.new()             # piscada ao passar pela porta de casa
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
var menu := Menu.new()
var talk := Talk.new()
var stall := Stall.new()
var catalog := Stall.new()
var refill := Refill.new()
var wheel := Wheel.new()
var _bag_panel: PanelContainer
var _bag_calm := Ui.sticker(Ui.PAPER, 16, 24, 16)
var _bag_loud := Ui.sticker(Color("e8473a"), 16, 24, 16)
var _was_full := false
var _items := Ui.label("", 20, Ui.INK, 700)
var _deal := PanelContainer.new()       # já dá para comprar
var _deal_name := Ui.label("", 26, Ui.INK, 800)
var _deal_text := Ui.label("", 20, Ui.INK, 600)
var _deal_tween: Tween
var _deal_id := ""
var _told := {}                         # melhorias que já foram anunciadas
var _coffee := Control.new()
var _stain := 0.0                       # 1 = acabou de levar o café, 0 = limpo
var _fuel := ProgressBar.new()
var _fuel_text := Ui.label("", 22, Ui.INK, 700)
var _big := Ui.label("", 72, Color.WHITE, 800)      # recorde e embalo
var _big_tween: Tween
var _toast := PanelContainer.new()
var _toast_who := Ui.label("", 24, Ui.INK, 800)
var _toast_text := Ui.label("", 20, Ui.SOFT, 600)
var _waiting: Array[String] = []        # conquistas na fila
var _shown_money := 0.0
var _gain := 0.0
var _gain_in := 0.0
var _ending: Control
var _ending_rows := GridContainer.new()
var _keep: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = Ui.theme()
	add_child(_root)
	_reticle.set_anchors_preset(Control.PRESET_CENTER)
	_reticle.draw.connect(_draw_reticle)
	_root.add_child(_reticle)

	_goal_panel = _corner(Control.PRESET_TOP_LEFT, [_goal, _next, _status])
	for r: Array in [[_water, Color(0.1, 0.45, 0.65, 0.38)], [_dark, Color(Ui.INK, 0.0)]]:
		r[0].color = r[1]
		r[0].set_anchors_preset(Control.PRESET_FULL_RECT)
		r[0].mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(r[0])
		_root.move_child(r[0], 0)
	_water.hide()
	_corner(Control.PRESET_TOP_RIGHT, [_money, _depth])
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bag.show_percentage = false
	_bag.custom_minimum_size = Vector2(260, 20)
	var top := HBoxContainer.new()
	_bag_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_bag_text)
	top.add_child(_bag_value)
	_fuel.show_percentage = false
	_fuel.custom_minimum_size = Vector2(260, 20)
	_fuel.max_value = 1.0
	_bag_panel = _corner(Control.PRESET_BOTTOM_LEFT, [_items, _fuel_text, _fuel, top, _bag])
	_bag_panel.add_theme_stylebox_override("panel", _bag_calm)
	_coffee.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coffee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coffee.draw.connect(_draw_coffee)
	_root.add_child(_coffee)
	_root.move_child(_coffee, 0)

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

	_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_big.add_theme_constant_override("outline_size", 20)
	_big.add_theme_color_override("font_outline_color", Ui.INK)
	_big.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	_big.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_big.offset_top = 230
	_big.hide()
	_root.add_child(_big)
	var prize := HBoxContainer.new()
	prize.add_child(Ui.medal(true, 56))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.add_child(_toast_who)
	words.add_child(_toast_text)
	prize.add_child(words)
	_toast.add_child(prize)
	_root.add_child(_toast)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 32)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toast.hide()

	_build_deal()
	_root.add_child(shop)
	talk.player = player
	_root.add_child(talk)
	wheel.player = player
	_root.add_child(wheel)
	_root.add_child(stall)
	Game.stall_opened.connect(stall.open)
	catalog.home = true
	_root.add_child(catalog)
	_root.add_child(refill)
	menu.player = player
	menu.theme = _root.theme
	add_child(menu)   # fora de _root: na tela inicial só ele aparece
	_build_ending()
	Game.shop_opened.connect(shop.open_shop)
	Game.changed.connect(_refresh)
	Game.bought.connect(_on_bought)
	Game.sold.connect(func(_v: float, _kg: float) -> void:
		_pop(_money)
		_cheer())
	Feats.earned.connect(func(id: String) -> void:
		_waiting.append(id)
		if _waiting.size() == 1:
			_next_toast())
	Net.said.connect(say)
	player.warmed.connect(func(stage: int) -> void: _shout(["Embalo!", "Que embalo!", "Em chamas!"][stage - 1], 0.7, 48 + stage * 6))
	player.gained.connect(_on_gain)
	_shown_money = Game.money
	_money.text = Game.reais(Game.money)
	for id: String in Balance.MELHORIAS:   # o que já dava para comprar ao abrir não é novidade
		if Game.why_not(id) == "":
			_told[id] = true
	_was_full = Game.is_full()
	Game.sold.connect(func(v: float, kg: float) -> void: say("Vendeu %s kg por %s. Tem gente para tudo" % [Game.milhar(kg), Game.reais(v)], 4.0))
	player.said.connect(say)
	finds.coin_fell.connect(func(_d: float) -> void: say(COIN_LINES[(Game.coin_step - 1) % COIN_LINES.size()], 4.0))
	finds.discovered.connect(func(i: int) -> void:
		tell("Descoberta %d de %d: %s" % [Game.found.size(), Texts.ACHADOS.size(), Texts.ACHADOS[i].nome], Texts.ACHADOS[i].fala))
	_refresh()
	if not Game.title or Net.guest:
		_greet()


func show_title() -> void:
	_root.hide()
	menu.open("inicio")
	menu.begun.connect(func() -> void:
		_root.show()
		_greet())


func _greet() -> void:
	if Net.news != "":
		say(Net.news, 7.0)
		Net.news = ""
	elif Net.guest:
		say("Você entrou no buraco de %s. Segure T para acenar" % Net.people[1].nome, 6.0)
	elif Game.played < 5.0 and Game.hole() > 1:
		say("Buraco número %d. A moeda caiu nele também. Ela gostou de você" % Game.hole(), 7.0)
	elif Game.played < 5.0:
		say("Sua moeda caiu no buraquinho. Segure o botão esquerdo para cavar")
	else:
		say("O buraco esperou por você", 4.0)


## Placa mostarda do lado direito, embaixo do dinheiro.
func _build_deal() -> void:
	_deal.add_theme_stylebox_override("panel", Ui.sticker(Ui.ACTION, 16, 24, 16))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var tab := PanelContainer.new()
	tab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tab.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Ui.PAPER, 10, 12, 0), 3))
	tab.add_child(Ui.label("Tab", 24, Ui.INK, 800))
	row.add_child(tab)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.add_child(_deal_name)
	words.add_child(_deal_text)
	row.add_child(words)
	_deal.add_child(row)
	_root.add_child(_deal)
	_deal.hide()


## Avisa uma vez de cada melhoria que o dinheiro alcançou; de várias juntas, só a mais cara.
func _announce() -> void:
	var best := ""
	for id: String in Balance.MELHORIAS:
		if Balance.is_decor(id) or _told.has(id) or Game.why_not(id) != "":
			continue
		_told[id] = true
		if best == "" or Balance.MELHORIAS[id].custo > Balance.MELHORIAS[best].custo:
			best = id
	if _deal.visible and Game.why_not(_deal_id) != "":
		_deal.hide()
	if best == "" or shop.visible:
		return
	var info: Dictionary = Balance.MELHORIAS[best]
	_deal_id = best
	_deal_name.text = "Já dá para comprar: %s" % info.nome
	_deal_text.text = "Custa %s" % Game.reais(Game.price(best))
	if _deal_tween:
		_deal_tween.kill()
	_deal.reset_size()
	_deal.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 32)
	_deal.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_deal.offset_top += 124
	_deal.offset_bottom += 124
	_deal.show()
	_deal.modulate.a = 1.0
	_deal.pivot_offset = Vector2(_deal.size.x, _deal.size.y / 2.0)
	_deal.scale = Vector2.ONE * 0.5
	Sfx.play("oferta", 0.4)
	_deal_tween = create_tween()
	_deal_tween.tween_property(_deal, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_deal_tween.tween_interval(6.0)
	_deal_tween.tween_property(_deal, "modulate:a", 0.0, 0.4)
	_deal_tween.tween_callback(_deal.hide)


## O café do vizinho na sua cara: escorre e some sozinho.
func splash() -> void:
	_stain = 1.0
	player._shake = 1.0
	Sfx.play("molhado", 0.6)


func _draw_coffee() -> void:
	if _stain <= 0.0:
		return
	var size := _coffee.size
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var left := smoothstep(0.0, 0.3, _stain)   # some encolhendo: transparente, as manchas sobrepostas apareceriam
	var run := (1.0 - _stain) * size.y * 0.45
	var blobs: Array = []                      # [centro, raio]
	for i in 15:
		var side := Vector2.from_angle(i * TAU / 15.0 + rng.randf_range(-0.2, 0.2))   # em volta: no meio, você vê a cara dele
		var at := size / 2.0 + side * size * rng.randf_range(0.3, 0.5)
		var r := rng.randf_range(24.0, 74.0) * left
		blobs.append([at, r])
		for k in 5:
			blobs.append([at + Vector2.from_angle(k * TAU / 5.0 + rng.randf()) * r * rng.randf_range(0.7, 1.15), r * rng.randf_range(0.3, 0.55)])
		for k in 2:   # gotas que escorrem
			var x := at.x + rng.randf_range(-0.6, 0.6) * r
			var fall := run * rng.randf_range(0.3, 1.0)
			for d in 14:
				blobs.append([Vector2(x, at.y + fall * d / 13.0), r * (0.1 + 0.1 * float(d == 13))])
	for layer: Array in [[7.0, Ui.INK], [0.0, Color("7a4a26")]]:
		for b: Array in blobs:
			if b[1] > 0.5:
				_coffee.draw_circle(b[0], b[1] + layer[0], layer[1])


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


func _build_ending() -> void:
	var made := Ui.screen(_root, "Sua moeda caiu no magma", 440)
	_ending = made[0]
	var col: VBoxContainer = made[1]
	var next := Ui.label("Próxima camada: magma. Em breve", 24, Ui.INK, 700)
	next.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(next)
	_ending_rows.columns = 2
	_ending_rows.add_theme_constant_override("h_separation", 24)
	_ending_rows.add_theme_constant_override("v_separation", 8)
	col.add_child(_ending_rows)
	_keep = Ui.button("Continuar cavando", _close_ending)
	col.add_child(Ui.primary(_keep))
	if not Net.guest:
		col.add_child(Ui.button("Tapar o buraco e começar outro", func() -> void:
			_ending.hide()
			refill.open()))
	col.add_child(Ui.button("Sair do jogo" if Net.guest else "Salvar e sair", Game.quit))


## O balanço da história, em números que ninguém pediu.
func show_ending() -> void:
	shop.close_shop()
	stall.hide()
	catalog.hide()
	if talk.visible:
		talk.close()
	Ui.clear(_ending_rows)
	for r: Array in [["Tempo de jogo", "%d min" % maxi(roundi(Game.played / 60.0), 1)], ["Fundo do buraco", Game.metros(player.terrain.deepest)], ["Terra vendida", "%s toneladas" % Game.milhar(Game.sold_kg / 1000.0)],
			["Valor das melhorias", Game.reais(Game.spent())], ["Valor da moeda", Game.reais(1.0)]]:
		var name_label := Ui.label(r[0], 22, Ui.SOFT, 600)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_ending_rows.add_child(name_label)
		var value := Ui.label(r[1], 22, Ui.INK, 800)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_ending_rows.add_child(value)
	Game.save()
	Game.halt(true)
	_ending.show()
	_keep.grab_focus()


func _close_ending() -> void:
	_ending.hide()
	Game.halt(false)
	say("A moeda se foi. O buraco continua seu. Para começar outro, use o monte de terra do quintal", 8.0)


## Antes dos botões, que usariam Tab para trocar o foco.
func _input(event: InputEvent) -> void:
	for page: Control in [shop, stall, catalog, refill]:
		if page.visible and (event.is_action_pressed("pause") or event.is_action_pressed("shop")):
			page.call("close_shop" if page == shop else "close")
			get_viewport().set_input_as_handled()
			return


func _unhandled_input(event: InputEvent) -> void:
	if _ending.visible:
		if event.is_action_pressed("pause"):
			_close_ending()
	elif event.is_action_pressed("pause") and not player.watch:
		if menu.is_open():
			menu.back()
		else:
			menu.open()
	elif event.is_action_pressed("shop") and not Game.busy and not player.watch:
		shop.open_shop()


## Uma piscada escura: passou pela porta de casa.
func blink() -> void:
	_dark.color.a = 1.0
	create_tween().tween_property(_dark, "color:a", 0.0, 0.45)


## O que está acontecendo agora, embaixo do objetivo.
func _tell_status() -> void:
	var lines := PackedStringArray()
	for from: Node in [events, crew, board]:
		var line: String = from.status()
		if line != "":
			lines.append(line)
	var text := "\n".join(lines)
	if text == _status.text and _status.visible == (text != ""):
		return
	_status.text = text
	_status.visible = text != ""
	_goal_panel.reset_size()


func _process(delta: float) -> void:
	_tell_status()
	var under_water := player.camera.global_position.y < player.water
	_water.visible = under_water or player._sway > 0.0
	_water.color = Color(0.1, 0.45, 0.65, 0.38) if under_water else Color(0.45, 0.75, 0.15, 0.26 * player._sway)
	_reticle.visible = player.emote == "" and not wheel.visible
	_reticle.queue_redraw()
	if _stain > 0.0:
		_stain = maxf(_stain - delta / 5.0, 0.0)
		_coffee.queue_redraw()
	if _was_full:   # mochila cheia: o painel pulsa em vermelho até você vender
		_bag_loud.bg_color = Color("d63a2e").lerp(Color("ff7a4a"), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.007))
	if _shown_money != Game.money:   # os números correm até o valor novo
		_shown_money = lerpf(_shown_money, Game.money, 1.0 - exp(-7.0 * delta))
		if absf(_shown_money - Game.money) < maxf(Game.money * 0.001, 0.02):
			_shown_money = Game.money
		_money.text = Game.reais(_shown_money)
	var jet := Game.owned.has("jato")
	_fuel.visible = jet
	_fuel_text.visible = jet
	if jet:
		_fuel.value = Game.fuel / Game.tank()
		_fuel_text.text = "Gasolina: %s L" % ("%.1f" % Game.fuel).replace(".", ",") if Game.fuel > 0.0 else "Sem gasolina"
	if _bag_panel.size.y > _bag_panel.get_combined_minimum_size().y + 0.5:   # uma linha sumiu
		_bag_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 32)
	_gain_in -= delta
	if _gain > 0.0 and _gain_in <= 0.0:
		_float("+" + Game.reais(_gain), Color.WHITE, 26)
		_gain = 0.0
		_gain_in = 0.45
	var under := maxf(-player.position.y, 0.0)
	_depth.text = "%s, %s" % [Game.metros(under), Balance.CAMADAS[layer_at(under)].nome] if under > 0.3 else ("Em casa" if Home.inside(player.position) else "No quintal")
	var state := []
	if player.rescue > 0.0:
		state = ["R", "Segure para voltar ao quintal, %d%%" % int(player.rescue * 100.0), true]
	elif player.tow:
		state = ["Espaço", "Soltar a corda", true]
	elif player.emote != "":
		state = ["WASD", "Ande para parar", true]
	elif player.machines.building != "":
		var m := player.machines
		state = ["Clique", "Montar %s por %s. B troca ou cancela" % [(Balance.MELHORIAS[m.building].nome as String).to_lower(), Game.reais(Balance.OBRA[m.building])], true] if m.hint == "" else ["B", m.hint, false]
	elif player.near:
		state = ["E"] + player.near.prompt() + (player.near.extras() if player.near is Drill else [])
	elif player.can_fly() and Game.is_full() and under > 1.0 and not player.flying:
		state = ["Espaço", "Segure no ar para voar até a venda", true]
	elif player.ladder.touches(player.position) and (Game.is_full() or player._climbing):
		state = ["Espaço", "Subir pela escada", true]
	elif Game.is_full() and under > 1.0:
		state = ["R", "Segure para voltar ao quintal e perder parte da carga", true]
	elif _friend_below():
		state = ["C", "Segure para puxar %s" % Net.people[crew.below()].nome, true]
	if Game.is_full() and under > 1.0 and state and state[2] and player.rescue <= 0.0 and player.machines.building == "" and player.emote == "":
		state = state + [["Q", "Largar num saco"]]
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
	for more: Array in state.slice(3):
		_prompt_row.add_child(Ui.key(more[0]))
		_prompt_row.add_child(Ui.label(more[1], 24, Ui.INK, 700))
	_prompt.reset_size()


## Um amigo no buraco, com você parado mais acima: dá para puxar.
func _friend_below() -> bool:
	return Net.on and player.is_on_floor() and player.velocity.length() < 0.5 and crew.below() != 0


static func layer_at(depth: float) -> int:
	var i := 0
	while i + 1 < Balance.CAMADAS.size() and depth >= Balance.CAMADAS[i + 1].de:
		i += 1
	return i


func _draw_reticle() -> void:
	if player.aim in ["duro", "ocupado", "fora", "saco"]:   # não dá para cavar aqui: um X no lugar do ponto
		for pen: Array in [[9.0, Ui.INK], [5.0, Color("ff5a40")]]:
			_reticle.draw_line(Vector2(-10, -10), Vector2(10, 10), pen[1], pen[0], true)
			_reticle.draw_line(Vector2(10, -10), Vector2(-10, 10), pen[1], pen[0], true)
		return
	var r := 5.0 if player.can_reach else 2.5
	_reticle.draw_circle(Vector2.ZERO, r + 2.0, Color(0.1, 0.06, 0.03, 0.7))
	if player.warm > 0.02:   # o embalo enche um anel em volta da mira
		var hot := Ui.ACTION.lerp(Color("ff5a2a"), player.warm)
		_reticle.draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 40, Color(0.1, 0.06, 0.03, 0.45), 9.0, true)
		_reticle.draw_arc(Vector2.ZERO, 22.0, -PI / 2.0, -PI / 2.0 + TAU * player.warm, 40, hot, 5.0, true)
	if Game.fury > 0.0:
		_reticle.draw_arc(Vector2.ZERO, 32.0, -PI / 2.0, -PI / 2.0 + TAU * Game.fury / Balance.RECOMPENSA.furia, 48, Color("ff4a3a"), 5.0, true)
	_reticle.draw_circle(Vector2.ZERO, r, Color.WHITE if player.can_reach else Color(1, 1, 1, 0.6))


func _refresh() -> void:
	_goal.text = "Pegue a moeda, a %s" % Game.metros(finds.coin_depth()) if not finds.done else "Próxima camada: magma. Em breve"
	var offer := Game.next_offer()
	var plan: String = player.machines.unbuilt()
	var ready: bool = offer != "" and Game.money >= Game.price(offer) or plan != "" and Game.money >= Balance.OBRA[plan]
	_next.visible = offer != "" or plan != ""
	if plan != "":
		_next.text = "%s: %s, %s" % ["Aperte B para montar" if ready else "Falta montar", (Balance.MELHORIAS[plan].nome as String).to_lower(), Game.reais(Balance.OBRA[plan])]
	elif offer != "":
		var info: Dictionary = Balance.MELHORIAS[offer]
		if Game.money >= Game.price(offer):
			_next.text = "Aperte Tab para comprar: %s" % info.nome.to_lower()
		else:
			_next.text = "Próxima compra: %s, %s" % [info.nome.to_lower(), Game.reais(Game.price(offer))]
	_next.add_theme_color_override("font_color", Ui.INK if ready else Ui.SOFT)
	_announce()
	_mark_full(Game.is_full())
	var has := PackedStringArray()
	for i in Balance.USOS.size():
		var id: String = Balance.USOS.keys()[i]
		if Game.items.get(id, 0) > 0:
			has.append("%s  %s: %d" % [Balance.USOS[id].tecla, Balance.USOS[id].nome, Game.items[id]])
	_items.visible = not has.is_empty()
	_items.text = "\n".join(has)
	_bag.max_value = Game.capacity()
	_bag.value = Game.load_kg()
	_bag_text.text = "Mochila cheia!" if Game.is_full() else "%s de %s kg" % [Game.milhar(Game.load_kg()), Game.milhar(Game.capacity())]
	_bag_value.text = Game.reais(Game.load_value())


## Ao encher: aviso grande, som e o painel da mochila em vermelho enquanto durar.
func _mark_full(full: bool) -> void:
	if full == _was_full:
		return
	_was_full = full
	_bag_panel.add_theme_stylebox_override("panel", _bag_loud if full else _bag_calm)
	for l: Label in [_bag_text, _items, _fuel_text]:
		l.add_theme_color_override("font_color", Color.WHITE if full else Ui.INK)
	_bag_value.add_theme_color_override("font_color", Color.WHITE if full else Ui.SOFT)
	_bag.add_theme_stylebox_override("fill", Ui.inked(Ui.box(Ui.ACTION if full else Color("e07a3a"), 8, 0, 0), 3))
	_bag_text.add_theme_font_size_override("font_size", 28 if full else 22)
	if full:
		_bag_panel.pivot_offset = Vector2(0, _bag_panel.size.y)
		_bag_panel.scale = Vector2.ONE * 1.25
		create_tween().tween_property(_bag_panel, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_shout("Mochila cheia!", 1.2, 64)
		Sfx.play("cheia", 0.5)


## Um pulo rápido para o olho achar o que mudou.
func _pop(c: Control) -> void:
	c.pivot_offset = Vector2(c.size.x, c.size.y / 2.0)
	c.scale = Vector2.ONE * 1.3
	create_tween().tween_property(c, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Letras grandes no meio da tela, por pouco tempo.
func _shout(text: String, seconds: float, px := 72) -> void:
	if _big_tween:
		_big_tween.kill()
	_big.text = text
	_big.add_theme_font_size_override("font_size", px)
	_big.reset_size()
	_big.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	_big.offset_top += 230
	_big.offset_bottom += 230
	_big.show()
	_big.modulate.a = 1.0
	_big.pivot_offset = _big.size / 2.0
	_big.scale = Vector2.ONE * 0.6
	_big_tween = create_tween()
	_big_tween.tween_property(_big, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_big_tween.tween_interval(seconds)
	_big_tween.tween_property(_big, "modulate:a", 0.0, 0.35)
	_big_tween.tween_callback(_big.hide)


func _cheer() -> void:
	player.fx.confetti(player.camera.global_position - player.camera.global_basis.z * 1.8)


func celebrate_record(depth: float, value: float) -> void:
	_shout("%d metros!\n+%s" % [depth, Game.reais(value)], 1.6)
	Sfx.play("recorde", 0.5)
	_cheer()


func celebrate_chest(who: String, value: float, extra: String) -> void:
	_shout("+" + Game.reais(value), 1.8)
	var bonus: String = {"furia": "E deu fúria: cavar rende o dobro por %d segundos" % Balance.RECOMPENSA.furia, "gasolina": "E havia gasolina: tanque cheio", "": "Alguém guardou isso e esqueceu"}[extra]
	say(bonus if who == "" else "%s abriu um baú para a turma" % who, 5.0)


## Cada golpe mostra quanto rendeu; os muito rápidos se somam.
func _on_gain(value: float, lucky: bool) -> void:
	if lucky:
		_float("Golpe de sorte! +" + Game.reais(value + _gain), Color("ffd84a"), 34)
		_gain = 0.0
		_gain_in = 0.6
	else:
		_gain += value


func _float(text: String, color: Color, px: int) -> void:
	var l := Ui.label(text, px, color, 800)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Ui.INK)
	_reticle.add_child(l)
	l.position = Vector2(48 + randf_range(0, 16), -30)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", -120.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tw.tween_callback(l.queue_free)


func _next_toast() -> void:
	if _waiting.is_empty():
		_toast.hide()
		return
	var f: Dictionary = FeatList.TODAS[_waiting[0]]
	_toast_who.text = "Conquista: %s" % f.nome
	_toast_text.text = f.texto
	var hat: Variant = Avatar.PREMIO.find_key(_waiting[0])
	if hat:
		_toast_text.text += "\nChapéu novo: %s" % (Avatar.CHAPEUS[hat] as String).to_lower()
	_toast.reset_size()
	_toast.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 32)
	_toast.show()
	_toast.pivot_offset = _toast.size
	_toast.scale = Vector2.ONE * 0.6
	_toast.modulate.a = 1.0
	Sfx.play("conquista", 0.5)
	var tw := create_tween()
	tw.tween_property(_toast, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		_waiting.pop_front()
		_next_toast())


func _on_bought(id: String) -> void:
	_cheer()
	var info: Dictionary = Balance.MELHORIAS[id]
	if Balance.is_decor(id):
		say("%s: já está %s" % [info.nome, "no quintal" if info.ramo == "loja" else "na sala"], 4.0)
	elif id in Machines.ORDER:
		say("%s: aperte B para montar, por %s" % [info.nome, Game.reais(Balance.OBRA[id])], 8.0)
	elif Balance.FERRAMENTAS.has(id):
		say("%s na mão. Troque de ferramenta com 1 a 7" % info.nome, 5.0)
	elif id == "jato":
		say("Pule e segure Espaço no ar para voar. A bomba de gasolina fica no quintal", 9.0)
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
