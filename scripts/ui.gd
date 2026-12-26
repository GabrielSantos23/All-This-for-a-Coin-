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
		th.set_stylebox("normal", kind, inked(box(Color("ffe9bd"), 12, 24, 8), 3))
		th.set_stylebox("hover", kind, inked(box(Color("ffdc93"), 12, 24, 8), 3))
		th.set_stylebox("pressed", kind, inked(box(Color("f0c878"), 12, 24, 8), 3))
		var focus := box(Color.TRANSPARENT, 12, 24, 8)
		focus.set_border_width_all(6)
		focus.border_color = INK
		th.set_stylebox("focus", kind, focus)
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


static func _knob(color: Color, ink: int) -> ImageTexture:
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><circle cx="16" cy="16" r="%.1f" fill="#%s" stroke="#%s" stroke-width="%d"/></svg>' % [16.0 - ink / 2.0, color.to_html(false), INK.to_html(false), ink])
	return ImageTexture.create_from_image(img)


static func primary(b: Button) -> Button:
	b.add_theme_stylebox_override("normal", inked(box(ACTION, 12, 24, 8), 3))
	b.add_theme_stylebox_override("hover", inked(box(ACTION.lightened(0.3), 12, 24, 8), 3))
	b.add_theme_stylebox_override("pressed", inked(box(ACTION.darkened(0.12), 12, 24, 8), 3))
	return b


static func key(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", inked(box(ACTION, 10, 12, 0), 3))
	p.add_child(label(text, 24, INK, 800))
	return p


static func clear(parent: Node) -> void:
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()
