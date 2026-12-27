class_name Spot
extends Node3D
## Um lugar que responde a E, como as bancas: `text` diz o que faz e `act` faz.

var text := ""
var act := Callable()
var reach := 2.4
var on := true
var ok := true            # dá para fazer agora


static func make(parent: Node3D, player: Player, at: Vector3, label: String, action: Callable) -> Spot:
	var s := Spot.new()
	s.text = label
	s.act = action
	s.position = at
	parent.add_child(s)
	player.stations.append(s)
	return s


func center(_p: Vector3) -> Vector3:
	return global_position


func in_reach(p: Vector3) -> bool:
	return on and global_position.distance_to(p + Vector3.UP) < reach


func prompt() -> Array:
	return [text, ok]


func use() -> void:
	act.call()
