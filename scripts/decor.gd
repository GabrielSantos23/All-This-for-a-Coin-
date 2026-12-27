class_name Decor
extends Node3D
## Ruínas, casa do morador e pedras de minério no buraco. O que perde o chão cai até o próximo, e o que atrapalha a escavação some com E.

## Ruínas em cada salão da cidade: [modelo, x, z, giro]. Colunas e muros do terreno ficam de fora.
const RUINS := [
	["arco", 3.6, -1.2, 0.3], ["idolo", -5.6, 0.6, 1.5], ["coluna", -0.9, -5.0, 0.4], ["anfora", 2.4, 3.6, 0.0], ["anfora", 2.1, 4.4, 1.0], ["coluna", 4.7, 3.4, 2.0], ["anfora", -6.2, -0.4, 0.5],
]
## Cantos possíveis da casa do morador, no primeiro salão. O primeiro longe das máquinas vale.
const HOMES := [Vector3(3.6, -171.0, -5.5), Vector3(-5.5, -171.0, -3.75)]
const ORES := {"carvão": "carvao", "cobre": "cobre", "ferro": "ferro", "cristal": "cristal", "ouro": "ouro", "safira": "cristal", "âmbar": "cristal"}
const TINTS := {"safira": Color(0.25, 0.42, 1.0), "âmbar": Color(1.0, 0.6, 0.12)}
const PER_ORE := 170
const SLICE := 4.0         # m de cada fatia da busca
const REACH := 3.0
const FACING := 0.6        # só o que está à sua frente: não rouba o E do elevador nem do baú
const SETS := ["trilho", "escora"]   # saem todos de uma vez

var terrain: Terrain
var player: Player
var home := Vector3.INF
var resident: Npc

var _props: Array[Dictionary] = []   # {id, kind, node, falling}
var _count := 0            # o número de cada um vai no jogo salvo: peça nova entra no fim da fila
var _seen := {}            # o que E guardaria agora
var _ores := {}            # fatia -> [[MultiMesh, índice, lugar]]


func _ready() -> void:
	for h in Terrain.HALLS.size():
		for i in RUINS.size():
			if h == 0 and i in [2, 6] or h == 2 and i == 2:   # ali mora alguém; no último, fica a porta
				continue
			var r: Array = RUINS[i]
			var flip := -1.0 if h == 1 else 1.0
			_stand(r[0], Vector3(r[1] * flip, Terrain.HALLS[h].y + 0.8, r[2] * flip), r[3] + h * 1.3)
	_build_mine()
	_grow_jungle()
	_scatter_ores()
	_hang_ice()
	terrain.changed.connect(_on_dig)


## Chamado depois de restaurar as máquinas: o morador não se muda por causa de obra.
func settle(machines: Machines) -> void:
	home = HOMES[0]
	for at: Vector3 in HOMES:
		if machines.clear_of(at):
			home = at
			break
	home.y = terrain.floor_below(home.x, home.z, home.y + 1.5)
	var turn := 0.0 if home.x > 0.0 else PI / 2.0
	var nook := Models.put(self, "cantinho", home, turn)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.45, 2.1, 1.5)   # na frente dele, senão o rosto fica no escuro
	lamp.light_color = Color(1.0, 0.84, 0.62)
	lamp.light_energy = 0.7
	lamp.omni_range = 9.0
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 40.0
	nook.add_child(lamp)
	resident = Npc.make(self, "morador", home + Vector3(0.75, 0, 0.75).rotated(Vector3.UP, turn), turn, player, terrain)
	player.stations.append(resident)
	# Ninguém cava o chão dele.
	terrain.protected[self] = AABB(home - Vector3(2.0, 2.0, 2.0), Vector3(4.0, 2.4, 4.0))


func _stand(id: String, at: Vector3, turn: float) -> void:
	if not terrain.is_solid_at_start(at + Vector3.DOWN) or terrain.is_solid_at_start(at):   # caiu num muro
		return
	at.y = terrain.floor_below(at.x, at.z, at.y)
	var n := Models.put(self, id, at, turn)
	if id != "arco":
		Shape.solid(n, Vector3(0.75, 2.0, 0.75) if id != "anfora" else Vector3(0.6, 1.0, 0.6), Vector3(0, 1.0 if id != "anfora" else 0.5, 0))
	else:
		for x: float in [-1.3, 1.3]:
			Shape.solid(n, Vector3(0.7, 2.4, 0.7), Vector3(x, 1.2, 0))
	_prop(id, n)


