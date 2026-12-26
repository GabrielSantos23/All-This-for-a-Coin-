class_name Ui
## Peças de interface no traço do jogo: papel creme, contorno de tinta marrom. Mostarda só para ação.

const PAPER := Color(1.0, 0.957, 0.855)
const INK := Color("2b1712")
const SOFT := Color("6b4a38")
const ACTION := Color("ffc02e")

static var _fonts := {}


static func font(weight: int) -> FontVariation:
	if not _fonts.has(weight):
		var f := FontVariation.new()
		f.base_font = load("res://assets/fonts/Baloo2.ttf")
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
		# A Baloo 2 reserva muito espaço acima e abaixo das letras.
		f.spacing_top = -4
		f.spacing_bottom = -4
		_fonts[weight] = f
	return _fonts[weight]


static func box(color: Color, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(radius)
	b.content_margin_left = pad_x
	b.content_margin_right = pad_x
	b.content_margin_top = pad_y
	b.content_margin_bottom = pad_y
	return b


## Contorno de tinta, como o dos objetos.
static func inked(b: StyleBoxFlat, width := 4) -> StyleBoxFlat:
	b.set_border_width_all(width)
	b.border_color = INK
	b.anti_aliasing_size = 1.0
	return b


## Placa que flutua sobre o jogo: contorno e uma sombra curta e dura.
static func sticker(color: Color, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var b := inked(box(color, radius, pad_x, pad_y))
	b.shadow_color = Color(INK, 0.55)
	b.shadow_size = 1
	b.shadow_offset = Vector2(0, 5)
	return b


static func label(text: String, px: int, color := INK, weight := 500) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_font_override("font", font(weight))
	l.add_theme_color_override("font_color", color)
	return l


static func theme() -> Theme:
	var th := Theme.new()
	th.default_font = font(500)
	th.set_stylebox("panel", "PanelContainer", sticker(PAPER, 16, 24, 16))
	th.set_constant("separation", "HBoxContainer", 12)
	th.set_constant("separation", "VBoxContainer", 4)
	th.set_stylebox("background", "ProgressBar", inked(box(Color("e9d3a8"), 8, 0, 0), 3))
	th.set_stylebox("fill", "ProgressBar", inked(box(Color("e07a3a"), 8, 0, 0), 3))
	for kind: String in ["Button", "CheckButton"]:
		th.set_font_size("font_size", kind, 22)
		th.set_font("font", kind, font(700))
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			th.set_color(c, kind, INK)
		# Só quem tem o foco se destaca, e o mouse leva o foco junto (point): nunca há dois itens acesos.
		for s: String in ["normal", "hover", "pressed", "hover_pressed"]:
			th.set_stylebox(s, kind, inked(box(Color("ffe9bd"), 12, 24, 8), 3))
		th.set_stylebox("focus", kind, lit(12, 24, 8))
	th.set_stylebox("normal", "LineEdit", inked(box(Color.WHITE, 12, 16, 8), 3))
	th.set_stylebox("focus", "LineEdit", inked(box(Color.TRANSPARENT, 12, 16, 8), 6))
	th.set_font_size("font_size", "LineEdit", 24)
	th.set_font("font", "LineEdit", font(700))
	th.set_color("font_color", "LineEdit", INK)
	th.set_color("caret_color", "LineEdit", INK)
	th.set_color("selection_color", "LineEdit", Color("ffdc93"))
	th.set_color("font_placeholder_color", "LineEdit", Color("8a6a55"))
	var groove := inked(box(Color("e9d3a8"), 8, 0, 0), 3)
	groove.content_margin_top = 8
	groove.content_margin_bottom = 8
	th.set_stylebox("slider", "HSlider", groove)
	var filled := inked(box(Color("e07a3a"), 8, 0, 0), 3)
	th.set_stylebox("grabber_area", "HSlider", filled)
	th.set_stylebox("grabber_area_highlight", "HSlider", filled)
	th.set_icon("grabber", "HSlider", _knob(ACTION, 3))
	th.set_icon("grabber_highlight", "HSlider", _knob(Color("ffe08a"), 6))
	return th


## Item escolhido: fundo de tinta e um aro mostarda por fora.
static func lit(radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var b := box(INK, radius, pad_x, pad_y)
	b.set_border_width_all(4)
	b.border_color = ACTION
	b.set_expand_margin_all(3)
	return b


## Passar o mouse escolhe, como as setas; o texto clareia sobre o fundo escuro.
static func point(b: BaseButton) -> void:
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			b.grab_focus())
	b.focus_entered.connect(func() -> void:
		Sfx.play("clique", 0.08, 1.5)
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(c, PAPER))
	b.focus_exited.connect(func() -> void:
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.remove_theme_color_override(c))


static func _knob(color: Color, ink: int) -> ImageTexture:
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><circle cx="16" cy="16" r="%.1f" fill="#%s" stroke="#%s" stroke-width="%d"/></svg>' % [16.0 - ink / 2.0, color.to_html(false), INK.to_html(false), ink])
	return ImageTexture.create_from_image(img)


static func primary(b: Button) -> Button:
	b.add_theme_stylebox_override("normal", inked(box(ACTION, 12, 24, 8), 3))
	for s: String in ["hover", "pressed"]:
		b.add_theme_stylebox_override(s, b.get_theme_stylebox("normal"))
	return b


## Ação que não deve chamar atenção.
static func quiet(b: Button) -> Button:
	for s: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(s, box(Color.TRANSPARENT, 12, 24, 8))
	return b


static func button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	point(b)
	return b


## Texto de apoio, que quebra linha na largura que tiver.
static func note(text: String, color := SOFT) -> Label:
	var l := label(text, 20, color, 500)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	return l


## Nome com o valor em cima da barra; vale na hora, sem confirmar.
static func slider(col: Control, low: float, high: float, step: float, value: float, text: Callable, apply: Callable) -> HSlider:
	var frame := PanelContainer.new()
	var plain := box(Color.TRANSPARENT, 12, 12, 4)
	frame.add_theme_stylebox_override("panel", plain)
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 0)
	frame.add_child(group)
	var l := label(text.call(value), 22, INK, 700)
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
	s.mouse_entered.connect(s.grab_focus)
	s.focus_entered.connect(func() -> void:
		frame.add_theme_stylebox_override("panel", lit(12, 12, 4))
		l.add_theme_color_override("font_color", PAPER))
	s.focus_exited.connect(func() -> void:
		frame.add_theme_stylebox_override("panel", plain)
		l.add_theme_color_override("font_color", INK))
	group.add_child(s)
	col.add_child(frame)
	return s


## Tela que cobre o jogo: devolve [tela, coluna do cartão]. O título é o primeiro da coluna.
static func screen(parent: Control, heading: String, width: float) -> Array:
	var cover := Control.new()
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.hide()
	parent.add_child(cover)
	var shade := ColorRect.new()
	shade.color = Color(0.09, 0.06, 0.03, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", sticker(PAPER, 20, 32, 32))
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = width
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var title := label(heading, 40, INK, 800)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	return [cover, col]


## Medalha de fita: dourada se já é sua, apagada se ainda falta.
static func medal(won: bool, px: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var u := px / 44.0
		var ink := INK if won else Color(INK, 0.35)
		for side: float in [-1.0, 1.0]:
			var ribbon := PackedVector2Array([Vector2(22 + side * 3, 24) * u, Vector2(22 + side * 14, 22) * u, Vector2(22 + side * 15, 43) * u, Vector2(22 + side * 9, 38) * u, Vector2(22 + side * 3, 43) * u])
			c.draw_colored_polygon(ribbon, Color("e8473a") if won else Color("cdb48a"))
			ribbon.append(ribbon[0])
			c.draw_polyline(ribbon, ink, 2.0 * u, true)
		c.draw_circle(Vector2(22, 17) * u, 16.0 * u, ink, true, -1.0, true)
		c.draw_circle(Vector2(22, 17) * u, 13.0 * u, ACTION if won else Color("dcc597"), true, -1.0, true)
		if won:
			var star := PackedVector2Array()
			for i in 10:
				star.append((Vector2(22, 17) + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (9.0 if i % 2 == 0 else 4.0)) * u)
			c.draw_colored_polygon(star, Color("fff4c4")))
	return c


static func key(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", inked(box(ACTION, 10, 12, 0), 3))
	p.add_child(label(text, 24, INK, 800))
	return p


static func clear(parent: Node) -> void:
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()
