class_name Shop
extends Control
## Tela de melhorias: o corte do buraco à esquerda e a árvore à direita. Pausa o jogo.

const INDENT := 14
const SPOON := {"ramo": "ferramentas", "nome": "Colher", "efeito": "A que veio da gaveta. Lenta, mas nunca abandonou você", "custo": 0}   # não é melhoria: você já nasce com ela

var terrain: Terrain
var ladder: Ladder

var _money := Ui.label("", 40, Ui.INK, 800)
var _crowd := Ui.label("", 22, Ui.SOFT, 600)   # por que está mais caro com amigos
var _section := Section.new()
var _dug := Ui.label("", 24, Ui.INK, 700)
var _cards := {}
var _columns: Array[Control] = []
var _pages := {}           # página -> [botão, colunas]
var _detail := HBoxContainer.new()
var _focus := ""
var _opened := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()
	var paper := ColorRect.new()
	paper.color = Color("efdfbd")
	paper.set_anchors_preset(PRESET_FULL_RECT)
	add_child(paper)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 64)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	add_child(margin)
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 48)
	margin.add_child(page)

	var hole := VBoxContainer.new()
	hole.custom_minimum_size.x = 280
	hole.add_theme_constant_override("separation", 16)
	page.add_child(hole)
	hole.add_child(Ui.label("Seu buraco", 40, Ui.INK, 800))
	hole.add_child(_dug)
	_section.size_flags_vertical = SIZE_EXPAND_FILL
	hole.add_child(_section)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 32)
	page.add_child(right)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 32)
	right.add_child(head)
	var title := Ui.label("Melhorias", 40, Ui.INK, 800)
	head.add_child(title)
	var tabs := HBoxContainer.new()
	tabs.size_flags_horizontal = SIZE_EXPAND_FILL
	tabs.size_flags_vertical = SIZE_SHRINK_CENTER
	head.add_child(tabs)
	_crowd.size_flags_vertical = SIZE_SHRINK_CENTER
	head.add_child(_crowd)
	head.add_child(_money)
	var close := Ui.button("Voltar ao buraco", close_shop)
	close.size_flags_vertical = SIZE_SHRINK_CENTER
	head.add_child(close)

	for page_name: String in Balance.PAGINAS:
		var tab := Ui.button(page_name, func() -> void:
			_turn_to(page_name)
			_refresh())
		tabs.add_child(tab)
		var columns := HBoxContainer.new()
		columns.add_theme_constant_override("separation", 24)
		columns.size_flags_vertical = SIZE_EXPAND_FILL
		right.add_child(columns)
		_pages[page_name] = [tab, columns]
		for branch: String in Balance.PAGINAS[page_name]:
			var col := VBoxContainer.new()
			col.size_flags_horizontal = SIZE_EXPAND_FILL
			col.add_theme_constant_override("separation", 12)
			col.add_child(Ui.label(Balance.RAMOS[branch], 26, Ui.INK, 800))
			if branch == "ferramentas":
				_add_node(col, "colher", 0)
			for id: String in Balance.MELHORIAS:
				if Balance.MELHORIAS[id].ramo == branch and _parent(id) == "":
					_add_node(col, id, 0)
			col.draw.connect(_draw_links.bind(col, branch))
			columns.add_child(col)
			_columns.append(col)

	var foot := PanelContainer.new()
	foot.custom_minimum_size.y = 120
	foot.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Ui.PAPER, 12, 24, 16), 3))
	foot.add_child(_detail)
	_detail.add_theme_constant_override("separation", 32)
	right.add_child(foot)
	Game.changed.connect(func() -> void:
		if visible:
			_refresh())


func open_shop() -> void:
	_opened = Time.get_ticks_msec()
	_section.show_hole(terrain, ladder.bottom)
	_dug.text = "%s de fundo" % Game.metros(terrain.deepest)
	show()
	_refresh()
	var first := Game.next_offer()
	if first == "":
		first = "pa"
	_turn_to(_page_of(first))
	(_cards[first] as Button).grab_focus()
	Game.halt(true)


## A exigência dela, se está na mesma coluna; "" se vem de outra.
func _parent(id: String) -> String:
	if id == "colher":
		return ""
	var need: String = Balance.MELHORIAS[id].get("requer", "")
	return need if need != "" and Balance.MELHORIAS[need].ramo == Balance.MELHORIAS[id].ramo else ""


func _page_of(id: String) -> String:
	for n: String in Balance.PAGINAS:
		if Balance.MELHORIAS[id].ramo in Balance.PAGINAS[n]:
			return n
	return ""


func _turn_to(page_name: String) -> void:
	for n: String in _pages:
		var tab: Button = _pages[n][0]
		_pages[n][1].visible = n == page_name
		if n == page_name:
			Ui.primary(tab)
		else:
			for s: String in ["normal", "hover", "pressed"]:
				tab.remove_theme_stylebox_override(s)


func close_shop() -> void:
	hide()
	Game.halt(false)


