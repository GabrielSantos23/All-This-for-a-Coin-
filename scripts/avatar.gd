class_name Avatar
extends Node3D
## Outra pessoa na sala. As mãos e a ferramenta são as mesmas da primeira pessoa, presas à altura dos olhos.

const BRACO := 0.34          # m do ombro ao cotovelo no modelo
const CORES := [Color("2f7fc4"), Color("e8473a"), Color("3fb56c"), Color("f58a2a"), Color("9a5be0"), Color("e85aa0")]
const CHAPEUS := ["Capacete", "Boné", "Chapéu de palha", "Gorro"]

var look := {}               # nome, cor, chapeu
var goal := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var tool := "colher"
var digging := false
var flying := false
var lit := false
var limp := 0.0              # s que ainda fica desmaiado no chão

var _body := Node3D.new()
var _eyes := Node3D.new()
var _hands := Hands.new()
var _head: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _fist: MeshInstance3D     # mão esquerda solta, com ferramenta de uma mão só
var _jet: Node3D
var _flame: GPUParticles3D
var _lamp := SpotLight3D.new()
var _tag: Label3D
var _swing := -1.0
var _walk := 0.0
var _speed := 0.0
var _doll: Node3D


## O boneco vestido, de frente para +z.
static func dress(who: Dictionary) -> Node3D:
	var n := Models.make("boneco")
	for i in CHAPEUS.size():
		(n.find_child("chapeu_%d*" % i, true, false) as Node3D).visible = i == who.chapeu
	Models.dye(n, CORES[who.cor])
	return n


func _ready() -> void:
	add_child(_body)
	var model := dress(look)
	model.rotation.y = PI
	_body.add_child(model)
	_head = model.find_child("cabeca*", true, false)
	for n: String in ["perna_e*", "perna_d*"]:
		_legs.append(model.find_child(n, true, false))
	# No modelo, que olha para +z, "ombro_d" fica do lado esquerdo da pessoa.
	for n: String in ["ombro_d*", "ombro_e*"]:
		_arms.append(model.find_child(n, true, false))
	_fist = Shape.add(_arms[0], Shape.ball(0.095, 0.0, 10), Shape.mat(Color("f0dfc0")), Vector3(0, -BRACO - 0.08, 0))
	_jet = Models.put(_body, "jato", Vector3(0, 1.12, 0.2), PI)
	_flame = Fx.flame()
	_flame.position = Vector3(0, 0.78, 0.34)
	_body.add_child(_flame)
	_eyes.position.y = 1.55
	_body.add_child(_eyes)
	_hands.far = true
	_hands.color = CORES[look.cor]
	_eyes.add_child(_hands)
	_lamp.light_color = Color(1.0, 0.93, 0.8)
	_lamp.spot_range = 14.0
	_lamp.spot_angle = 40.0
	_lamp.light_energy = 1.4
	_lamp.light_cull_mask = ~2
	_eyes.add_child(_lamp)
	_tag = Station.plate(self, look.nome, Vector3(0, 2.35, 0), 0.0035)
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tag.no_depth_test = true   # dá para achar o amigo através da terra
	_tag.fixed_size = false
	_refresh_jet()
	Game.changed.connect(_refresh_jet)


func _refresh_jet() -> void:
	_jet.visible = Game.owned.has("jato")


## Desaba feito boneco de pano e levanta sozinho.
func flop(push: Vector3) -> void:
	if limp > 0.0:
		return
	limp = 2.4
	Sfx.play("pancada", 0.5 * clampf(1.0 - position.distance_to(get_viewport().get_camera_3d().global_position) / 25.0, 0.0, 1.0))
	_eyes.hide()   # solta a ferramenta
	_fist.show()
	_doll = Doll.make(get_parent(), _body, push)
	_body.hide()


func _stand_up() -> void:
	_doll.queue_free()
	_doll = null
	position = goal
	_body.show()
	_eyes.show()


func _process(delta: float) -> void:
	if limp > 0.0:
		limp -= delta
		_doll.goal = goal
		if limp <= 0.0:
			_stand_up()
	var before := position
	position = goal if position.distance_to(goal) > 6.0 else position.lerp(goal, 1.0 - exp(-14.0 * delta))
	var step := position - before
	_speed = lerpf(_speed, Vector2(step.x, step.z).length() / maxf(delta, 0.001), 1.0 - exp(-10.0 * delta))
	_walk += Vector2(step.x, step.z).length() / 1.6
	_body.rotation.y = lerp_angle(_body.rotation.y, yaw, 1.0 - exp(-14.0 * delta))
	var tilt := clampf(pitch, -0.75, 0.6)
	_eyes.rotation.x = lerpf(_eyes.rotation.x, tilt, 1.0 - exp(-12.0 * delta))
	_head.rotation.x = -_eyes.rotation.x * 0.7
	var info: Dictionary = Balance.FERRAMENTAS[tool]
	if digging or _swing >= 0.0:
		_swing += delta / info.golpe
		if _swing >= 1.0:
			_swing = 0.0 if digging else -1.0
	_hands.show_tool(tool)
	var stride := clampf(_speed / 4.0, 0.0, 1.3)
	_hands.pose(_swing, info.impacto, _walk, stride, delta)
	for i in 2:
		_legs[i].rotation.x = sin(_walk * PI) * 0.75 * stride * (1.0 if i == 0 else -1.0) if not flying else 0.35 + 0.1 * sin(Time.get_ticks_msec() * 0.01 + i)
		# O braço liga o ombro ao cotovelo que a mão pede.
		var arm := _arms[i]
		var elbow := _hands.elbow_at(i == 0)
		var loose := elbow == Vector3.INF
		var way := Vector3(signf(arm.position.x) * 0.2, -0.52, sin(_walk * PI) * 0.25 * stride)
		if not loose:
			way = (arm.get_parent() as Node3D).global_transform.affine_inverse() * elbow - arm.position
		var long := clampf(way.length() / BRACO, 0.5, 1.8)
		arm.basis = Basis(Quaternion(Vector3.DOWN, way.normalized())) * Basis.from_scale(Vector3(1, long, 1))
		if i == 0:
			_fist.visible = loose
			_fist.scale.y = 1.0 / long
	_flame.emitting = flying
	_lamp.visible = lit
	var far := position.distance_to(get_viewport().get_camera_3d().global_position) if get_viewport().get_camera_3d() else 0.0
	_tag.text = look.nome if far < 12.0 else "%s, %d m" % [look.nome, far]
	_tag.pixel_size = 0.0028 * clampf(far / 7.0, 0.7, 9.0)
