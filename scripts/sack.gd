class_name Sack
extends StaticBody3D
## Um saco no chão: pesa, cai quando cavam embaixo e fecha a passagem.

const LOOK_EVERY := 0.2      # s entre olhar se ainda há chão, quando parado

var id := 0
var sacks: Sacks
var cargo := {}              # {"mochila", "tralhas"}
var size := 1.0
var solid := false           # quem está dentro dele sai antes de ele fechar a passagem
var _shape := CollisionShape3D.new()
var _body: Node3D
var _speed := 0.0
var _look := 0.0


func _ready() -> void:
	_shape.shape = CylinderShape3D.new()
	_shape.disabled = true
	add_child(_shape)
	_body = Models.put(self, "saco", Vector3.ZERO, id * 2.4)
	fill(cargo)


func fill(what: Dictionary) -> void:
	cargo = what
	size = clampf(0.35 + 0.22 * log(maxf(Game.weight(cargo.mochila), 1.0)) / log(10.0), 0.5, 1.6)
	if _body == null:
		return
	_body.scale = Vector3.ONE * size
	_shape.shape.radius = size * 0.45
	_shape.shape.height = size * 0.85
	_shape.position.y = size * 0.425


func _physics_process(delta: float) -> void:
	_give_way()
	_look -= delta
	if _speed == 0.0 and _look > 0.0:
		return
	_look = LOOK_EVERY
	_speed = minf(_speed + 14.0 * delta, 18.0)
	var next := position + Vector3.DOWN * _speed * delta
	if next.y > -199.0 and not _ground(next):
		position = next
		return
	if _speed > 2.0 and position.distance_to(sacks.player.position) < 15.0:
		Sfx.play("queda", 0.3, 0.7)
	_speed = 0.0


func _ground(next: Vector3) -> bool:
	if sacks.is_solid(next):
		return true
	var ray := PhysicsRayQueryParameters3D.create(position + Vector3.UP * 0.25, next, 1, [get_rid(), sacks.player.get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## Largado nos pés, caído na cabeça ou na cena final: não prende ninguém.
func _give_way() -> void:
	var p := sacks.player
	var away := Vector2(p.position.x - position.x, p.position.z - position.z).length()
	var inside := away < size * 0.45 + Player.RADIUS - 0.06 and p.position.y < position.y + size * 0.85 - 0.1 and p.position.y + 1.75 > position.y
	solid = not inside and p.watch == null and p.guide == Vector3.INF
	if _shape.disabled == solid:
		_shape.disabled = not solid


func center(_p: Vector3) -> Vector3:
	return position + Vector3.UP * size * 0.45


func in_reach(p: Vector3) -> bool:
	return position.distance_to(p) < Sacks.REACH


func prompt() -> Array:
	var kg := Game.weight(cargo.mochila)
	if Game.is_full() and kg > 0.0:
		return ["Mochila cheia. O saco tem %s kg" % Game.milhar(kg), false]
	var what := "%s kg" % Game.milhar(minf(kg, Game.room())) if kg >= 1.0 else "as tralhas"
	return ["Pegar %s do saco" % what if kg > Game.room() else "Pegar o saco: %s, %s" % [what, Game.reais(Game.value_of(cargo.mochila, cargo.tralhas))], true]


func use() -> void:
	if not prompt()[1]:
		return
	Sfx.play("terra", 0.5)
	if Net.guest:
		Net.sack_take.rpc_id(1, id, Game.room())
	else:
		Game.pocket(sacks.pour(id, Game.room()))