func _add_node(col: Control, id: String, depth: int) -> void:
	var holder := MarginContainer.new()
	holder.add_theme_constant_override("margin_left", depth * INDENT)
	var card := Button.new()
	card.custom_minimum_size.y = 80
	card.pressed.connect(_press.bind(id))
	card.focus_entered.connect(_show.bind(id))
	card.mouse_entered.connect(func() -> void:
		if Time.get_ticks_msec() - _opened > 250:   # o cursor já nasce sobre um cartão ao abrir
			card.grab_focus())
	holder.add_child(card)
	col.add_child(holder)
	_cards[id] = card
	for other: String in Balance.MELHORIAS:
		if _parent(other) == id:
			_add_node(col, other, depth + 1)


## Liga cada melhoria à que ela exige.
func _draw_links(col: Control, branch: String) -> void:
	for id: String in _cards:
		var need := _parent(id)
		if need == "" or Balance.MELHORIAS[id].ramo != branch:
			continue
		var origin := col.global_position
		var from: Rect2 = _cards[need].get_global_rect()
		var to: Rect2 = _cards[id].get_global_rect()
		var x := from.position.x + INDENT / 2.0 - origin.x
		var y := to.get_center().y - origin.y
		var color := Ui.INK if Game.owned.has(need) else Color(Ui.INK, 0.3)
		col.draw_line(Vector2(x, from.end.y - origin.y), Vector2(x, y), color, 3.0)
		col.draw_line(Vector2(x, y), Vector2(to.position.x - origin.x, y), color, 3.0)


func _refresh() -> void:
	_money.text = Game.reais(Game.money)
	_crowd.text = Game.surcharge_text()
	for id: String in _cards:
		_fill_card(id)
	for c in _columns:
		c.queue_redraw()
	if _focus != "":
		_show(_focus)


## Ferramenta que já é sua: o cartão serve para trocar por ela.
func _is_mine(id: String) -> bool:
	return id == "colher" or Balance.FERRAMENTAS.has(id) and Game.owned.has(id)


func _info(id: String) -> Dictionary:
	return SPOON if id == "colher" else Balance.MELHORIAS[id]


func _fill_card(id: String) -> void:
	var card: Button = _cards[id]
	Ui.clear(card)
	var why := "tem" if id == "colher" else Game.why_not(id)
	var info := _info(id)
	var back := Color(Ui.PAPER, 1.0)
	var ink := Ui.INK
	match why:
		"": back = Ui.ACTION
		"tem":
			back = Color("5a4030")
			ink = Color(Ui.PAPER, 1.0)
		"requer":
			back = Color("e4d1a8")
			ink = Ui.SOFT
	if _is_mine(id) and Game.tool == id:
		back = Color("8fdcc4")
		ink = Ui.INK
	var line_px := 0 if why == "requer" else 3   # o que está bloqueado fica sem contorno, em segundo plano
	for s: String in ["normal", "hover"]:
		card.add_theme_stylebox_override(s, Ui.inked(Ui.box(back, 12, 16, 8), line_px))
	var ring := Ui.inked(Ui.box(Color.TRANSPARENT, 18, 16, 8), 5)   # por fora do cartão, com um vão: aparece até nos escuros
	ring.draw_center = false
	ring.set_expand_margin_all(9)
	card.add_theme_stylebox_override("focus", ring)
	card.add_theme_stylebox_override("pressed", Ui.inked(Ui.box(back.darkened(0.1), 12, 16, 8), line_px))
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	col.offset_left = 16
	col.offset_right = -16
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(col)
	col.add_child(Ui.label(info.nome, 22, ink, 700))
	var line: String = "" if id == "colher" else Game.reais(Game.price(id))
	match why:
		"tem": line = ("Na sua mão" if Game.tool == id else "Usar") if _is_mine(id) else "Comprada"
		"requer": line = "Bloqueada"
	col.add_child(Ui.label(line, 20, ink, 500))


func _show(id: String) -> void:
	_focus = id
	Ui.clear(_detail)
	var info := _info(id)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_child(Ui.label(info.nome, 28, Ui.INK, 800))
	text.add_child(Ui.label(info.efeito, 22, Ui.SOFT))
	_detail.add_child(text)
	if _is_mine(id):
		if Game.tool == id:
			_note("Já está na sua mão")
		else:
			var row := HBoxContainer.new()
			row.size_flags_vertical = SIZE_SHRINK_CENTER
			row.add_child(Ui.key("Clique"))
			row.add_child(Ui.label("Usar esta ferramenta", 24, Ui.INK, 700))
			_detail.add_child(row)
		return
	match Game.why_not(id):
		"":
			var row := HBoxContainer.new()
			row.size_flags_vertical = SIZE_SHRINK_CENTER
			row.add_child(Ui.key("Clique"))
			row.add_child(Ui.label("Comprar por %s" % Game.reais(Game.price(id)), 24, Ui.INK, 700))
			_detail.add_child(row)
		"requer":
			_note("Compre antes: %s" % (Balance.MELHORIAS[info.requer].nome as String).to_lower())
		"caro":
			_note("Faltam %s" % Game.reais(Game.price(id) - Game.money))


func _note(text: String) -> void:
	var l := Ui.label(text, 24, Ui.INK, 700)
	l.size_flags_vertical = SIZE_SHRINK_CENTER
	_detail.add_child(l)


func _press(id: String) -> void:
	if _is_mine(id):
		if Game.tool != id:
			Game.pick_tool(id)
			Sfx.play("clique", 0.5)
		return
	if Game.buy(id):
		Sfx.play("compra", 0.6)
	else:
		Sfx.play("pedra", 0.2)