func _prop(kind: String, n: Node3D) -> void:
	if Game.cleared.has(_count):   # já guardaram em outro dia
		n.queue_free()
	else:
		_props.append({"id": _count, "kind": kind, "node": n, "falling": false})
	_count += 1


## Pontos sorteados dentro dos veios: aparecem quando a terra em volta some.
func _scatter_ores() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var places := {}
	for k: String in ORES:
		places[k] = [] as Array[Transform3D]
	var missing := places.size()
	for i in 50000:
		if missing == 0:
			break
		var at := Vector3(rng.randf_range(-7.4, 7.4), rng.randf_range(-198.0, -15.5), rng.randf_range(-7.4, 7.4))
		var kind: String = Terrain.KINDS[terrain.kind_at(at)]
		if not places.has(kind) or places[kind].size() >= PER_ORE or terrain.sample(at) < 128.0:
			continue
		var turn := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(0.9, 1.7))
		places[kind].append(Transform3D(turn, at))
		missing -= int(places[kind].size() == PER_ORE)
	for k: String in places:
		var mm := Models.many(self, ORES[k], places[k])
		if TINTS.has(k):
			var glow := Models.toon(TINTS[k])
			glow.emission_enabled = true
			glow.emission = TINTS[k]
			glow.emission_energy_multiplier = 0.6
			mm.material_override = glow
		_track(mm, places[k])


## Some quando cavam o lugar onde está preso.
func _track(mm: MultiMeshInstance3D, places: Array[Transform3D]) -> void:
	mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in places.size():
		var at: Vector3 = places[i].origin
		_ores.get_or_add(int(-at.y / SLICE), []).append([mm.multimesh, i, at])


func _build_mine() -> void:
	var floor_y := Terrain.MINE.position.y
	var z := Terrain.MINE.get_center().z
	for i in 14:
		_prop("trilho", Models.put(self, "trilho", Vector3(-6.5 + i, floor_y, z)))
	for i in 5:
		var frame := Models.put(self, "escora", Vector3(-6.0 + i * 3.0, floor_y, z))
		if i % 2 == 1:
			var lamp := _lamp(Color(1.0, 0.72, 0.35), 6.0)
			lamp.position.y = 1.7
			frame.add_child(lamp)
		_prop("escora", frame)
	var cart := Models.put(self, "vagonete", Vector3(1.6, floor_y + 0.13, z), 0.04)
	Shape.solid(cart, Vector3(1.3, 1.0, 0.9), Vector3(0, 0.5, 0))
	_prop("vagonete", cart)
	var beast: Vector3 = Terrain.ROOMS[7][0]
	var mammoth := Models.put(self, "mamute", beast + Vector3(0.5, 0, -0.9), 0.9)
	Shape.solid(mammoth, Vector3(1.6, 2.4, 3.0), Vector3(0, 1.2, 0))
	_prop("mamute", mammoth)
	var cold := _lamp(Color(0.6, 0.85, 1.0), 8.0)
	cold.position = beast + Vector3(1.4, 3.0, 1.0)
	add_child(cold)


func _lamp(color: Color, reach: float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = 2.0
	lamp.omni_range = reach
	lamp.light_cull_mask = ~2
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 28.0
	return lamp


## Cogumelos gigantes da selva: quem cai em cima quica. O sorteio olha o terreno original, para cavar não mudar os lugares.
func _grow_jungle() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var spots: Array[Vector3] = []
	for i in 4000:
		if spots.size() >= 16:
			break
		var at := Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(-155.0, -124.0), rng.randf_range(-6.0, 6.0))
		if Vector2(at.x - Ladder.AT.x, at.z - Ladder.AT.z).length() < 2.6 or terrain.is_solid_at_start(at):
			continue
		while at.y >= -156.0 and not terrain.is_solid_at_start(at):
			at.y -= 0.1
		if at.y < -156.0 or Terrain.den_box(3, Vector3(-3.5, -1.0, 0), Vector3(3.5, 4.0, 9.0)).has_point(at) or terrain.is_solid_at_start(at + Vector3.UP * 4.0) or terrain.is_solid_at_start(at + Vector3.UP * 2.0) or spots.any(func(s: Vector3) -> bool: return s.distance_to(at) < 3.6):
			continue
		spots.append(at)
		at.y = terrain.floor_below(at.x, at.z, at.y + 0.6)
		var size := rng.randf_range(0.8, 1.4)
		var n := Models.put(self, "trampolim", at + Vector3.DOWN * 0.1, rng.randf() * TAU, size)
		var cap := Shape.solid(n, Vector3(1.9, 0.5, 1.9), Vector3(0, 1.3, 0))
		cap.add_to_group("trampolim")
		if spots.size() % 2 == 0:
			var lamp := _lamp(Color(0.6, 0.5, 1.0), 8.0)
			lamp.position.y = 2.4
			n.add_child(lamp)
		_prop("trampolim", n)


