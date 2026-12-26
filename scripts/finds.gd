class_name Finds
extends Node3D
## Tralhas enterradas e a moeda.

signal coin_fell(depth: float)

var terrain: Terrain
var player: Player
var taken := {}               # id das tralhas já recolhidas

var done := false

var _items: Array[Dictionary] = []
var _flying: Array[Dictionary] = []
var _coin := Node3D.new()
var _coin_busy := false
var _frame := 0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var id := -1
	for kind: String in Balance.TRALHAS:
		var info: Dictionary = Balance.TRALHAS[kind]
		for i: int in info.qtd:
			id += 1
			# Mais perto do centro, onde o jogador cava.
			var flat := Vector2.from_angle(rng.randf() * TAU) * minf(absf(rng.randfn(0.0, 2.4)), 7.0)
			var at := Vector3(flat.x, -rng.randf_range(info.de, info.ate), flat.y)
			var turn := Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)
			if kind == "cogumelo":   # nasce no chão de uma caverna
				if terrain.is_solid_at_start(at):
					continue
				while terrain.is_solid_at_start(at) == false and at.y > -80.0:
					at.y -= 0.1
				turn = Vector3(0, turn.y, 0)
			elif not terrain.is_solid_at_start(at):
				at.y = -info.de - 1.0
				while not terrain.is_solid_at_start(at) and at.y > -118.0:
					at.y -= 0.5
			if taken.has(id):
				continue
			var n := _model(kind, id)
			add_child(n)
			n.position = at
			n.rotation = turn
			_items.append({"node": n, "kind": kind, "id": id})
	var gold := Shape.mat(Color(1.0, 0.78, 0.2), 0.9)
	gold.emission_enabled = true
	gold.emission = Color(0.6, 0.38, 0.05)
	Shape.add(_coin, Shape.rod(0.11, 0.11, 0.025, 16), gold, Vector3.ZERO)
	add_child(_coin)
	_place_coin()


func _model(kind: String, id: int) -> Node3D:
	var n := Node3D.new()
	match kind:
		"minhoca":
			for i in 4:
				Shape.add(n, Shape.ball(0.035, 0.08, 6), Shape.mat(Color(0.87, 0.45, 0.47)), Vector3(i * 0.05 - 0.075, sin(i * 1.6) * 0.025, 0), Vector3(0, 0, PI / 2.0))
		"latinha":
			Shape.add(n, Shape.rod(0.07, 0.07, 0.2, 10), Shape.mat(Color(0.8, 0.2, 0.16), 0.5), Vector3.ZERO)
			Shape.add(n, Shape.rod(0.066, 0.066, 0.212, 10), Shape.mat(Color(0.8, 0.82, 0.85), 0.8), Vector3.ZERO)
		"garrafa":
			Shape.add(n, Shape.rod(0.065, 0.06, 0.2, 9), Shape.mat(Color(0.2, 0.55, 0.36)), Vector3.ZERO)
			Shape.add(n, Shape.rod(0.03, 0.025, 0.14, 8), Shape.mat(Color(0.2, 0.55, 0.36)), Vector3(0, 0.16, 0))
		"trilobita":
			var bone := Shape.mat(Color(0.8, 0.74, 0.6))
			for i in 5:
				Shape.add(n, Shape.box(Vector3(0.2 - i * 0.026, 0.05, 0.05)), bone, Vector3(0, 0, i * 0.055 - 0.1))
			Shape.add(n, Shape.ball(0.11, 0.09), bone, Vector3(0, 0, -0.14))
		"geodo":
			Shape.add(n, Shape.ball(0.16, 0.0, 7), Shape.mat(Color(0.4, 0.36, 0.42)), Vector3.ZERO)
			for i in 5:
				var a := i * TAU / 5.0
				Shape.add(n, Shape.rod(0.035, 0.0, 0.16, 5), _glow(Color(0.7, 0.4, 0.95), 0.8), Vector3(cos(a) * 0.06, 0.15, sin(a) * 0.06), Vector3(sin(a) * 0.4, 0, -cos(a) * 0.4))
		"cogumelo":
			var tall := 0.35 + (id % 5) * 0.12
			var hue := Color(0.25, 0.9, 0.75) if id % 3 else Color(0.55, 0.5, 1.0)
			Shape.add(n, Shape.rod(0.07, 0.045, tall, 7), Shape.mat(Color(0.85, 0.85, 0.75)), Vector3(0, tall * 0.5, 0))
			Shape.add(n, Shape.ball(0.24, 0.24, 9), _glow(hue, 1.6), Vector3(0, tall, 0))
			var lamp := OmniLight3D.new()
			lamp.light_color = hue
			lamp.light_energy = 1.6
			lamp.omni_range = 6.0
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 25.0
			lamp.position.y = tall + 0.4
			n.add_child(lamp)
		"relíquia":
			var gold := _glow(Color(0.95, 0.72, 0.25), 0.25)
			Shape.add(n, Shape.rod(0.05, 0.12, 0.14, 8), gold, Vector3(0, 0.07, 0))
			Shape.add(n, Shape.rod(0.12, 0.07, 0.1, 8), gold, Vector3(0, 0.19, 0))
			Shape.add(n, Shape.ball(0.045), _glow(Color(0.2, 0.8, 0.7), 1.0), Vector3(0, 0.27, 0))
	return n


