class_name Finds
extends Node3D
## Tralhas enterradas e a moeda.

signal coin_fell(depth: float)

var terrain: Terrain
var player: Player

var _items: Array[Dictionary] = []
var _flying: Array[Dictionary] = []
var _coin := Node3D.new()
var _coin_busy := false
var _frame := 0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for kind: String in Balance.TRALHAS:
		for i: int in Balance.TRALHAS[kind].qtd:
			# Mais perto do centro, onde o jogador cava.
			var flat := Vector2.from_angle(rng.randf() * TAU) * minf(absf(rng.randfn(0.0, 2.4)), 7.0)
			var at := Vector3(flat.x, -rng.randf_range(0.5, 14.5), flat.y)
			var n := _model(kind)
			add_child(n)
			n.position = at
			n.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)
			_items.append({"node": n, "kind": kind})
	var gold := Shape.mat(Color(1.0, 0.78, 0.2), 0.9)
	gold.emission_enabled = true
	gold.emission = Color(0.6, 0.38, 0.05)
	Shape.add(_coin, Shape.rod(0.11, 0.11, 0.025, 16), gold, Vector3.ZERO)
	add_child(_coin)
	_place_coin()


func _model(kind: String) -> Node3D:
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
	return n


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
		if terrain.sample(it.node.position) < 110.0 and it.node.position.distance_to(player.position) < 5.0:
			_items.remove_at(i)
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
			player.said.emit("%s: vale %s" % [Balance.TRALHAS[f.kind].nome, Game.reais(Balance.TRALHAS[f.kind].preco)], 2.0)
	if not _coin_busy and terrain.sample(_coin.position) < 110.0:
		_drop_coin()


## Quase! A moeda pula, tilinta e some mais fundo.
func _drop_coin() -> void:
	if is_last_coin():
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
