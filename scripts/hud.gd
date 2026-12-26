class_name Hud
extends CanvasLayer

const COIN_LINES := [
	"Quase! A moeda caiu mais um pouco",
	"Ela escorregou de novo. Coincidência",
	"Isso já é pessoal",
	"A moeda custa um real. A pá custou quarenta",
	"Desistir agora seria admitir",
	"Está logo ali. Sempre está logo ali",
]

var player: Player
var finds: Finds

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
var _reticle := Control.new()
var _pause := Control.new()
var _resume := Button.new()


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
	_bag.custom_minimum_size = Vector2(260, 12)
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

	_build_pause()
	Game.changed.connect(_refresh)
	Game.bought.connect(_on_bought)
	Game.sold.connect(func(v: float, kg: float) -> void: say("Vendeu %d kg por %s. Tem gente para tudo" % [kg, Game.reais(v)], 4.0))
	player.said.connect(say)
	finds.coin_fell.connect(func(_d: float) -> void: say(COIN_LINES[(Game.coin_step - 1) % COIN_LINES.size()], 4.0))
	_refresh()
	say("Sua moeda caiu no buraquinho. Segure o botão esquerdo para cavar")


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


func _build_pause() -> void:
	_pause.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause.hide()
	_root.add_child(_pause)
	var shade := ColorRect.new()
	shade.color = Color(0.09, 0.06, 0.03, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.box(Color(Ui.PAPER, 1.0), 12, 32, 32))
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 360
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var title := Ui.label("Jogo pausado", 40, Ui.INK, 800)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	_resume.text = "Continuar"
	_resume.pressed.connect(set_paused.bind(false))
	col.add_child(Ui.primary(_resume))
	var shake := CheckButton.new()
	var name_shake := func() -> void: shake.text = "Tremor da câmera: %s" % ("ligado" if Game.shake else "desligado")
	name_shake.call()
	shake.button_pressed = Game.shake
	shake.toggled.connect(func(on: bool) -> void:
		Game.shake = on
		name_shake.call())
	col.add_child(shake)
	var quit := Button.new()
	quit.text = "Sair do jogo"
	quit.pressed.connect(Game.quit)
	col.add_child(quit)


func set_paused(on: bool) -> void:
	get_tree().paused = on
	_pause.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		_resume.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)


func _process(_delta: float) -> void:
	_reticle.queue_redraw()
	var under := maxf(-player.position.y, 0.0)
	_depth.text = "%s de profundidade" % Game.metros(under) if under > 0.3 else "No quintal"
	var state := []
	if player.rescue > 0.0:
		state = ["R", "Segure para voltar ao quintal, %d%%" % int(player.rescue * 100.0), true]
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


func _draw_reticle() -> void:
	var r := 4.0 if player.can_reach else 2.5
	_reticle.draw_circle(Vector2.ZERO, r + 2.0, Color(0.1, 0.06, 0.03, 0.7))
	_reticle.draw_circle(Vector2.ZERO, r, Color.WHITE if player.can_reach else Color(1, 1, 1, 0.6))


func _refresh() -> void:
	_money.text = Game.reais(Game.money)
	_goal.text = "Pegue a moeda, a %s" % Game.metros(finds.coin_depth())
	var offer := Game.next_offer()
	_next.visible = not offer.is_empty()
	if not offer.is_empty():
		_next.text = "Próxima compra: %s, %s" % [offer.nome.to_lower(), Game.reais(offer.custo)]
	_bag.max_value = Game.capacity()
	_bag.value = Game.load_kg()
	_bag_text.text = "Mochila cheia" if Game.is_full() else "%d de %d kg" % [Game.load_kg(), Game.capacity()]
	_bag_value.text = Game.reais(Game.load_value())


func _on_bought(id: String) -> void:
	for m: Dictionary in Balance.MELHORIAS:
		if m.id == id:
			say("Pá na mão! Troque com 1 e 2" if id == "pa" else m.efeito, 5.0)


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
