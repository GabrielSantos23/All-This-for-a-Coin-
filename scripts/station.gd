class_name Station
extends Node3D
## Banca de venda, com loja e vendedor, ou bancada de compras. Usadas com E.

var kind := "venda"
var player: Player
var _seller: Node3D         # cabeça do vendedor: só acompanha você com os olhos


static func make(parent: Node3D, k: String, title: String, at: Vector3) -> Station:
	var s := Station.new()
	s.kind = k
	parent.add_child(s)
	s.position = at
	Models.put(s, k, Vector3.ZERO)
	if k == "venda":
		s._seller = Models.put(s, "vendedor", Vector3(0.52, 0, -1.32)).find_child("cabeca*", true, false)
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


func _process(delta: float) -> void:
	if _seller == null or player == null or player.position.y < -4.0:
		return
	var way := player.camera.global_position - _seller.global_position
	var turn := Vector3(clampf(-atan2(way.y, Vector2(way.x, way.z).length()), -0.3, 0.3), clampf(atan2(way.x, way.z), -1.0, 1.0), sin(Time.get_ticks_msec() * 0.0008) * 0.05)
	_seller.quaternion = _seller.quaternion.slerp(Quaternion.from_euler(turn), 1.0 - exp(-5.0 * delta))


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP


func in_reach(p: Vector3) -> bool:
	return global_position.distance_to(p) < Balance.JOGADOR.alcance_uso


## O que E faz agora: [texto, dá para fazer].
func prompt() -> Array:
	if kind == "venda":
		var v := Game.sale_value()
		return ["Vender tudo por %s" % Game.reais(v), true] if v > 0.0 else ["Ver a loja da banca", true]
	return ["Ver melhorias", true]


func use() -> void:
	if kind == "venda":
		if Game.sell():
			Sfx.play("venda", 0.35)
		else:
			Game.stall_opened.emit()
	else:
		Game.shop_opened.emit()
