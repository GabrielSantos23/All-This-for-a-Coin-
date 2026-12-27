class_name Talk
extends Control
## Conversa com o vizinho: a fala dele em cima, quatro tons de resposta embaixo. Só enfeite.

var player: Player
var _npc: Npc
var _line := Ui.label("", 26, Ui.INK, 700)
var _options := VBoxContainer.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	var panel := PanelContainer.new()
	add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 860
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	var tag := PanelContainer.new()
	tag.size_flags_horizontal = SIZE_SHRINK_BEGIN
	tag.add_theme_stylebox_override("panel", Ui.inked(Ui.box(Color("8fdcc4"), 10, 12, 0), 3))
	tag.add_child(Ui.label("Edemilson", 22, Ui.INK, 800))
	col.add_child(tag)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_line)
	_options.add_theme_constant_override("separation", 12)
	col.add_child(_options)
	panel.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM, PRESET_MODE_MINSIZE, 32)
	panel.grow_horizontal = GROW_DIRECTION_BOTH
	panel.grow_vertical = GROW_DIRECTION_BEGIN


func open(npc: Npc) -> void:
	_npc = npc
	npc.talking = true
	player.gaze = npc._head
	Game.halt(true, false)   # o jogo não para: ele precisa fazer careta
	show()
	_zoom(42.0)
	_ask()


func close() -> void:
	hide()
	_npc.talking = false
	player.gaze = null
	Game.halt(false)
	_zoom(Game.fov)


## Chega perto do rosto dele para a careta aparecer.
func _zoom(fov: float) -> void:
	create_tween().tween_property(player.camera, "fov", fov, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _ask() -> void:
	var t := _npc.ask()
	_line.text = t.fala
	var options: Array = []
	for i in t.respostas.size():
		options.append(["%d. %s: %s" % [i + 1, t.respostas[i][0], t.respostas[i][1]], _say.bind(i)])
	_offer(options)


func _say(i: int) -> void:
	_line.text = _npc.answer(i)
	_offer([["1. Continuar a conversa", _ask], ["2. Ir embora", close]])


func _offer(options: Array) -> void:
	Ui.clear(_options)
	for o: Array in options:
		var b := Ui.button(o[0], o[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_options.add_child(b)
	(_options.get_child(0) as Button).grab_focus()


## Antes dos botões e do menu: 1 a 4 escolhem, Esc vai embora.
func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.is_action("pause"):
		close()
	else:
		var i: int = event.physical_keycode - KEY_1
		if i < 0 or i >= _options.get_child_count():
			return
		(_options.get_child(i) as Button).pressed.emit()
	get_viewport().set_input_as_handled()
