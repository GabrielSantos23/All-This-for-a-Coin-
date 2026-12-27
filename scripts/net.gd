extends Node
## Sala com amigos. Quem abre é o dono: o buraco, o dinheiro e as máquinas são dele. O código da sala é o endereço dele escrito em letras.
## O terreno não tem dono: cada um cava na hora e avisa os outros, e como um ponto só diminui, todos chegam ao mesmo buraco.

signal changed
signal said(text: String, seconds: float)

const PORT := 24565
const TRIES := 8             # portas seguintes, se a primeira estiver ocupada
const MOST := 5              # pessoas na sala
const VERSION := 12
const LETTERS := "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"   # sem 0, 1, I e O, que se confundem
const MAX_WORLD := 16000000  # bytes de um buraco recebido
const POSE_EVERY := 0.05

var on := false
var guest := false
var people := {}             # id -> {nome, cor, chapeu}
var avatars := {}            # id -> Avatar
var main: Node3D
var world := {}              # buraco recebido do dono, até o jogo abrir
var state := ""              # "", "abrindo", "aberta", "procurando", "dentro"
var problem := ""
var code := ""
var internet := false        # o roteador abriu a porta
var reload := func() -> void: get_tree().reload_current_scene()   # os testes trocam

var _port := PORT
var _targets: Array[String] = []
var _patience := 0.0
var _router: Thread
var _upnp: UPNP
var _late: Array[Callable] = []   # chegou enquanto o buraco ainda abria
var news := ""               # aviso para mostrar quando o próximo buraco abrir
var _moving := false         # o dono tapou o buraco e o novo ainda não chegou a todos
var _dirty := false
var _pose_in := 0.0
var _state_in := 0.0


func _ready() -> void:
	_unplug()
	process_mode = PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_left)
	multiplayer.connected_to_server.connect(func() -> void:
		_patience = 15.0
		hello.rpc_id(1, VERSION, me()))
	multiplayer.connection_failed.connect(_next_target)
	multiplayer.server_disconnected.connect(func() -> void: leave("A sala fechou. Você voltou para o seu buraco"))
	Game.changed.connect(func() -> void: _dirty = true)
	Feats.earned.connect(func(id: String) -> void:
		if on:
			trophy.rpc(id))


func me() -> Dictionary:
	return {"nome": Game.nick if Game.nick != "" else "Sem nome", "cor": Game.shirt, "chapeu": Game.hat if Avatar.hat_open(Game.hat) else 0, "macacao": Game.pants, "barba": Game.beard, "oculos": Game.glasses}


# ---------------------------------------------------------------- código da sala

## 4 bytes da internet, 4 da rede de casa, 1 da porta e 1 de conferência: 16 letras.
static func encode(public: String, home: String, port: int) -> String:
	var b := PackedByteArray()
	for ip: String in [public, home]:
		for part in (ip if ip.is_valid_ip_address() else "0.0.0.0").split("."):
			b.append(int(part))
	b.append(port - PORT)
	b.append(_sum(b))
	var bits := 0
	var held := 0
	var text := ""
	for v in b:
		held = (held << 8) | v
		bits += 8
		while bits >= 5:
			bits -= 5
			text += LETTERS[(held >> bits) & 31]
		held &= (1 << bits) - 1
	return "-".join([text.substr(0, 4), text.substr(4, 4), text.substr(8, 4), text.substr(12, 4)])


static func _sum(b: PackedByteArray) -> int:
	var s := 7
	for v in b:
		s = (s * 31 + v) & 255
	return s


## [[endereço, ...], porta], ou vazio se o código não existe. Aceita também um IP escrito direto.
static func decode(raw: String) -> Array:
	var text := raw.strip_edges().to_upper()
	if text.is_valid_ip_address() and "." in text:
		return [[text], PORT]
	text = text.replace("-", "").replace(" ", "")
	if text.length() != 16:
		return []
	var b := PackedByteArray()
	var bits := 0
	var held := 0
	for c in text:
		var v := LETTERS.find(c)
		if v < 0:
			return []
		held = (held << 5) | v
		bits += 5
		if bits >= 8:
			bits -= 8
			b.append((held >> bits) & 255)
			held &= (1 << bits) - 1
	if _sum(b.slice(0, 9)) != b[9] or b[8] >= TRIES:
		return []
	var list: Array = []
	for at: int in [4, 0]:   # a rede de casa responde mais rápido
		var ip := "%d.%d.%d.%d" % [b[at], b[at + 1], b[at + 2], b[at + 3]]
		if ip != "0.0.0.0":
			list.append(ip)
	return [list, PORT + b[8]]


