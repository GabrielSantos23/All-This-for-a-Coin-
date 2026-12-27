class_name Refill
extends Control
## Tapar o buraco e começar outro. Não tem volta: a tela diz o que se perde, o que fica e pede um bônus antes de liberar o botão.

var _choice := ""
var _cards := {}             # bônus -> botão
var _go: Button
var _stay: Button
var _now: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	var made := Ui.screen(self, "Tapar o buraco", 1000)
	made[0].show()
	var col: VBoxContainer = made[1]
	_now = Ui.label("", 24, Ui.INK, 700)
	_now.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_now)
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 32)
	col.add_child(sides)
	for part: Array in [["Você perde", "Dinheiro, ferramentas, mochila, máquinas e tudo que está no buraco"], ["Você mantém", "Casa, móveis, enfeites, lembranças, descobertas e conquistas"]]:
		var side := VBoxContainer.new()
		side.size_flags_horizontal = SIZE_EXPAND_FILL
		side.add_theme_constant_override("separation", 4)
		side.add_child(Ui.label(part[0], 26, Ui.INK, 800))
		side.add_child(Ui.note(part[1], Ui.INK))
		sides.add_child(side)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	col.add_child(gap)
	col.add_child(Ui.label("Escolha um bônus para sempre", 26, Ui.INK, 800))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	col.add_child(row)
	for id: String in Balance.HERANCA:
		var b := Ui.button("", _choose.bind(id))
		b.custom_minimum_size.y = 112
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(b)
		_cards[id] = b
	_go = Ui.button("Tapar o buraco", func() -> void: Net.refill(_choice))
	col.add_child(_go)
	_stay = Ui.button("Ficar com este buraco", close)
	col.add_child(_stay)
	var last := Ui.label("Não dá para desfazer.", 20, Ui.SOFT, 600)
	last.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(last)
	col.move_child(last, _go.get_index())


func open() -> void:
	_now.text = "Você enche tudo de terra e abre o buraco número %d, com outro terreno" % (Game.hole() + 1)
	_choose("")
	show()
	Game.halt(true)
	_stay.grab_focus()   # Enter sem querer não apaga nada


func close() -> void:
	hide()
	Game.halt(false)


func _choose(id: String) -> void:
	_choice = id
	for k: String in _cards:
		var info: Dictionary = Balance.HERANCA[k]
		var have: int = Game.legacy.get(k, 0)
		_cards[k].text = "%s\n%s%s" % [info.nome, info.efeito, "\nVocê já tem %d" % have if have else ""]
		if k == id:
			Ui.primary(_cards[k])
		else:
			for s: String in ["normal", "hover", "pressed"]:
				_cards[k].remove_theme_stylebox_override(s)
	_go.disabled = id == ""
	_go.text = "Escolha um bônus primeiro" if id == "" else "Tapar o buraco e ganhar %s" % (Balance.HERANCA[id].nome as String).to_lower()
