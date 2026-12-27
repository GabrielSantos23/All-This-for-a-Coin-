class_name Finds
extends Node3D
## Tralhas enterradas e a moeda.

signal coin_fell(depth: float)
signal discovered(id: int)
signal cornered(coin: Node3D)   # a moeda chegou à porta gigante

const SENSE := 7.0            # m para a ferramenta tremer perto de uma descoberta

var terrain: Terrain
var player: Player
var taken := {}               # id das tralhas já recolhidas

var done: bool:                # a moeda já passou pela porta
	get: return Game.ended

var _items: Array[Dictionary] = []
var _flying: Array[Dictionary] = []
var _wonders := {}             # descoberta ainda enterrada -> Node3D
var _sensed := {}
var _coin := Node3D.new()
var _coin_busy := false
var _coin_at := -1            # passo em que a moeda está desenhada
var _frame := 0
var _shaken: Array[AABB] = [AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)]   # onde cavaram desde a última conferência; ao abrir, vale o mundo todo
var _close: Array[Dictionary] = []   # as que estão perto do jogador


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21 + (Game.hole() - 1) * 7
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
				while terrain.is_solid_at_start(at) == false and at.y > -info.ate - 2.0:
					at.y -= 0.1
				turn = Vector3(0, turn.y, 0)
			elif not terrain.is_solid_at_start(at):
				at.y = -info.de - 1.0
				while not terrain.is_solid_at_start(at) and at.y > Terrain.BOTTOM:
					at.y -= 0.5
			if taken.has(id):
				continue
			var n := _model(kind, id)
			if kind != "cogumelo":   # enterradas ou no escuro: de longe ninguém as vê
				Models.shadeless(n)
				for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
					g.visibility_range_end = 25.0
			add_child(n)
			n.position = at
			n.rotation = turn
			_items.append({"node": n, "kind": kind, "id": id})
	terrain.changed.connect(func(at: Vector3, radius: float) -> void:
		_shaken.append(AABB(at, Vector3.ZERO).grow(radius + 1.0)))
	Models.put(_coin, "moeda", Vector3.ZERO)
	add_child(_coin)
	_place_coin()
	_coin.visible = not done
	for i in Texts.ACHADOS.size():
		if not Game.found.has(i):
			_wonders[i] = Models.put(self, "achado%d" % (i + 1), Texts.ACHADOS[i].lugar, i * 1.3, 1.3)


func _model(kind: String, id: int) -> Node3D:
	if kind != "cogumelo":
		return Models.make({"relíquia": "reliquia", "picolé": "picole", "galão": "galao"}.get(kind, kind))
	var green := id % 3 > 0
	var n := Models.make("cogumelo1" if green else "cogumelo2")
	n.scale = Vector3.ONE * (0.9 + (id % 5) * 0.22)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(0.25, 0.95, 0.75) if green else Color(0.6, 0.5, 1.0)
	lamp.light_energy = 1.3
	lamp.omni_range = 6.5
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 25.0
	lamp.position.y = 1.0
	n.add_child(lamp)
	return n


## O que está voando até o jogador já saiu do chão: o jogo salvo conta como recolhido.
func flying() -> Array:
	return _flying.map(func(f: Dictionary) -> String: return f.kind)


func coin_depth() -> float:
	return Balance.MOEDA[mini(Game.coin_step, Balance.MOEDA.size() - 1)]


func is_last_coin() -> bool:
	return Game.coin_step >= Balance.MOEDA.size() - 1


func _place_coin() -> void:
	_coin_at = Game.coin_step
	var a := Game.coin_step * 2.3
	var r := minf(Game.coin_step * 0.25, 0.9)
	_coin.position = Vector3(cos(a) * r, -coin_depth(), 0.35 + sin(a) * r)
	_coin.rotation = Vector3(0.4, 0, 0.5)
	if is_last_coin():   # em pé, no adro da porta
		_coin.position = Vector3(0, -coin_depth(), Gate.SPOT.z + 3.4)
		_coin.rotation = Vector3.ZERO