## Estalactites nos tetos da geleira.
func _hang_ice() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var places: Array[Transform3D] = []
	for i in 3000:
		if places.size() >= 90:
			break
		var at := Vector3(rng.randf_range(-6.8, 6.8), rng.randf_range(-116.0, -83.0), rng.randf_range(-6.8, 6.8))
		if terrain.sample(at) >= 100.0:
			continue
		while terrain.sample(at) < 135.0 and at.y < -81.0:
			at.y += 0.1
		if terrain.sample(at) >= 128.0:
			places.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.5, 1.2)), at))
	_track(Models.many(self, "pingente", places), places)


func _on_dig(at: Vector3, radius: float) -> void:
	for slice in range(int((-at.y - radius) / SLICE), int((-at.y + radius) / SLICE) + 1):
		var row: Array = _ores.get(slice, [])
		for i in range(row.size() - 1, -1, -1):
			if at.distance_squared_to(row[i][2]) < radius * radius and terrain.sample(row[i][2]) < 90.0:
				(row[i][0] as MultiMesh).set_instance_transform(row[i][1], Transform3D(Basis.from_scale(Vector3.ZERO), row[i][2]))
				row.remove_at(i)
	for p in _props:
		var n: Node3D = p.node
		if not p.falling and at.distance_to(n.position) < radius + 1.0:
			_drop(p)


# shortcut: olha só o centro da base; troque por quatro cantos se alguma ruína ficar torta no ar.
func _drop(p: Dictionary) -> void:
	var n: Node3D = p.node
	var ground := terrain.floor_below(n.position.x, n.position.z, n.position.y + 0.3)
	if ground > n.position.y - 0.25:
		return
	p.falling = true
	var tw := n.create_tween()   # morre junto, se guardarem no meio da queda
	tw.tween_property(n, "position:y", ground, sqrt((n.position.y - ground) / 5.0)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		p.falling = false
		_drop(p))


func _middle(p: Dictionary) -> Vector3:
	return p.node.position + Vector3.UP * (0.1 if p.kind == "trilho" else (0.5 if p.kind in ["vagonete", "anfora"] else 1.2))


## Responde a E como as bancas: vale o objeto para onde você olha.
func in_reach(at: Vector3) -> bool:
	_seen = {}
	var best := FACING
	for p in _props:
		if at.distance_to(p.node.position) > REACH:
			continue
		var facing := (_middle(p) - player.camera.global_position).normalized().dot(-player.camera.global_basis.z)
		if facing > best:
			best = facing
			_seen = p
	return not _seen.is_empty()


func center(_at: Vector3) -> Vector3:
	return _middle(_seen)


func prompt() -> Array:
	return [Texts.GUARDAR[_seen.kind][0], true]


func use() -> void:
	var kind: String = _seen.kind
	var ids := PackedInt32Array()
	for p in _props:
		if p == _seen or kind in SETS and p.kind == kind:
			ids.append(p.id)
	if Net.on:
		Net.clear.rpc(ids)
	clear(ids)
	player.said.emit(Texts.GUARDAR[kind][1], 3.0)
	Game.save()


## Some com poeira, para todos na sala.
func clear(ids: PackedInt32Array) -> void:
	for i in range(_props.size() - 1, -1, -1):
		var p := _props[i]
		if p.id not in ids:
			continue
		_props.remove_at(i)
		Game.cleared[p.id] = true
		var n: Node3D = p.node
		for c: CollisionShape3D in n.find_children("*", "CollisionShape3D", true, false):
			c.set_deferred("disabled", true)
		if p.id == ids[0]:
			player.fx.hit(_middle(p), Vector3.UP, Color(0.6, 0.52, 0.42), 1.0)
			if n.position.distance_to(player.position) < 15.0:
				Sfx.play("item", 0.5, 0.7)
		var tw := n.create_tween()
		tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_callback(n.queue_free)


## Alguma ruína no ar? Só para os testes.
func floating() -> int:
	return _props.filter(func(p: Dictionary) -> bool: return not p.falling and terrain.floor_below(p.node.position.x, p.node.position.z, p.node.position.y + 0.3) < p.node.position.y - 0.5).size()
