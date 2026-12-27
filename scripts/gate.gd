class_name Gate
extends Node3D
## A porta gigante no fim do poço: a moeda bate, ela abre, e atrás há um mar de magma.

signal said(text: String, seconds: float)
signal finished

const SPOT := Vector3(0, -196.0, -7.0)   # soleira, no chão do último salão
const EDGE := -5.0                        # beirada do abismo, contada da soleira
const MAGMA := -11.5
const SHOWN := 22.0                       # m para começar a desenhar o abismo

var terrain: Terrain
var player: Player
var heat := 0.0                           # 0..1, quanto se sente do magma onde o jogador está

var _open := 0.0
var _left: Node3D
var _right: Node3D
var _abyss := Node3D.new()
var _shut: StaticBody3D
var _glow := OmniLight3D.new()
var _spill := OmniLight3D.new()
var _embers: GPUParticles3D
var _splash: GPUParticles3D
var _flare := 0.0                         # clarão quando a moeda cai


func _ready() -> void:
	position = SPOT
	var body := Models.put(self, "porta", Vector3.ZERO)
	_left = body.find_child("folha_e*", true, false)
	_right = body.find_child("folha_d*", true, false)
	add_child(_abyss)
	Models.put(_abyss, "abismo", Vector3.ZERO)
	Shape.add(_abyss, Shape.box(Vector3(14, 0.4, 14)), Shape.mat(Color("4a3040")), Vector3(0, 14.6, -14))   # tampa: sem ela, o céu aparece
	var magma := ShaderMaterial.new()
	magma.shader = load("res://shaders/magma.gdshader")
	var lake := PlaneMesh.new()
	lake.size = Vector2(29, 29)
	Shape.add(_abyss, lake, magma, Vector3(0, MAGMA, -14.0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for l: Array in [[_glow, Vector3(0, -6.0, -12.0), 30.0], [_spill, Vector3(0, 2.6, -3.4), 17.0]]:
		var lamp: OmniLight3D = l[0]
		lamp.position = l[1]
		lamp.omni_range = l[2]
		lamp.omni_attenuation = 0.6
		lamp.light_color = Color(1.0, 0.45, 0.16)
		lamp.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
		_abyss.add_child(lamp)
	_embers = Fx.motes(60, Vector3(9, 1, 9), 5.0)
	_embers.position = Vector3(0, MAGMA + 1.0, -13.0)
	Fx.tone(_embers, Color(1.0, 0.62, 0.15), Vector3(0, 1.1, 0))
	_abyss.add_child(_embers)
	_splash = Fx.motes(50, Vector3(0.4, 0.1, 0.4), 1.8)
	_splash.one_shot = true
	_splash.emitting = false
	_splash.explosiveness = 1.0
	_splash.preprocess = 0.0
	Fx.tone(_splash, Color(1.0, 0.75, 0.2), Vector3(0, -7, 0))
	var burst := _splash.process_material as ParticleProcessMaterial
	burst.direction = Vector3.UP
	burst.spread = 28.0
	burst.initial_velocity_min = 4.0
	burst.initial_velocity_max = 9.0
	burst.scale_min = 5.0
	burst.scale_max = 14.0
	_abyss.add_child(_splash)
	# Batentes, chão até a beirada e uma parede invisível: ninguém cai no magma.
	for x: float in [-3.62, 3.62]:
		Shape.solid(self, Vector3(1.24, 8, 2.2), Vector3(x, 4, 0))
	Shape.solid(self, Vector3(11, 1, 6.5), Vector3(0, -0.5, -2.1))
	Shape.solid(self, Vector3(11, 9, 0.4), Vector3(0, 4.5, EDGE - 0.25))
	for x: float in [-5.1, 5.1]:
		Shape.solid(self, Vector3(0.4, 9, 5), Vector3(x, 4.5, -3.3))
	_shut = Shape.solid(self, Vector3(6.0, 8, 0.5), Vector3(0, 4, -0.2))
	terrain.protected[self] = AABB(SPOT + Vector3(-5.0, -2.4, -1.0), Vector3(10.0, 12.0, 5.0))
	if Game.ended:
		_swing(1.0)


func _process(delta: float) -> void:
	var gap := player.position.distance_to(position)
	_abyss.visible = _open > 0.0 and gap < SHOWN
	heat = _open * (1.0 - smoothstep(3.0, SHOWN, gap))
	_flare = move_toward(_flare, 0.0, delta * 0.8)
	var beat := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.0023) + _flare * 1.5
	_glow.light_energy = 6.5 * _open * beat
	_spill.light_energy = 2.0 * _open * beat


func _swing(k: float) -> void:
	_open = k
	_left.rotation.y = k * 1.75
	_right.rotation.y = -k * 1.75
	(_shut.get_child(0) as CollisionShape3D).set_deferred("disabled", k > 0.5)


## A última fuga da moeda. O jogador assiste: o olhar segue a moeda e ele chega até a beirada.
func play(coin: Node3D) -> void:
	coin.reparent(self)
	player.watch = coin
	var from := coin.position
	from.y = 0.2
	var tw := create_tween()
	said.emit("Fim da linha. Ela não tem mais para onde cair", 3.0)
	Sfx.play("moeda", 0.6)
	tw.tween_property(coin, "position", from + Vector3.UP * 0.6, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(coin, "position", from, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.9)
	tw.tween_callback(func() -> void: player.guide = position + Vector3(_side(), 0, 3.4))
	tw.tween_method(_roll.bind(coin, from, Vector3(0, 0.2, 0.35)), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void: said.emit("Ela está batendo na porta", 2.5))
	for i in 3:   # toc, toc, toc
		tw.tween_property(coin, "position:z", 0.75, 0.2)
		tw.tween_property(coin, "position:z", 0.35, 0.12)
		tw.tween_callback(func() -> void:
			Sfx.play("moeda", 0.4, 0.6)
			Sfx.play("pedra", 0.5, 0.6))
	tw.tween_interval(0.8)
	tw.tween_callback(func() -> void:
		Sfx.play("porta", 0.9)
		Sfx.play("tremor", 0.6)
		player.rumble = 0.5)
	tw.tween_method(_swing, 0.0, 1.0, 4.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_callback(func() -> void: player.guide = position + Vector3(_side(), 0, -4.6)).set_delay(3.4)
	tw.parallel().tween_method(_roll.bind(coin, Vector3(0, 0.2, 0.35), Vector3(0, 0.2, EDGE)), 0.0, 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_delay(2.6)
	tw.tween_callback(func() -> void:
		player.rumble = 0.0
		said.emit("Pega", 1.4))
	tw.tween_method(func(t: float) -> void: coin.rotation.z = sin(t * 14.0) * 0.5 * (0.4 + t), 0.0, 1.0, 1.7)
	tw.tween_callback(Sfx.play.bind("moeda", 0.5, 0.8))
	tw.tween_property(coin, "position", Vector3(-0.8, MAGMA, EDGE - 7.0), 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(coin, "rotation:x", TAU * 4.0, 1.9)
	tw.tween_callback(func() -> void:
		coin.hide()
		_splash.position = coin.position
		_splash.restart()
		_flare = 1.0
		player.rumble = 0.7
		Sfx.play("tremor", 0.9, 0.8)
		Sfx.play("final", 0.6))
	tw.tween_interval(2.4)
	tw.tween_callback(func() -> void:
		player.watch = null
		player.guide = Vector3.INF
		player.rumble = 0.0
		Game.changed.emit()
		finished.emit())


## Cada um na sala assiste de um lugar.
func _side() -> float:
	return [0.95, -1.1, 2.0, -2.1, 3.0][Net.slot() % 5]


## Rola em pé, sem patinar.
func _roll(t: float, coin: Node3D, from: Vector3, to: Vector3) -> void:
	coin.position = from.lerp(to, t)
	coin.basis = Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, -coin.position.distance_to(from) / 0.15)
