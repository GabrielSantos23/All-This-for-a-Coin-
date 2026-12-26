class_name Shelf
extends Node3D
## Estante com as seis descobertas. E conta a história de cada uma.

signal said(who: String, text: String)

var _slots: Array[Node3D] = []
var _shown := {}
var _next := 0


func _ready() -> void:
	Models.put(self, "estante", Vector3.ZERO)
	Shape.solid(self, Vector3(3.0, 2.4, 0.6), Vector3(0, 1.2, 0))
	Station.plate(self, "DESCOBERTAS", Vector3(0, 2.6, 0.17), 0.0026)
	for i in Texts.ACHADOS.size():
		var s := Node3D.new()
		s.position = Vector3(-0.95 + (i % 3) * 0.95, 1.41 if i < 3 else 0.47, 0.03)
		add_child(s)
		_slots.append(s)
		var mark := Station.plate(s, "?", Vector3(0, 0.32, 0), 0.0035)
		mark.modulate = Color(1, 0.93, 0.75, 0.55)
	Game.changed.connect(_fill)
	_fill()


func _fill() -> void:
	for i: int in Game.found:
		if _shown.has(i):
			continue
		_shown[i] = true
		for c in _slots[i].get_children():
			c.queue_free()
		var n := Models.put(_slots[i], "achado%d" % (i + 1), Vector3.ZERO, -0.45 if i in [0, 2] else 0.0, 1.15)
		n.scale *= 1.0


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP * 1.3


func in_reach(p: Vector3) -> bool:
	return global_position.distance_to(p) < 3.2


func prompt() -> Array:
	return ["Ver descobertas, %d de %d" % [Game.found.size(), Texts.ACHADOS.size()], true] if not Game.found.is_empty() else ["Estante vazia. O buraco há de ajudar", false]


func use() -> void:
	if Game.found.is_empty():
		return
	var mine: Array = Game.found.keys()
	mine.sort()
	_next %= mine.size()
	var info: Dictionary = Texts.ACHADOS[mine[_next]]
	said.emit(info.nome, info.fala)
	Sfx.play("clique", 0.4)
	_next += 1
