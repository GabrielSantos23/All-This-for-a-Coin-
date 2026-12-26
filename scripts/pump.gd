class_name Pump
extends Node3D
## Bomba de gasolina do quintal: enche a mochila a jato.


func _ready() -> void:
	Models.put(self, "bomba", Vector3.ZERO)
	Shape.solid(self, Vector3(1.0, 1.7, 0.8), Vector3(0, 0.85, 0))


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP * 1.2


func in_reach(p: Vector3) -> bool:
	return Game.owned.has("jato") and global_position.distance_to(p) < 2.8


func _litres() -> float:
	return minf(Game.tank() - Game.fuel, Game.money / Balance.JATO.litro)


func prompt() -> Array:
	if Game.fuel >= Game.tank() - 0.05:
		return ["Tanque cheio", false]
	if _litres() < 0.1:
		return ["Sem dinheiro para gasolina. Venda um pouco de terra", false]
	return ["Encher o tanque por %s" % Game.reais(_litres() * Balance.JATO.litro), true]


func use() -> void:
	var litres := _litres()
	if litres < 0.1:
		return
	Game.earn(-litres * Balance.JATO.litro)
	Game.fuel += litres
	Sfx.play("abastece", 0.6)
	Game.changed.emit()
