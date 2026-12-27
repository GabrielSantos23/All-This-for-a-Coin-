class_name Crew
extends Node3D
## O que se faz em grupo: pedregulhos de duas pessoas, a corda que puxa um amigo e a corrida de 2 minutos.

signal said(text: String, seconds: float)
signal broken(value: float)
signal raced(text: String)

const FIRST := 9000          # em Game.cleared: o pedregulho 0 já foi quebrado
const ROCKS := [Vector3(5.4, -12.0, -1.5), Vector3(-5.2, -34.0, 0.5), Vector3(5.2, -49.0, -5.0), Vector3(-5.4, -69.0, 4.6), Vector3(5.4, -100.0, 0.0), Vector3(-5.2, -117.0, 3.0), Vector3(5.2, -147.0, -4.0)]
const ROPE := 40.0           # m de corda

var terrain: Terrain
var player: Player
var race := -1.0             # s que faltam; -1 = não há corrida
var scores := {}             # id -> kg
var champion := 0            # quem ganhou a última

var _rocks := {}             # número -> Node3D
var _cracks := {}            # número -> golpes em dupla
var _beats := {}             # número -> {id: quando bateu}; só o dono olha
var _start_kg := 0.0
var _count := 0.0            # contagem regressiva
var _tell := 0.0
var _pulls := {}             # quem puxa -> quem é puxado
var _lines := {}             # quem puxa -> MeshInstance3D
var _watch: Spot
var _hand: Node3D            # ponteiro do relógio


func _ready() -> void:
	player.targets.append(self)
	for i in ROCKS.size():
		if Game.cleared.has(FIRST + i):
			continue
		var n := Models.put(self, "pedregulho", ROCKS[i], atan2(-ROCKS[i].x, -ROCKS[i].z))
		Shape.solid(n, Vector3(1.5, 1.7, 1.5), Vector3(0, 0.9, 0))
		for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
			g.visibility_range_end = 30.0
		_rocks[i] = n
	var clock := Models.put(self, "largada", Vector3(10.4, 0, 1.2), -PI / 2.0)
	Shape.solid(clock, Vector3(0.8, 1.8, 0.8), Vector3(0, 0.9, 0))
	_hand = clock.find_child("ponteiro*", true, false)
	Station.plate(clock, "CORRIDA", Vector3(0, 2.15, 0), 0.0026)
	_watch = Spot.make(self, player, Vector3(9.9, 1.2, 1.2), "", _ask_race)


