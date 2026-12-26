class_name Drill
extends Node3D
## Broca automática: cava embaixo de si e desce junto. Ninguém mais cava sob ela.

const TICK := 0.5
const RADIUS := 1.7
const FLOOR := -198.0

var terrain: Terrain
var player: Player
var lift: Lift
var hopper := {}            # material -> kg

var net_y := 0.0            # na sala de um amigo: altura que ele mandou
var _t := 0.0
var _ground := 0.0
var _spin: Node3D
var _lamp := OmniLight3D.new()
var _motor := Sfx.loop_3d("broca", 0.22, 16.0)


func _ready() -> void:
	var body := Models.put(self, "broca", Vector3.ZERO)
	_spin = body.find_child("helice*", true, false)
	body.rotation.y = atan2(-position.x, -position.z)   # encara o meio do buraco
	Shape.solid(self, Vector3(1.3, 2.2, 1.3), Vector3(0, 1.1, 0))
	_lamp.position.y = 2.5
	_lamp.omni_range = 7.0
	_lamp.light_energy = 0.8
	_lamp.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
	add_child(_lamp)
	add_child(_motor)
	_ground = position.y
	net_y = position.y


func _exit_tree() -> void:
	terrain.protected.erase(self)


func kg() -> float:
	return Game.weight(hopper)


func depot() -> float:
	return Balance.BROCA.deposito * Game.mult("deposito")


func is_full() -> bool:
	return kg() >= depot() - 0.5


func done() -> bool:
	return position.y <= FLOOR


func _physics_process(delta: float) -> void:
	var working := not is_full() and not done()
	_motor.stream_paused = not working
	_lamp.light_color = Color(1.0, 0.85, 0.6) if working else Color(1.0, 0.3, 0.2)
	if working:
		_spin.rotate_y(delta * 14.0)
	position.y = move_toward(position.y, net_y if Net.guest else _ground, delta * 6.0)
	terrain.protected[self] = AABB(position - Vector3(1.0, 2.0, 1.0), Vector3(2.0, 2.0, 2.0))
	_t += delta
	if Net.guest or _t < TICK:
		return
	_t -= TICK
	if working:
		var kilos: float = minf(Balance.BROCA.kg_por_s * Game.mult("broca") * TICK, depot() - kg())
		var got := terrain.dig(position + Vector3.UP * 0.9, RADIUS + 0.6, 50.0, kilos, 3, self)
		if got.is_empty():
			got = terrain.dig(position + Vector3.DOWN * 0.3, RADIUS, 50.0, kilos, 3, self)
		for k: String in got:
			hopper[k] = hopper.get(k, 0.0) + got[k]
		_ground = maxf(terrain.floor_below(position.x, position.z, position.y + 0.6), FLOOR)
		if lift:
			lift.follow(position)
	if feeds_lift() and lift.at_bottom() and lift.waiting.is_empty() and kg() > Balance.BROCA.deposito * 0.3:
		lift.take({"mochila": hopper, "tralhas": {}})
		hopper = {}


func feeds_lift() -> bool:
	return lift != null and Vector2(position.x - lift.column.x, position.z - lift.column.y).length() < Lift.REACH


func center(_p: Vector3) -> Vector3:
	return position + Vector3.UP * 1.2


func in_reach(p: Vector3) -> bool:
	return p.distance_to(position) < 2.8


func prompt() -> Array:
	if hopper.is_empty():
		return ["Terminou de cavar" if done() else "Broca trabalhando", false]
	if Game.is_full():
		return ["Mochila cheia. A broca guardou %s kg" % Game.milhar(kg()), false]
	return ["Pegar %s kg da broca" % Game.milhar(minf(kg(), Game.room())), true]


func use() -> void:
	Sfx.play("terra", 0.5)
	if Net.guest:
		Net.drill_ask.rpc_id(1, Game.room())
	else:
		Game.collect(pour(Game.room()))


## Tira do depósito o que couber em `room` kg.
func pour(room: float) -> Dictionary:
	var part := minf(room / maxf(kg(), 0.01), 1.0)
	var got := {}
	for k: String in hopper:
		got[k] = hopper[k] * part
		hopper[k] -= got[k]
	if part >= 1.0:
		hopper = {}
	return got