func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := Shape.mat(color)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


## O que está voando até o jogador já saiu do chão: o jogo salvo conta como recolhido.
func flying() -> Array:
	return _flying.map(func(f: Dictionary) -> String: return f.kind)


func coin_depth() -> float:
	return Balance.MOEDA[mini(Game.coin_step, Balance.MOEDA.size() - 1)]


func is_last_coin() -> bool:
	return Game.coin_step >= Balance.MOEDA.size() - 1


func _place_coin() -> void:
	var a := Game.coin_step * 2.3
	var r := minf(Game.coin_step * 0.25, 0.9)
	_coin.position = Vector3(cos(a) * r, -coin_depth(), 0.35 + sin(a) * r)
	_coin.rotation = Vector3(0.4, 0, 0.5)


func _process(delta: float) -> void:
	_frame += 1
	for i in range(_items.size() - 1, -1, -1):
		if (i + _frame) % 6 != 0:
			continue
		var it := _items[i]
		var at: Vector3 = it.node.position
		if at.distance_to(player.position) > 5.0:
			continue
		# Enterrada: solta quando a terra em volta some. Cogumelo: quando some o chão dele.
		var under := Vector3(0, -0.3, 0) if it.kind == "cogumelo" else Vector3.ZERO
		if terrain.sample(at + under) < 110.0:
			_items.remove_at(i)
			taken[it.id] = true
			_flying.append({"node": it.node, "kind": it.kind, "from": it.node.position, "t": 0.0})
			Sfx.play("item", 0.3, 0.8)
	for i in range(_flying.size() - 1, -1, -1):
		var f := _flying[i]
		f.t += delta / 0.7
		var t: float = minf(f.t, 1.0)
		var n: Node3D = f.node
		var goal := player.camera.global_position + player.camera.global_basis * Vector3(0, -0.45, -0.3)
		n.position = (f.from as Vector3).lerp(goal, t * t * t) + Vector3.UP * sin(t * PI) * 0.6
		n.rotate_y(delta * 9.0)
		n.scale = Vector3.ONE * lerpf(1.25, 0.3, t * t)
		if t >= 1.0:
			_flying.remove_at(i)
			n.queue_free()
			Game.add_trinket(f.kind)
			Sfx.play("item", 0.5, 1.2)
			player.said.emit("%s: vale %s" % [Balance.TRALHAS[f.kind].nome, Game.reais(Game.trinket_price(f.kind) * Game.mult("preco"))], 2.0)
	# Exposta, ou tão perto que você passaria ao lado sem ver.
	var gap := _coin.position.distance_to(player.position + Vector3.UP * 0.8)
	if not _coin_busy and (gap < 1.7 or gap < 4.5 and terrain.sample(_coin.position) < 110.0):
		_drop_coin()


## Quase! A moeda pula, tilinta e some mais fundo.
func _drop_coin() -> void:
	if is_last_coin():
		if not done:   # a porta gigante chega na etapa 5
			done = true
			Game.changed.emit()
		return
	_coin_busy = true
	Sfx.play("moeda", 0.6)
	var at := _coin.position
	var tw := create_tween()
	tw.tween_property(_coin, "position:y", at.y + 0.5, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_coin, "rotation:x", TAU * 2.0, 0.6)
	tw.tween_property(_coin, "position:y", at.y - 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		Game.coin_step += 1
		_place_coin()
		_coin_busy = false
		Sfx.play("moeda", 0.25, 0.7)
		coin_fell.emit(coin_depth())
		Game.changed.emit())
