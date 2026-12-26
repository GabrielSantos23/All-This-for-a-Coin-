class_name Station
extends Node3D
## Banca de venda ou bancada de compras, usadas com E.

var kind := "venda"


static func make(parent: Node3D, k: String, title: String, at: Vector3, awning: Color) -> Station:
	var s := Station.new()
	s.kind = k
	parent.add_child(s)
	s.position = at
	var wood := Shape.mat(Color(0.55, 0.37, 0.21))
	Shape.add(s, Shape.box(Vector3(2.2, 0.9, 0.7)), wood, Vector3(0, 0.45, -0.7))
	Shape.solid(s, Vector3(2.2, 1.4, 0.7), Vector3(0, 0.7, -0.7))
	for x: float in [-1.05, 1.05]:
		Shape.add(s, Shape.box(Vector3(0.08, 2.3, 0.08)), wood, Vector3(x, 1.15, -0.98))
	for i in 6:   # toldo listrado
		Shape.add(s, Shape.box(Vector3(0.4, 0.06, 1.2)), Shape.mat(awning if i % 2 == 0 else Color(0.95, 0.92, 0.85)), Vector3(-1.0 + i * 0.4, 2.3, -0.6), Vector3(0.22, 0, 0))
	var plate := Label3D.new()
	plate.text = title
	plate.font = Ui.font(800)
	plate.font_size = 96
	plate.pixel_size = 0.0035
	plate.modulate = Color(0.97, 0.93, 0.84)
	plate.outline_modulate = Ui.INK
	plate.outline_size = 24
	plate.position = Vector3(0, 0.5, -0.33)
	s.add_child(plate)
	return s


## O que E faz agora: [texto, dá para fazer].
func prompt() -> Array:
	if kind == "venda":
		var v := Game.load_value()
		return ["Vender tudo por %s" % Game.reais(v), true] if v > 0.0 else ["Traga terra do buraco para vender", false]
	var offer := Game.next_offer()
	if offer.is_empty():
		return ["Tudo comprado por enquanto", false]
	if Game.money < offer.custo:
		return ["%s custa %s. Faltam %s" % [offer.nome, Game.reais(offer.custo), Game.reais(offer.custo - Game.money)], false]
	return ["Comprar %s por %s" % [offer.nome.to_lower(), Game.reais(offer.custo)], true]


func use() -> void:
	if kind == "venda":
		if Game.sell():
			Sfx.play("venda", 0.6)
	elif Game.buy():
		Sfx.play("compra", 0.6)
