class_name Dynamite
extends Node3D
## Banana de dinamite jogada da mão: quica, chia e abre um rombo.

const FUSE := 1.7

var player: Player
var speed := Vector3.ZERO
var _t := 0.0
var _spark: OmniLight3D


func _ready() -> void:
	for i in 3:
		Shape.add(self, Shape.rod(0.045, 0.045, 0.3, 8), Shape.mat(Color("e8473a")), Vector3(0, 0.05, 0) + Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0)) * 0.05)
	Shape.add(self, Shape.rod(0.105, 0.105, 0.06, 10), Shape.mat(Color("2b1712")), Vector3(0, 0.05, 0))
	Shape.add(self, Shape.rod(0.012, 0.012, 0.16, 5), Shape.mat(Color("ffe9bd")), Vector3(0, 0.26, 0), Vector3(0, 0, 0.4))
	_spark = OmniLight3D.new()
	_spark.position.y = 0.35
	_spark.light_color = Color(1.0, 0.7, 0.3)
	_spark.omni_range = 4.0
	add_child(_spark)


func _physics_process(delta: float) -> void:
	_t += delta
	_spark.light_energy = randf_range(0.6, 2.4)
	speed.y -= 14.0 * delta
	var next := position + speed * delta
	var out := absf(next.x) > 8.0 or absf(next.z) > 8.0
	if player.terrain.sample(next) > 110.0 if not out else next.y < 0.1:
		speed = Vector3(speed.x * 0.4, absf(speed.y) * 0.25, speed.z * 0.4)
	else:
		position = next
		rotate_object_local(Vector3.RIGHT, delta * speed.length() * 2.0)
	if _t < FUSE:
		return
	player.blast(position)
	queue_free()
