class_name Sacks
extends Node3D
## Sacos largados com o que havia na mochila. Atrapalham de verdade até alguém pegar. Quem decide é o dono da sala.

const MOST := 40
const REACH := 2.6

var terrain: Terrain
var player: Player
var all := {}                # número -> Sack
var _next := 1


## Q: tudo que está na mochila vira um saco à sua frente.
func drop() -> void:
	if Game.load_kg() < 0.5 and Game.trinkets.is_empty():
		player.said.emit("A mochila está vazia", 2.0)
		return
	if all.size() >= MOST:
		player.said.emit("Já há %d sacos largados. Venda alguns antes" % MOST, 3.0)
		return
	var at := player.position + Vector3.UP * 0.3
	var ahead := at - player.basis.z * 1.3
	if clear_way(at + Vector3.UP * 0.4, ahead + Vector3.UP * 0.4):
		at = ahead
	Sfx.play("queda", 0.4, 0.8)
	var cargo := Game.take_load()
	if Net.guest:
		Net.sack_drop.rpc_id(1, cargo, at)
	else:
		add(cargo, at)


## Sem parede no meio; senão o saco cairia do outro lado dela.
func clear_way(from: Vector3, to: Vector3) -> bool:
	for i in 9:
		if is_solid(from.lerp(to, i / 8.0)):
			return false
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1, [player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## O terreno vale até longe, onde a colisão pode não estar pronta. As salas secretas ficam fora da grade dele.
func is_solid(p: Vector3) -> bool:
	return terrain.sample(p) >= 128.0 and not Hideout.holds(p)


func add(cargo: Dictionary, at: Vector3) -> void:
	_next += 1
	show_sack(_next, cargo, at)
	if Net.on:
		Net.sack.rpc(_next, cargo, at)


## Tira do saco o que cabe em `room` kg, com todas as tralhas. O resto fica.
func pour(id: int, room: float) -> Dictionary:
	if not all.has(id):   # outra pessoa pegou antes
		return {}
	var s: Sack = all[id]
	var part := minf(room / maxf(Game.weight(s.cargo.mochila), 0.01), 1.0)
	var got := {"mochila": {}, "tralhas": s.cargo.tralhas}
	var left := {"mochila": {}, "tralhas": {}}
	for k: String in s.cargo.mochila:
		got.mochila[k] = s.cargo.mochila[k] * part
		if part < 1.0:
			left.mochila[k] = s.cargo.mochila[k] - got.mochila[k]
	var at := s.position
	show_sack(id, left, at)
	if Net.on:
		Net.sack.rpc(id, left, at)
	return got


## Cria, muda ou, se não sobrou nada, tira o saco. Repetir a mesma mensagem não muda nada.
func show_sack(id: int, cargo: Dictionary, at: Vector3) -> void:
	if cargo.mochila.is_empty() and cargo.tralhas.is_empty():
		if all.has(id):
			player.stations.erase(all[id])
			if player.near == all[id]:
				player.near = null
			all[id].queue_free()
			all.erase(id)
		return
	if not all.has(id):
		var s := Sack.new()
		s.id = id
		s.sacks = self
		s.position = at
		s.cargo = cargo
		all[id] = s
		add_child(s)
		player.stations.append(s)
	all[id].fill(cargo)


## Saco entre os olhos e a terra: não se cava através dele.
func blocks(from: Vector3, dir: Vector3, reach: float) -> bool:
	return all.values().any(func(s: Sack) -> bool: return s.solid and not Geometry3D.segment_intersects_sphere(from, from + dir * reach, s.position + Vector3.UP * s.size * 0.42, s.size * 0.45).is_empty())


func state() -> Dictionary:
	var d := {}
	for id: int in all:
		d[id] = [all[id].cargo.duplicate(true), all[id].position]
	return d


func restore(d: Dictionary) -> void:
	for id: int in d:
		_next = maxi(_next, id)
		show_sack(id, Game.clean_cargo(d[id][0]), d[id][1])