func _process(delta: float) -> void:
	_frame += 1
	# Uma volta a cada 6 quadros, para não perguntar por centenas de coisas enterradas e paradas.
	if _frame % 6 == 0:
		var here := player.position
		var moved := _shaken
		_shaken = []
		_close.clear()
		for it in _items:
			var p: Vector3 = it.node.position
			var check := absf(p.y - here.y) < 5.0
			for b in moved:
				check = check or b.has_point(p)
			if check:
				_close.append(it)
		_look_for_wonders()
	for i in range(_close.size() - 1, -1, -1):
		if (i + _frame) % 6 != 0:
			continue
		var it := _close[i]
		if not is_instance_valid(it.node):   # um amigo acabou de pegar
			continue
		var at: Vector3 = it.node.position
		var under := Vector3(0, -0.3, 0) if it.kind == "cogumelo" else Vector3.ZERO
		var open := terrain.sample(at + under) < 110.0
		if at.distance_to(player.position) > 5.0:
			if open:   # uma máquina cavou em volta: cai até o chão em vez de flutuar
				it.node.position.y = terrain.floor_below(at.x, at.z, at.y)
				it.loose = true
			continue
		# Enterrada: solta quando a terra em volta some. Cogumelo: quando some o chão dele.
		if open or it.has("loose") or Game.owned.has("ima_tralha") and at.distance_to(player.position) < 3.0:
			_items.erase(it)
			taken[it.id] = true
			if Net.on:
				Net.take.rpc(it.id)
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
			var info: Dictionary = Balance.TRALHAS[f.kind]
			player.said.emit("%s: mais %d litros no tanque" % [info.nome, info.litros] if info.has("litros") else "%s: vale %s" % [info.nome, Game.reais(Game.trinket_price(f.kind) * Game.mult("preco"))], 2.0)
	# Exposta, ou tão perto que você passaria ao lado sem ver.
	if _coin_at != Game.coin_step and not _coin_busy and not done:   # um amigo a espantou longe daqui
		_place_coin()
	var gap := _coin.position.distance_to(player.position + Vector3.UP * 0.8)
	if not done and not _coin_busy and (gap < 1.7 or gap < 4.5 and terrain.sample(_coin.position) < 110.0):
		_drop_coin()


## Quase! A moeda pula, tilinta e some mais fundo.
func _drop_coin() -> void:
	Feats.add("moeda")
	if is_last_coin():
		if Net.on:
			Net.finale.rpc()
		corner()
		return
	if Net.on:
		Net.flee.rpc(Game.coin_step)
	flee(Game.coin_step)


## A cena final, para todos na sala. Quem está longe é levado até lá.
func corner() -> void:
	if done:
		return
	Game.ended = true   # salvo já: quem sair no meio volta com a porta aberta
	Feats.add("fim")
	Game.save()
	if player.position.distance_to(_coin.position) > 9.0:
		player.position = Gate.SPOT + Vector3(-1.5 + Net.slot(), 0.1, 7.0)
		player.velocity = Vector3.ZERO
	cornered.emit(_coin)


func flee(step: int) -> void:
	if _coin_busy or step != Game.coin_step or is_last_coin():
		return
	_coin_busy = true
	Sfx.play("moeda", 0.6)
	var at := _coin.position
	var tw := create_tween()
	tw.tween_property(_coin, "position:y", at.y + 0.5, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_coin, "rotation:x", TAU * 2.0, 0.6)
	tw.tween_property(_coin, "position:y", at.y - 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		Game.coin_step = maxi(Game.coin_step, step + 1)
		_place_coin()
		_coin_busy = false
		Sfx.play("moeda", 0.25, 0.7)
		coin_fell.emit(coin_depth())
		Game.changed.emit())


## Quantas destas ainda há no buraco.
func left(kind: String) -> int:
	return _items.filter(func(it: Dictionary) -> bool: return it.kind == kind).size()


## Outra pessoa pegou esta tralha.
# shortcut: se duas pegarem no mesmo instante, as duas ganham; deixe o dono da sala decidir se isso render dinheiro demais.
func gone(id: int) -> void:
	taken[id] = true
	for i in _items.size():
		if _items[i].id == id:
			_items[i].node.queue_free()
			_items.remove_at(i)
			return


## Outra pessoa achou esta descoberta.
func shown(i: int, who: String) -> void:
	if not _wonders.has(i):
		return
	_wonders[i].queue_free()
	_wonders.erase(i)
	Game.found[i] = true
	Game.changed.emit()
	Game.save()
	player.said.emit("%s achou: %s. Já está na estante" % [who, Texts.ACHADOS[i].nome], 5.0)


func _look_for_wonders() -> void:
	for i: int in _wonders:
		var n: Node3D = _wonders[i]
		var gap := n.position.distance_to(player.position + Vector3.UP * 0.8)
		if gap < SENSE and not _sensed.has(i):
			_sensed[i] = true
			player.said.emit("Sua ferramenta tremeu. Tem algo esquisito a %s" % Game.metros(-n.position.y), 5.0)
			Sfx.play("moeda", 0.3, 0.5)
		var open := terrain.sample(n.position) < 110.0
		if gap < 2.2 or gap < 4.5 and open:
			_wonders.erase(i)
			_present(i, n)
			return
		if open:
			n.position.y = terrain.floor_below(n.position.x, n.position.z, n.position.y)


## Vem até a frente dos olhos, gira para ser admirada e vai para a estante.
func _present(i: int, n: Node3D) -> void:
	Game.found[i] = true
	Feats.add("achado")
	if Net.on:
		Net.find.rpc(i)
	Game.changed.emit()
	Game.save()
	discovered.emit(i)
	Sfx.play("compra", 0.6, 1.25)
	n.reparent(player.camera)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.9, 0.65)
	lamp.omni_range = 2.5
	lamp.light_energy = 0.9
	lamp.position = Vector3(0.3, 0.7, 0.7)
	n.add_child(lamp)
	var tw := create_tween()
	tw.tween_property(n, "position", Vector3(0, -0.28, -1.45), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(n, "rotation", Vector3(0.15, TAU * 1.5, 0), 3.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(n.queue_free)