func _process(delta: float) -> void:
	for i: int in _rocks:   # cavaram embaixo: cai até o chão
		if Engine.get_process_frames() % 12 == i:
			var n: Node3D = _rocks[i]
			var low := terrain.floor_below(n.position.x, n.position.z, n.position.y + 0.5)
			if low < n.position.y - 0.2:
				create_tween().tween_property(n, "position:y", low, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_run(delta)
	if Input.is_action_just_pressed("rope") and player._free():
		throw_rope()
	elif not Input.is_action_pressed("rope"):
		drop_rope()
	_draw_ropes()
	_watch.ok = race < 0.0 and _count <= 0.0
	var best: float = Feats.counts.get("corrida_kg", 0.0)
	_watch.text = "Corrida em andamento" if not _watch.ok else ("Começar corrida de 2 minutos" if best <= 0.0 else "Começar corrida de 2 minutos. Seu recorde: %s kg" % Game.milhar(best))


# ---------------------------------------------------------------- pedregulhos

func struck(from: Vector3, dir: Vector3, reach: float) -> bool:
	for i: int in _rocks:
		if not Events._touches(from, dir, reach, _rocks[i].position + Vector3.UP * 0.95, 1.05):
			continue
		player.fx.hit(from + dir * minf(reach, from.distance_to(_rocks[i].position + Vector3.UP * 0.95) - 0.9), -dir, Color("8592b8"), 0.3)
		Sfx.play("pedra", 0.5, 0.8)
		if Net.people.size() < 2:
			said.emit("Esta só sai com duas pessoas batendo juntas. Ou com dinamite", 3.5)
		elif Net.guest:
			Net.heave.rpc_id(1, i, false)
		else:
			heave(i, multiplayer.get_unique_id())
		return true
	return false


## Alguém bateu na pedra `i`. Vale quando outra pessoa bate quase junto; `alone` é a dinamite.
func heave(i: int, who: int, alone := false) -> void:
	if not _rocks.has(i):
		return
	var now := Time.get_ticks_msec() * 0.001
	var beat: Dictionary = _beats.get_or_add(i, {})
	beat[who] = now
	var pair := beat.keys().any(func(id: int) -> bool: return id != who and now - beat[id] <= Balance.PEDREGULHO.junto)
	if pair:
		beat.clear()
		cracked(i, _cracks.get(i, 0) + 1)
		if Net.on:
			Net.cracked.rpc(i, _cracks[i])
	elif not alone:
		return
	if alone or _cracks[i] >= Balance.PEDREGULHO.golpes:
		var value: float = Balance.chest_value(-ROCKS[i].y) * Balance.PEDREGULHO.premio * Game.mult("premio")
		Game.earn(value)
		if Net.on:
			Net.boulder.rpc(i, value)
		shatter(i, value)
		Game.save()


## Um golpe em dupla: a pedra encolhe um pouco.
func cracked(i: int, n: int) -> void:
	if not _rocks.has(i):
		return
	_cracks[i] = n
	Sfx.play("pancada", 0.6, 0.6)
	var rock: Node3D = _rocks[i]
	rock.scale = Vector3.ONE * 1.12
	create_tween().tween_property(rock, "scale", Vector3.ONE * (1.0 - 0.06 * n), 0.2)
	if rock.position.distance_to(player.position) < 8.0:
		said.emit("Juntos! Faltam %d" % (Balance.PEDREGULHO.golpes - n) if n < Balance.PEDREGULHO.golpes else "Rachou!", 1.5)


func shatter(i: int, value: float) -> void:
	if not _rocks.has(i):
		return
	var at: Vector3 = _rocks[i].position + Vector3.UP
	Game.cleared[FIRST + i] = true
	_rocks[i].queue_free()
	_rocks.erase(i)
	player.fx.boom(at)
	Sfx.play("recorde", 0.5)
	if player.position.distance_to(at) < 12.0:
		Feats.add("pedregulho")
	broken.emit(value)


## Dinamite quebra pedregulho sozinha: ninguém depende de um amigo.
func blast(at: Vector3) -> void:
	for i: int in _rocks.keys():
		if _rocks[i].position.distance_to(at) < 3.5:
			if Net.guest:
				Net.heave.rpc_id(1, i, true)
			else:
				heave(i, multiplayer.get_unique_id(), true)


# ---------------------------------------------------------------- corda

## O amigo mais perto, mais baixo que você e ao alcance da corda; 0 = ninguém.
func below() -> int:
	var best := 0
	for id: int in Net.avatars:
		var gap: Vector3 = Net.avatars[id].goal - player.position
		if gap.y < -1.5 and gap.length() < ROPE and Net.avatars[id].limp <= 0.0 and (best == 0 or gap.length() < Net.avatars[best].goal.distance_to(player.position)):
			best = id
	return best


func throw_rope() -> void:
	var id := below()
	if id == 0:
		said.emit("Ninguém para puxar. A corda é para um amigo mais embaixo" if Net.people.size() > 1 else "A corda é para puxar amigos. Abra uma sala no menu", 3.0)
		return
	Sfx.play("corda", 0.6)
	Net.rope.rpc(id)
	pull(multiplayer.get_unique_id(), id)


func drop_rope() -> void:
	if _pulls.has(multiplayer.get_unique_id()):
		Net.rope.rpc(0)
		pull(multiplayer.get_unique_id(), 0)


## `who` puxa `id`; 0 = soltou.
func pull(who: int, id: int) -> void:
	if id == 0:
		_pulls.erase(who)
		if player.tow == who:
			player.tow = 0
	else:
		_pulls[who] = id
		if id == multiplayer.get_unique_id() and player._free():
			player.tow = who
			player.towed = 0.0
			said.emit("%s está puxando você. Espaço solta a corda" % Net.people[who].nome, 4.0)


func _draw_ropes() -> void:
	for who: int in _lines.keys():
		if not _pulls.has(who):
			_lines[who].queue_free()
			_lines.erase(who)
	for who: int in _pulls.keys():
		var a := _chest(who)
		var b := _chest(_pulls[who])
		if a == Vector3.INF or b == Vector3.INF or a.distance_to(b) > ROPE + 5.0:
			_pulls.erase(who)
			continue
		if not _lines.has(who):
			_lines[who] = Shape.add(self, Shape.rod(0.03, 0.03, 1.0, 6), Shape.mat(Color("c79a5e")), Vector3.ZERO)
		var way := b - a
		if way.length() > 0.1:
			_lines[who].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, way.normalized())) * Basis.from_scale(Vector3(1, way.length(), 1)), (a + b) / 2.0)


