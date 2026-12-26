class_name Stall
extends Control
## Loja da banca: o que se usa no buraco e os enfeites do quintal.

var _col: VBoxContainer
var _money := Ui.label("", 30, Ui.INK, 800)
var _rows := {}              # id -> botão
var _note := Ui.label("", 20, Ui.SOFT, 600)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	var made := Ui.screen(self, "Loja da banca", 1080)
	made[0].show()
	_col = made[1]
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(_money)
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 32)
	_col.add_child(sides)
	var use := _side(sides, "Para usar no buraco")
	for id: String in Balance.USOS:
		_row(use, id, Balance.USOS[id])
	var yard := _side(sides, "Para enfeitar o quintal")
	for id: String in Balance.MELHORIAS:
		if Balance.MELHORIAS[id].ramo == "loja":
			_row(yard, id, Balance.MELHORIAS[id])
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(_note)
	_col.add_child(Ui.button("Voltar ao buraco", close))
	Game.changed.connect(func() -> void:
		if visible:
			_refresh())


func _side(parent: Control, heading: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 12)
	col.add_child(Ui.label(heading, 26, Ui.INK, 800))
	parent.add_child(col)
	return col


func _row(col: Control, id: String, info: Dictionary) -> void:
	var b := Ui.button("", _press.bind(id))
	b.custom_minimum_size.y = 72
	b.focus_entered.connect(func() -> void: _note.text = info.efeito)
	var line := HBoxContainer.new()
	line.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	line.offset_left = 20
	line.offset_right = -20
	line.mouse_filter = MOUSE_FILTER_IGNORE
	var title := Ui.label(info.nome, 22, Ui.INK, 700)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	line.add_child(title)
	line.add_child(Ui.label("", 20, Ui.INK, 700))
	b.add_child(line)
	for l: Label in line.get_children():   # o texto da linha clareia junto com o botão
		b.focus_entered.connect(l.add_theme_color_override.bind("font_color", Ui.PAPER))
		b.focus_exited.connect(l.add_theme_color_override.bind("font_color", Ui.INK))
	col.add_child(b)
	_rows[id] = b


func open() -> void:
	show()
	_refresh()
	(_rows.values()[0] as Button).grab_focus()
	Game.halt(true)


func close() -> void:
	hide()
	Game.halt(false)


func _refresh() -> void:
	_money.text = "Você tem %s" % Game.reais(Game.money)
	for id: String in _rows:
		var side: Label = _rows[id].get_child(0).get_child(1)
		if Balance.USOS.has(id):
			var n: int = Game.items.get(id, 0)
			var price := Game.reais(Balance.USOS[id].custo)
			side.text = "%s, tem %d" % [price, n] if n < Balance.USOS[id].leva else "Já leva %d" % n
		else:
			side.text = "No quintal" if Game.owned.has(id) else Game.reais(Balance.MELHORIAS[id].custo)


func _press(id: String) -> void:
	var why := ""
	if Balance.USOS.has(id):
		why = Game.buy_item(id)
		if why == "":
			_note.text = "Comprado. Aperte %d para usar" % (Balance.USOS.keys().find(id) + 5)
	else:
		why = Game.why_not(id)
		if why == "":
			Game.buy(id)
			_note.text = "Entregue no quintal"
	match why:
		"": Sfx.play("compra", 0.5)
		"caro":
			var cost: float = Balance.USOS[id].custo if Balance.USOS.has(id) else Balance.MELHORIAS[id].custo
			_note.text = "Faltam %s" % Game.reais(cost - Game.money)
		"cheio": _note.text = "Não cabe mais no bolso"
		"tem": _note.text = "Já está no quintal"
	if why != "":
		Sfx.play("pedra", 0.2)