static func is_home(ip: String) -> bool:
	return ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172.") and int(ip.get_slice(".", 1)) in range(16, 32)


static func home_address() -> String:
	var best := "127.0.0.1"
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168."):
			return ip
		if is_home(ip) or best == "127.0.0.1" and "." in ip and not ip.begins_with("127.") and not ip.begins_with("169.254."):
			best = ip
	return best


# ---------------------------------------------------------------- abrir, entrar e sair

func host(ask_router := true) -> void:
	problem = ""
	var peer := ENetMultiplayerPeer.new()
	_port = PORT
	while peer.create_server(_port, MOST - 1) != OK:
		_port += 1
		if _port >= PORT + TRIES:
			problem = "Não deu para abrir a sala. Feche outras salas neste computador"
			changed.emit()
			return
	multiplayer.multiplayer_peer = peer
	on = true
	guest = false
	people = {1: me()}
	main.terrain.share = true
	internet = false
	code = encode("", home_address(), _port)
	state = "aberta"
	if ask_router:
		state = "abrindo"
		_router = Thread.new()
		_router.start(_open_router.bind(_port))
	Game.halt(Game.busy)
	changed.emit()


## Pede ao roteador uma porta para a internet. Demora uns segundos, por isso roda em outra thread.
func _open_router(port: int) -> void:
	var u := UPNP.new()
	var address := ""
	if u.discover(2500, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		if u.add_port_mapping(port, port, "All This for a Coin", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS:
			address = u.query_external_address()
	_router_done.call_deferred(u, address)


func _router_done(u: UPNP, address: String) -> void:
	if _router:
		_router.wait_to_finish()
		_router = null
	if not on or guest:   # fecharam a sala enquanto o roteador pensava
		u.delete_port_mapping(_port, "UDP")
		return
	_upnp = u
	# Provedor que divide um IP entre várias casas (100.64 a 100.127) não deixa ninguém entrar.
	var split := address.begins_with("100.") and int(address.get_slice(".", 1)) in range(64, 128)
	internet = address.is_valid_ip_address() and "." in address and not is_home(address) and not split
	code = encode(address if internet else "", home_address(), _port)
	state = "aberta"
	changed.emit()


func join(text: String) -> void:
	var found := decode(text)
	if found.is_empty():
		problem = "Esse código não existe. Confira as 16 letras com quem abriu a sala"
		changed.emit()
		return
	problem = ""
	_targets.assign(found[0])
	_port = found[1]
	state = "procurando"
	changed.emit()
	_next_target()


func _next_target() -> void:
	if state != "procurando":
		return
	_unplug()
	if _targets.is_empty():
		state = ""
		problem = "Ninguém respondeu. A sala está aberta e com lugar? Se vocês estão em casas diferentes, o roteador de lá pode estar bloqueando"
		changed.emit()
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(_targets.pop_front(), _port) != OK:
		_next_target()
		return
	multiplayer.multiplayer_peer = peer
	_patience = 5.0


func cancel() -> void:
	_targets.clear()
	state = ""
	_unplug()
	changed.emit()


func _unplug() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


## Sai da sala. O convidado volta para o próprio buraco.
func leave(why := "") -> void:
	news = why if guest else ""
	var was_guest := guest
	close()
	if was_guest:
		Game.halt(false)
		reload.call()
	else:
		Game.halt(Game.busy)
	changed.emit()


## Solta a rede sem mexer na cena.
func close() -> void:
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	_unplug()
	if _router:
		_router.wait_to_finish()
		_router = null
	if _upnp:
		_upnp.delete_port_mapping(_port, "UDP")
		_upnp = null
	for id: int in avatars:
		if is_instance_valid(avatars[id]):
			avatars[id].queue_free()
	avatars = {}
	people = {}
	world = {}
	_late.clear()
	on = false
	guest = false
	state = ""
	if is_instance_valid(main):
		main.terrain.share = false
		Game.changed.emit()   # os preços voltam ao normal


## O jogo abriu (ou reabriu): liga o terreno e mostra quem está na sala.
func enter(scene: Node3D) -> void:
	main = scene
	main.terrain.share = on
	main.terrain.carved.connect(func(at: Vector3, radius: float, cells: PackedInt32Array, values: PackedByteArray) -> void:
		if on:
			dug.rpc(at, radius, cells, values))
	avatars = {}
	if not on:
		return
	for id: int in people:
		_spawn(id)
	for c in _late:
		c.call()
	_late.clear()
	if _moving:
		await get_tree().create_timer(0.5).timeout   # o que as visitas cavaram no buraco velho ainda está chegando
		_moving = false
		if on and not guest:
			renew.rpc(_packed_world(), people)


func _spawn(id: int) -> void:
	if id == multiplayer.get_unique_id() or not is_instance_valid(main) or avatars.has(id):
		return
	var a := Avatar.new()
	a.look = people[id]
	a.goal = Ladder.EXIT
	a.position = a.goal
	main.add_child(a)
	avatars[id] = a


func _left(id: int) -> void:
	if not people.has(id):
		return
	said.emit("%s saiu da sala" % people[id].nome, 4.0)
	people.erase(id)
	Game.changed.emit()   # os preços baixam
	if avatars.has(id):
		avatars[id].queue_free()
		avatars.erase(id)
	changed.emit()


## Onde cada pessoa está, inclusive você. As máquinas usam para não esmagar ninguém.
func bodies() -> Array[Vector3]:
	var all: Array[Vector3] = [main.player.position]
	for a: Avatar in avatars.values():
		all.append(a.goal)
	return all


## Lugar de cada um na fila, para ninguém ficar dentro do outro na cena final.
func slot() -> int:
	var ids := people.keys()
	ids.sort()
	return maxi(ids.find(multiplayer.get_unique_id()), 0) if on else 0


func _process(delta: float) -> void:
	if state == "procurando":
		_patience -= delta
		if _patience <= 0.0:
			_next_target()
		return
	if not on or not is_instance_valid(main) or people.size() < 2:
		return
	_pose_in -= delta
	if _pose_in <= 0.0:
		_pose_in = POSE_EVERY
		var p: Player = main.player
		pose.rpc(p.position, p.facing.x if p.emote != "" else p.rotation.y, p.facing.y if p.emote != "" else p.pitch, Balance.FERRAMENTAS.keys().find(Game.tool), int(p.is_digging()) | int(p.flying) << 1 | int(p.light.visible) << 2)
		if not guest and (main.machines.lift or main.machines.drill):
			machines.rpc(main.machines.pulse())
	_state_in -= delta
	if _dirty and not guest and _state_in <= 0.0:
		_dirty = false
		_state_in = 0.15
		common.rpc(Game.shared())


# ---------------------------------------------------------------- mensagens

func _from() -> int:
	return multiplayer.get_remote_sender_id()


func _known() -> bool:
	return people.has(_from()) and is_instance_valid(main)


func _clean_look(raw: Dictionary) -> Dictionary:
	var name_given := Game.clean_nick(str(raw.get("nome", "")))
	var clean := {"nome": name_given if name_given != "" else "Sem nome"}
	var most := {"cor": Avatar.CORES, "chapeu": Avatar.CHAPEUS, "macacao": Avatar.MACACOES, "barba": Avatar.BARBAS, "oculos": Avatar.OCULOS}
	for k: String in most:
		clean[k] = clampi(int(raw.get(k, 0)), 0, most[k].size() - 1)
	return clean


@rpc("any_peer", "call_remote", "reliable")
func hello(version: int, look: Dictionary) -> void:
	if guest or not on:
		return
	var id := _from()
	if people.has(id):
		return
	if version != VERSION:
		refused.rpc_id(id, "Vocês estão com versões diferentes do jogo")
		return
	people[id] = _clean_look(look)
	_spawn(id)
	Sfx.play("embalo", 0.6)
	said.emit("%s entrou, segure T para acenar. %s" % [people[id].nome, Game.surcharge_text()], 7.0)
	Game.changed.emit()
	Feats.add("turma")
	if not _moving:   # no meio da troca de buraco, o novo vai para todos de uma vez
		welcome.rpc_id(id, _packed_world(), people)
	for other: int in people:
		if other != 1 and other != id:
			joined.rpc_id(other, id, people[id])
	changed.emit()


@rpc("authority", "call_remote", "reliable")
func refused(why: String) -> void:
	_unplug()
	state = ""
	problem = why
	changed.emit()


@rpc("authority", "call_remote", "reliable")
func welcome(packed: PackedByteArray, everyone: Dictionary) -> void:
	if state != "procurando":
		return
	Game.save()   # guarda o seu antes de visitar o outro
	Game.wait_save()
	if _move_in(packed, everyone):
		Feats.add("turma")
	else:
		refused("O buraco chegou estragado. Tente entrar de novo")


func _packed_world() -> PackedByteArray:
	var data := Game.snapshot()
	data.mundo.terreno = Terrain.pack(data.mundo.terreno)
	return var_to_bytes([data, Game.shared()]).compress(FileAccess.COMPRESSION_GZIP)


## Abre o buraco que chegou do dono da sala.
func _move_in(packed: PackedByteArray, everyone: Dictionary) -> bool:
	var raw: Variant = bytes_to_var(packed.decompress_dynamic(MAX_WORLD, FileAccess.COMPRESSION_GZIP))
	if not raw is Array or raw.size() != 2:
		return false
	Game.world = Callable()
	if is_instance_valid(main):
		main.process_mode = PROCESS_MODE_DISABLED   # some na troca de cena
	main = null
	world = raw[0]
	world.comum = raw[1]
	people = {}
	for id: int in everyone:
		people[id] = _clean_look(everyone[id])
	on = true
	guest = true
	state = "dentro"
	Game.halt(false)
	reload.call()
	changed.emit()
	return true


@rpc("authority", "call_remote", "reliable")
func joined(id: int, look: Dictionary) -> void:
	people[id] = _clean_look(look)
	_spawn(id)
	said.emit("%s entrou, segure T para acenar. %s" % [people[id].nome, Game.surcharge_text()], 7.0)
	Game.changed.emit()
	changed.emit()


## Alguém acertou você com a ferramenta. Se você caiu, todos veem.
@rpc("any_peer", "call_remote", "reliable")
func whack(push: Vector3) -> void:
	if not _known() or not push.is_finite() or not avatars.has(_from()) or avatars[_from()].goal.distance_to(main.player.position) > 7.0:
		return
	push = push.limit_length(8.0)
	if main.player.knock(push):
		said.emit("%s acertou você" % people[_from()].nome, 3.0)
		flop.rpc(push)


@rpc("any_peer", "call_remote", "reliable")
func flop(push: Vector3) -> void:
	if push.is_finite() and avatars.has(_from()):
		avatars[_from()].flop(push.limit_length(8.0))


## Alguém fez um gesto; "" = parou.
@rpc("any_peer", "call_remote", "reliable")
func gesture(id: String) -> void:
	if avatars.has(_from()) and (id == "" or Emote.TODOS.has(id)) and avatars[_from()].limp <= 0.0:
		avatars[_from()].act(id)


@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func pose(at: Vector3, yaw: float, pitch: float, tool: int, flags: int) -> void:
	var a: Avatar = avatars.get(_from())
	if _moving or a == null or not at.is_finite() or not is_finite(yaw) or not is_finite(pitch):
		return
	a.goal = at
	a.yaw = yaw
	a.pitch = pitch
	a.tool = Balance.FERRAMENTAS.keys()[clampi(tool, 0, Balance.FERRAMENTAS.size() - 1)]
	a.digging = flags & 1
	a.flying = flags & 2
	a.lit = flags & 4


@rpc("any_peer", "call_remote", "reliable", 2)
func dug(at: Vector3, radius: float, cells: PackedInt32Array, values: PackedByteArray) -> void:
	if not on or main == null:
		if state == "procurando" or guest:
			_late.append(dug.bind(at, radius, cells, values))
		return
	if _moving:   # é do buraco que foi tapado
		return
	var kind: int = main.terrain.kind_at(at)
	main.terrain.absorb(at, radius, cells, values)
	if main.player.position.distance_to(at) < 25.0:
		main.fx.hit(at, Vector3.UP, Terrain.COLORS[kind], 0.4)
		var near: float = 1.0 - main.player.position.distance_to(at) / 25.0
		Sfx.play("terra", 0.25 * near)
	main.ladder.follow(at)


## Só o dono manda: o que todos dividem.
@rpc("authority", "call_remote", "reliable")
func common(d: Dictionary) -> void:
	if guest and is_instance_valid(main):
		Game.take_shared(d)


@rpc("any_peer", "call_remote", "reliable")
func buy(id: String) -> void:
	if guest or not _known() or not Balance.MELHORIAS.has(id) or Game.why_not(id) != "":
		return
	Game.money -= Game.price(id)
	Game.grant(id, false)
	bought.rpc(id, _from())
	Game.save()


@rpc("authority", "call_remote", "reliable")
func bought(id: String, who: int) -> void:
	if guest and Balance.MELHORIAS.has(id):
		Game.grant(id, who == multiplayer.get_unique_id())


@rpc("any_peer", "call_remote", "reliable")
func sell(cargo: Dictionary) -> void:
	if not guest and _known():
		Game.sell_cargo(Game.clean_cargo(cargo))


## Gasolina que o convidado comprou. Só tira do caixa: prêmio quem dá é o dono.
@rpc("any_peer", "call_remote", "reliable")
func earn(value: float) -> void:
	if not guest and _known() and is_finite(value) and value < 0.0:
		Game.earn(maxf(value, -Balance.JATO.litro * 100.0))


@rpc("any_peer", "call_remote", "reliable")
func take(id: int) -> void:
	if not on or main == null:
		if state == "procurando" or guest:
			_late.append(take.bind(id))
		return
	main.finds.gone(id)


@rpc("any_peer", "call_remote", "reliable")
func clear(ids: PackedInt32Array) -> void:
	if not on or main == null:
		if state == "procurando" or guest:
			_late.append(clear.bind(ids))
		return
	main.decor.clear(ids)


@rpc("any_peer", "call_remote", "reliable")
func find(i: int) -> void:
	if _known() and i >= 0 and i < Texts.ACHADOS.size():
		main.finds.shown(i, people[_from()].nome)


@rpc("any_peer", "call_remote", "reliable")
func flee(step: int) -> void:
	if _known():
		main.finds.flee(step)


@rpc("any_peer", "call_remote", "reliable")
func finale() -> void:
	if _known() and Game.coin_step >= Balance.MOEDA.size() - 1:
		main.finds.corner()


@rpc("any_peer", "call_remote", "reliable")
func chest(id: int) -> void:
	if not guest and _known():
		main.open_chest(id, _from())


@rpc("authority", "call_remote", "reliable")
func chest_open(id: int, who: int, value: float, extra: String) -> void:
	if guest and is_instance_valid(main):
		main.chest_prize(id, who, value, extra)


@rpc("authority", "call_remote", "reliable")
func mark(depth: float, value: float) -> void:
	if guest and is_instance_valid(main):
		main.hud.celebrate_record(depth, value)


@rpc("any_peer", "call_remote", "reliable")
func trophy(id: String) -> void:
	if _known() and FeatList.TODAS.has(id):
		said.emit("%s conquistou: %s" % [people[_from()].nome, FeatList.TODAS[id].nome], 4.0)


## Sacos largados: os convidados pedem, o dono faz e conta a todos como ficou.
@rpc("any_peer", "call_remote", "reliable")
func sack_drop(cargo: Dictionary, at: Vector3) -> void:
	if guest or not _known():
		return
	var near: Vector3 = avatars[_from()].goal
	main.sacks.add(Game.clean_cargo(cargo), at if at.is_finite() and at.distance_to(near) < 6.0 else near + Vector3.UP * 0.3)


@rpc("any_peer", "call_remote", "reliable")
func sack_take(id: int, room: float) -> void:
	if not guest and _known() and is_finite(room):
		sack_give.rpc_id(_from(), main.sacks.pour(id, clampf(room, 0.0, Game.MOST_KG)))


@rpc("authority", "call_remote", "reliable")
func sack_give(got: Dictionary) -> void:
	if guest:
		Game.pocket(Game.clean_cargo(got))


@rpc("authority", "call_remote", "reliable")
func sack(id: int, cargo: Dictionary, at: Vector3) -> void:
	if not on or main == null:
		if state == "procurando" or guest:
			_late.append(sack.bind(id, cargo, at))
		return
	main.sacks.show_sack(id, Game.clean_cargo(cargo), at)


# Máquinas: rodam na casa do dono; os convidados só pedem e assistem.

@rpc("authority", "call_remote", "unreliable_ordered", 1)
func machines(d: Dictionary) -> void:
	if guest and is_instance_valid(main):
		main.machines.follow_pulse(d)


@rpc("authority", "call_remote", "reliable")
func built(d: Dictionary) -> void:
	if guest and is_instance_valid(main):
		main.machines.rebuild(d)


@rpc("any_peer", "call_remote", "reliable")
func build(id: String, at: Vector3) -> void:
	if not guest and _known() and id in Machines.ORDER and Game.owned.has(id) and at.is_finite() and absf(at.x) < 8.0 and absf(at.z) < 8.0 and at.y < -1.5 and (id == "esteira" and main.machines.lift != null and main.machines.belt == null or id != "esteira" and main.machines._blocked(id, at) == ""):
		main.machines.pay_and_place(id, at)


@rpc("authority", "call_remote", "reliable")
func radio(play: bool, at: float) -> void:
	if guest and is_instance_valid(main) and is_finite(at) and at >= 0.0:
		main.radio.tune(play, at)


@rpc("any_peer", "call_remote", "reliable")
func lift_send(cargo: Dictionary) -> void:
	if not guest and _known():
		main.machines.receive(Game.clean_cargo(cargo))


@rpc("any_peer", "call_remote", "reliable")
func drill_ask(room: float) -> void:
	if not guest and _known() and main.machines.drill and is_finite(room):
		drill_give.rpc_id(_from(), main.machines.drill.pour(clampf(room, 0.0, Game.MOST_KG)))


@rpc("any_peer", "call_remote", "reliable")
func drill_do(what: String) -> void:
	if guest or not _known() or main.machines.drill == null:
		return
	match what:
		"encher": main.machines.drill.refuel()
		"guardar": main.machines.stow()


@rpc("authority", "call_remote", "reliable")
func drill_give(got: Dictionary) -> void:
	if guest:
		Game.collect(Game.clean_cargo({"mochila": got}).mochila)


@rpc("authority", "call_remote", "reliable")
func belt_run() -> void:
	if guest and is_instance_valid(main) and main.machines.belt:
		main.machines.belt.send({})


# ---------------------------------------------------------------- recomeçar

## O dono tapa o buraco e abre outro; quem está na sala vai junto.
func refill(bonus: String) -> void:
	if on:
		_moving = true
		closing.rpc()
	Game.refill(bonus)
	Game.halt(false)
	reload.call()


@rpc("authority", "call_remote", "reliable")
func closing() -> void:
	if not guest or not is_instance_valid(main):
		return
	news = "%s tapou o buraco. Este é novinho" % people[1].nome
	main.hud.say("%s está tapando o buraco. Um instante" % people[1].nome)
	Game.halt(true)


@rpc("authority", "call_remote", "reliable")
func renew(packed: PackedByteArray, everyone: Dictionary) -> void:
	if not guest:
		return
	Feats.add("tapado")
	if not _move_in(packed, everyone):
		leave("O buraco novo chegou estragado. Você voltou para o seu")


# ---------------------------------------------------------------- recados para a sala toda

func shout(text: String, seconds: float) -> void:
	said.emit(text, seconds)
	if on and not guest:
		shouted.rpc(text, seconds)


@rpc("authority", "call_remote", "reliable")
func shouted(text: String, seconds: float) -> void:
	said.emit(text, seconds)


## Uma fala, com quem falou, na tela de todos.
func tell_all(who: String, text: String) -> void:
	main.hud.tell(who, text)
	if on:
		told.rpc(who, text)


@rpc("authority", "call_remote", "reliable")
func told(who: String, text: String) -> void:
	if guest and is_instance_valid(main):
		main.hud.tell(who, text)


# ---------------------------------------------------------------- eventos do buraco: o dono sorteia

@rpc("authority", "call_remote", "reliable")
func event(kind: String, at: Vector3, who: int, seed_now: int) -> void:
	if guest and is_instance_valid(main) and Balance.EVENTO.has(kind):
		main.events.start(kind, at, who, seed_now)


## "gas": alguém acendeu. "pega": a toupeira foi pega em `at`. "fim": acabou antes do tempo.
@rpc("any_peer", "call_remote", "reliable")
func event_over(what: String, at: Vector3) -> void:
	if not _known():
		return
	if what == "gas":
		main.events.burst(at)
	elif _from() == 1 and what == "pega":
		Feats.add("toupeira")
	elif _from() == 1:
		main.events.finish()


@rpc("authority", "call_remote", "reliable")
func mole_ask() -> void:
	if guest and is_instance_valid(main):
		mole_loot.rpc_id(1, main.events.snatch())


@rpc("any_peer", "call_remote", "reliable")
func mole_loot(cargo: Dictionary) -> void:
	if not guest and _known():
		main.events.stolen(Game.clean_cargo(cargo))


@rpc("authority", "call_remote", "reliable")
func mole_pop(at: Vector3, hits: int) -> void:
	if guest and is_instance_valid(main):
		main.events.surface(at, hits)


@rpc("any_peer", "call_remote", "reliable")
func mole_hit() -> void:
	if not guest and _known():
		main.events.mole_hit()


# ---------------------------------------------------------------- em grupo: pedregulho, corda e corrida

@rpc("any_peer", "call_remote", "reliable")
func heave(i: int, alone: bool) -> void:
	if not guest and _known():
		main.crew.heave(i, _from(), alone)


@rpc("authority", "call_remote", "reliable")
func cracked(i: int, n: int) -> void:
	if guest and is_instance_valid(main):
		main.crew.cracked(i, n)


@rpc("authority", "call_remote", "reliable")
func boulder(i: int, value: float) -> void:
	if guest and is_instance_valid(main):
		main.crew.shatter(i, value)


## Quem mandou puxa `id` pela corda; 0 = soltou.
@rpc("any_peer", "call_remote", "reliable")
func rope(id: int) -> void:
	if _known() and (id == 0 or people.has(id)):
		main.crew.pull(_from(), id)


@rpc("any_peer", "call_remote", "reliable")
func race_ask() -> void:
	if not guest and _known():
		main.crew.call_race()


@rpc("authority", "call_remote", "reliable")
func race_go() -> void:
	if guest and is_instance_valid(main):
		main.crew.go()


@rpc("any_peer", "call_remote", "reliable")
func tally(kg: float) -> void:
	if _known() and is_finite(kg):
		main.crew.scores[_from()] = maxf(kg, 0.0)


# ---------------------------------------------------------------- mural e casa

@rpc("any_peer", "call_remote", "reliable")
func order(i: int, item: String, n: int) -> void:
	if not guest and _known():
		main.board.take(i, item, n)


@rpc("authority", "call_remote", "reliable")
func order_done(who: int, pay: float) -> void:
	if guest and is_instance_valid(main) and who in range(Texts.CLIENTES.size()):
		main.board.done(who, pay)


@rpc("any_peer", "call_remote", "reliable")
func keep(kind: String) -> void:
	if not guest and _known():
		main.home.keep(kind)


@rpc("authority", "call_remote", "reliable")
func shelf_full() -> void:
	if guest and is_instance_valid(main):
		main.home.shelf_full()
