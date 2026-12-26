class_name Station
extends Node3D
## Banca de venda ou bancada de compras, usadas com E.

var kind := "venda"


static func make(parent: Node3D, k: String, title: String, at: Vector3) -> Station:
	var s := Station.new()
	s.kind = k
	parent.add_child(s)
	s.position = at
	Models.put(s, k, Vector3.ZERO)
	Shape.solid(s, Vector3(2.4, 1.4, 0.8), Vector3(0, 0.7, -0.7))
	plate(s, title, Vector3(0, 0.44, -0.29) if k == "venda" else Vector3(0, 2.5, -1.06), 0.0035)
	return s


static func plate(parent: Node3D, text: String, at: Vector3, size: float) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = Ui.font(800)
	l.font_size = 96
	l.pixel_size = size
	l.modulate = Color(1.0, 0.96, 0.85)
	l.outline_modulate = Ui.INK
	l.outline_size = 28
	l.position = at
	parent.add_child(l)
	return l


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP


func in_reach(p: Vector3) -> bool:
	return global_position.distance_to(p) < Balance.JOGADOR.alcance_uso


## O que E faz agora: [texto, dá para fazer].
func prompt() -> Array:
	if kind == "venda":
		var v := Game.load_value()
		return ["Vender tudo por %s" % Game.reais(v), true] if v > 0.0 else ["Traga terra do buraco para vender", false]
	return ["Ver melhorias", true]


func use() -> void:
	if kind == "venda":
		if Game.sell():
			Sfx.play("venda", 0.6)
	else:
		Game.shop_opened.emit()