func _chest(id: int) -> Vector3:
	if id == multiplayer.get_unique_id():
		return player.position + Vector3.UP * 1.0
	return Net.avatars[id].position + Vector3.UP * 1.0 if Net.avatars.has(id) else Vector3.INF


# ---------------------------------------------------------------- corrida

func _ask_race() -> void:
	if Net.guest:
		Net.race_ask.rpc_id(1)
	else:
		call_race()


## Só o dono dá a largada.
func call_race() -> void:
	if race >= 0.0 or _count > 0.0:
		return
	if Net.on:
		Net.race_go.rpc()
	go()


func go() -> void:
	_count = 5.0
	race = -1.0
	scores = {}
	champion = 0
	said.emit("Corrida! Quem cavar mais em 2 minutos ganha. Vá para o buraco", 5.0)
	Sfx.play("embalo", 0.5)


func _run(delta: float) -> void:
	if _count > 0.0:
		var before := ceili(_count)
		_count -= delta
		if _count <= 0.0:
			race = Balance.CORRIDA
			_start_kg = Game.dug_kg
			raced.emit("Valendo!")
			Sfx.play("recorde", 0.5)
		elif ceili(_count) != before and before <= 4:
			Sfx.play("clique", 0.5, 1.2)
		return
	if race < 0.0:
		return
	race -= delta
	_hand.rotation.z = -TAU * (1.0 - race / Balance.CORRIDA)
	scores[multiplayer.get_unique_id()] = Game.dug_kg - _start_kg
	_tell -= delta
	if _tell <= 0.0 and Net.on:
		_tell = 0.5
		Net.tally.rpc(Game.dug_kg - _start_kg)
	if race < 0.0:
		_finish()


func _finish() -> void:
	race = -1.0
	_hand.rotation.z = 0.0
	if Net.on:
		Net.tally.rpc(Game.dug_kg - _start_kg)
		await get_tree().create_timer(0.6).timeout   # a última conta dos outros ainda está vindo
	var mine: float = scores.get(multiplayer.get_unique_id(), 0.0)
	var record: bool = mine > Feats.counts.get("corrida_kg", 0.0)
	Feats.reach("corrida_kg", mine)
	Feats.add("corrida")
	if scores.size() < 2:
		raced.emit("%s kg!%s" % [Game.milhar(mine), "\nRecorde seu" if record else ""])
		return
	var order := ranking()
	champion = order[0]
	raced.emit("%s ganhou!\n%s kg" % ["Você" if champion == multiplayer.get_unique_id() else Net.people.get(champion, {}).get("nome", "Alguém"), Game.milhar(scores[champion])])


func ranking() -> Array:
	var ids := scores.keys()
	ids.sort_custom(func(a: int, b: int) -> bool: return scores[a] > scores[b])
	return ids


## O que o placar do canto mostra.
func status() -> String:
	if _count > 0.0:
		return "Corrida em %d" % ceili(_count)
	if race < 0.0:
		return ""
	var lines := PackedStringArray(["Corrida: %d:%02d" % [int(race) / 60, int(race) % 60]])
	for id: int in ranking():
		lines.append("%s: %s kg" % ["Você" if id == multiplayer.get_unique_id() else str(Net.people.get(id, {}).get("nome", "Alguém")), Game.milhar(scores[id])])
	return "\n".join(lines)
