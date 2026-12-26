class_name Drill
extends Node3D
## Broca automática: cava embaixo de si e desce junto. Ninguém mais cava sob ela.

const TICK := 0.5
const RADIUS := 1.7
const FLOOR := -118.0

var terrain: Terrain
var player: Player
var lift: Lift
var hopper := {}            # material -> kg

var _t := 0.0
var _ground := 0.0
var _spin: Node3D = Node3D.new()
var _lamp := OmniLight3D.new()
var _motor := Sfx.loop_3d("motor")


func _ready() -> void:
	var yellow := Shape.mat(Color(0.92, 0.62, 0.14))
	var dark := Shape.mat(Color(0.2, 0.2, 0.24))
	var steel := Shape.mat(Color(0.6, 0.6, 0.64), 0.3)
	Shape.add(self, Shape.box(Vector3(1.2, 0.8, 1.2)), yellow, Vector3(0, 1.5, 0))
	Shape.add(self, Shape.box(Vector3(0.9, 0.35, 0.9)), dark, Vector3(0, 2.05, 0))
	for i in 4:
		var a := i * PI / 2.0 + PI / 4.0
		Shape.add(self, Shape.box(Vector3(0.12, 1.7, 0.12)), dark, Vector3(cos(a) * 0.85, 0.8, sin(a) * 0.85), Vector3(sin(a) * -0.2, 0, cos(a) * 0.2))
	add_child(_spin)
	Shape.add(_spin, Shape.rod(0.0, 0.42, 1.1, 8), steel, Vector3(0, 0.55, 0))
	for i in 3:
		Shape.add(_spin, Shape.box(Vector3(0.62 - i * 0.16, 0.05, 0.2)), dark, Vector3(0, 0.95 - i * 0.28, 0), Vector3(0, i * 1.1, 0.25))
	Shape.solid(self, Vector3(1.3, 2.2, 1.3), Vector3(0, 1.1, 0))
	_lamp.position.y = 2.5
	_lamp.omni_range = 7.0
	_lamp.light_energy = 1.4
	add_child(_lamp)
	add_child(_motor)
	_ground = position.y


func _exit_tree() -> void:
	terrain.protected.erase(self)


func kg() -> float:
	return Game.weight(hopper)


func is_full() -> bool:
	return kg() >= Balance.BROCA.deposito - 0.5


func done() -> bool:
	return position.y <= FLOOR


func _physics_process(delta: float) -> void:
	var working := not is_full() and not done()
	_motor.stream_paused = not working
	_lamp.light_color = Color(1.0, 0.85, 0.6) if working else Color(1.0, 0.3, 0.2)
	if working:
		_spin.rotate_y(delta * 14.0)
	position.y = move_toward(position.y, _ground, delta * 6.0)
	terrain.protected[self] = AABB(position - Vector3(1.0, 2.0, 1.0), Vector3(2.0, 2.0, 2.0))
	_t += delta
	if _t < TICK:
		return
	_t -= TICK
	if working:
		var kilos: float = minf(Balance.BROCA.kg_por_s * Game.mult("broca") * TICK, Balance.BROCA.deposito - kg())
		var got := terrain.dig(position + Vector3.UP * 0.9, RADIUS + 0.6, 50.0, kilos, 3, self)
		if got.is_empty():
			got = terrain.dig(position + Vector3.DOWN * 0.3, RADIUS, 50.0, kilos, 3, self)
		for k: String in got:
			hopper[k] = hopper.get(k, 0.0) + got[k]
		_ground = maxf(terrain.floor_below(position.x, position.z, position.y + 0.6), FLOOR)
		if lift:
			lift.follow(position)
	if feeds_lift() and lift.at_bottom() and lift.cargo.is_empty() and not lift._on_board() and kg() > Balance.BROCA.deposito * 0.3:
		lift.dispatch({"mochila": hopper, "tralhas": {}})
		hopper = {}


func feeds_lift() -> bool:
	return lift != null and lift.has_belt and Vector2(position.x - lift.column.x, position.z - lift.column.y).length() < Lift.REACH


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
	var part := minf(Game.room() / maxf(kg(), 0.01), 1.0)
	var got := {}
	for k: String in hopper:
		got[k] = hopper[k] * part
		hopper[k] -= got[k]
	if part >= 1.0:
		hopper = {}
	if not got.is_empty():
		Sfx.play("terra", 0.5)
		Game.collect(got)
