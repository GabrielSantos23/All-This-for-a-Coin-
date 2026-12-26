class_name Section
extends Control
## Corte do buraco do jogador, de cima a baixo, com as camadas, a moeda e a escada.

const DRAW_W := 132.0
const SKY := 28.0        # px acima do gramado

var _tex: ImageTexture
var _ladder := 0.0


func show_hole(terrain: Terrain, ladder_bottom: float) -> void:
	_tex = ImageTexture.create_from_image(terrain.section())
	_ladder = ladder_bottom
	queue_redraw()


func _y(meters: float) -> float:
	return SKY + (size.y - SKY) * meters / 120.0


func _draw() -> void:
	if _tex == null:
		return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect(_tex, Rect2(0, SKY, DRAW_W, size.y - SKY), false)
	draw_rect(Rect2(0, SKY - 5, DRAW_W, 5), Color("5f9a2f"))
	# Casinha, para dar escala.
	draw_rect(Rect2(8, SKY - 19, 26, 14), Color("e6d3a4"))
	draw_colored_polygon(PackedVector2Array([Vector2(4, SKY - 19), Vector2(38, SKY - 19), Vector2(21, SKY - 28)]), Color("a94b34"))
	var mid := DRAW_W / 2.0
	draw_line(Vector2(mid, SKY), Vector2(mid, _y(-_ladder)), Color("d9bd84"), 2.0)
	var font := Ui.font(700)
	for i in Balance.CAMADAS.size():
		var y := _y(Balance.CAMADAS[i].de)
		var known := i <= Game.layer
		draw_line(Vector2(DRAW_W, y), Vector2(DRAW_W + 12, y), Ui.INK, 2.0)
		draw_string(font, Vector2(DRAW_W + 20, y + 18), (Balance.CAMADAS[i].nome as String).capitalize() if known else "Ninguém sabe", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Ui.INK if known else Ui.SOFT)
		if i > 0:
			draw_string(Ui.font(500), Vector2(DRAW_W + 20, y + 40), "a partir de %d m" % Balance.CAMADAS[i].de, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.SOFT)
		if not known:   # o que ainda não se conhece fica coberto
			draw_rect(Rect2(0, y, DRAW_W, size.y - y), Color("4a3a2c"))
			break
	var coin := _y(Balance.MOEDA[Game.coin_step])
	draw_circle(Vector2(mid + 14, coin), 8.0, Ui.INK)
	draw_circle(Vector2(mid + 14, coin), 6.0, Ui.ACTION)
