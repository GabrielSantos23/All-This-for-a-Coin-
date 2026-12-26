class_name Ui
## Peças de interface: plaquinhas de feira, papel creme com tinta marrom. Mostarda só para ação.

const PAPER := Color(0.965, 0.918, 0.82, 0.96)
const INK := Color("2b1d12")
const SOFT := Color("6a5340")
const ACTION := Color("f2b82e")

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
	th.set_stylebox("panel", "PanelContainer", box(PAPER, 8, 24, 16))
	th.set_constant("separation", "HBoxContainer", 12)
	th.set_constant("separation", "VBoxContainer", 4)
	th.set_stylebox("background", "ProgressBar", box(Color(INK, 0.16), 6, 0, 0))
	th.set_stylebox("fill", "ProgressBar", box(Color("9a5b2c"), 6, 0, 0))
	for kind: String in ["Button", "CheckButton"]:
		th.set_font_size("font_size", kind, 22)
		th.set_font("font", kind, font(700))
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			th.set_color(c, kind, INK)
		th.set_stylebox("normal", kind, box(Color(INK, 0.09), 8, 24, 8))
		th.set_stylebox("hover", kind, box(Color(INK, 0.17), 8, 24, 8))
		th.set_stylebox("pressed", kind, box(Color(INK, 0.24), 8, 24, 8))
		var focus := box(Color.TRANSPARENT, 8, 24, 8)
		focus.set_border_width_all(3)
		focus.border_color = INK
		th.set_stylebox("focus", kind, focus)
	return th


static func primary(b: Button) -> Button:
	b.add_theme_stylebox_override("normal", box(ACTION, 8, 24, 8))
	b.add_theme_stylebox_override("hover", box(ACTION.lightened(0.25), 8, 24, 8))
	b.add_theme_stylebox_override("pressed", box(ACTION.darkened(0.12), 8, 24, 8))
	return b


static func key(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(ACTION, 8, 12, 0))
	p.add_child(label(text, 24, INK, 800))
	return p


static func clear(parent: Node) -> void:
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()
