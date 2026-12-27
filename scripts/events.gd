class_name Events
extends Node3D
## De vez em quando o buraco apronta: desabamento, gás, veio de ouro, enchente ou uma toupeira ladra.
## O dono da sala sorteia e avisa; cada um mostra e sente o seu. Nada aqui prende ninguém nem fecha caminho.

signal said(text: String, seconds: float)

const ORES := ["argila", "cobre", "cristal", "safira", "âmbar", "ouro"]   # o que vem de brinde em cada camada
const START := {
	"desabamento": "O teto está estalando. Fuja das sombras no chão!",
	"gas": "Achou um bolsão de gás. Fique longe, ou jogue uma dinamite dentro",
	"ouro": "Um veio de ouro! Bata nele antes que acabe o tempo",
	"enchente": "A água está subindo! Boie e aproveite a carona",
	"toupeira": "Uma toupeira está de olho na sua carga!",
}

var terrain: Terrain
var player: Player
var sacks: Sacks
var on := true               # os testes desligam
var kind := ""               # o que está acontecendo
var left := 0.0              # s até acabar

var _wait := 120.0
var _at := Vector3.ZERO
var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _things: Node3D          # tudo que o evento pôs em cena
var _rocks: Array[Dictionary] = []
var _hits := 0
var _water: MeshInstance3D
var _mole: Node3D
var _mole_up := 0.0          # s até a toupeira afundar
var _loot := {}              # só o dono sabe
var _pops := 0
var _victim := 0


func _ready() -> void:
	player.targets.append(self)


func _process(delta: float) -> void:
	player.water = -INF
	player.woozy = 0.0
	if kind == "":
		if on and not Net.guest:
			_wait -= delta
			if _wait <= 0.0:
				_wait = randf_range(Balance.EVENTOS.de, Balance.EVENTOS.ate)
				_draw_one()
		return
	_t += delta
	left -= delta
	call("_" + kind, delta)
	if left <= 0.0:
		finish()


## O que o placar do canto mostra.
func status() -> String:
	match kind:
		"ouro": return "Veio de ouro: faltam %d s" % ceili(left)
		"gas": return "Bolsão de gás a %s" % Game.metros(-_at.y)
		"enchente": return "Enchente: a água %s" % ("sobe" if _t < 14.0 else "baixa")
		"toupeira": return "Toupeira: acerte %d vezes" % (Balance.EVENTO.toupeira.golpes - _hits)
	return ""


# ---------------------------------------------------------------- sorteio, só na casa do dono

## Escolhe alguém que esteja cavando de verdade.
func _draw_one() -> void:
	var folk: Array = []
	if player.position.y < -Balance.EVENTOS.fundo:
		folk.append([multiplayer.get_unique_id(), player.position])
	for id: int in Net.avatars:
		folk.append([id, Net.avatars[id].goal])
	folk = folk.filter(func(f: Array) -> bool: return f[1].y < -Balance.EVENTOS.fundo and f[1].y > -190.0 and not Hideout.holds(f[1]))
	if folk.is_empty() or player.watch:
		_wait = 15.0   # ninguém no buraco: tenta de novo logo
		return
	var f: Array = folk.pick_random()
	begin(Balance.EVENTO.keys().pick_random(), f[0], f[1])


func begin(what: String, who: int, near: Vector3) -> void:
	var at := _place(what, near)
	if at == Vector3.INF:
		_wait = 15.0
		return
	var seed_now := randi()
	if Net.on:   # antes: a toupeira já sai falando com as visitas
		Net.event.rpc(what, at, who, seed_now)
	start(what, at, who, seed_now)


func _place(what: String, near: Vector3) -> Vector3:
	match what:
		"ouro":   # numa parede à vista
			for i in 24:
				var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) + Vector3.UP * randf_range(-0.35, 0.3)
				var hit := terrain.raycast(near + Vector3.UP * 1.3, way.normalized(), 9.0)
				if hit != Vector3.INF and hit.distance_to(near) > 1.6 and not terrain.is_guarded(hit):
					return hit
			return Vector3.INF
		"enchente":
			return Vector3(near.x, terrain.floor_below(near.x, near.z, near.y + 0.5), near.z)
		"gas":
			for i in 16:
				var p := near + Vector3(randf_range(-4, 4), 1.2, randf_range(-4, 4))
				if p.distance_to(near) > 2.5 and maxf(absf(p.x), absf(p.z)) < 7.0 and sacks.clear_way(near + Vector3.UP * 1.2, p):
					return p
	return near


## Todos na sala passam por aqui.
func start(what: String, at: Vector3, who: int, seed_now: int) -> void:
	finish()
	kind = what
	left = Balance.EVENTO[what].dura
	_t = 0.0
	_hits = 0
	_at = at
	_victim = who
	_rng.seed = seed_now
	_things = Node3D.new()
	add_child(_things)
	call("_begin_" + what)
	if player.position.y < -1.0:
		said.emit(START[what], 6.0)
		Feats.add("evento")


## Acaba e limpa. Repetir não muda nada.
func finish() -> void:
	kind = ""
	left = 0.0
	_rocks.clear()
	_mole = null
	_water = null
	if _things:
		_things.queue_free()
		_things = null


## Brinde em minério da camada, na forma de um saco no chão.
func _gift(at: Vector3, part: float) -> void:
	var ore: String = ORES[Hud.layer_at(-at.y)]
	sacks.add({"mochila": {ore: Balance.chest_value(-at.y) * part / Balance.MATERIAIS[ore].preco}, "tralhas": {}}, at)


## Uma ferramentada que não acertou ninguém: pegou no ouro ou na toupeira?
func struck(from: Vector3, dir: Vector3, reach: float) -> bool:
	if kind == "ouro" and _touches(from, dir, reach, _at, 0.75):
		_mine_gold()
		return true
	if kind == "toupeira" and _mole and _mole_up > 0.0 and _touches(from, dir, reach, _mole.position + Vector3.UP * 0.5, 0.6):
		Sfx.play("pancada", 0.6)
		Sfx.play("fala", 0.6, 2.0)
		if Net.guest:
			Net.mole_hit.rpc_id(1)
		else:
			mole_hit()
		return true
	return false


static func _touches(from: Vector3, dir: Vector3, reach: float, at: Vector3, radius: float) -> bool:
	return not Geometry3D.segment_intersects_sphere(from, from + dir * reach, at, radius).is_empty()


# ---------------------------------------------------------------- desabamento

func _begin_desabamento() -> void:
	Sfx.play("tremor", 0.7, 0.8)
	for i in 10:
		var x := clampf(_at.x + _rng.randf_range(-3.5, 3.5), -7.0, 7.0)
		var z := clampf(_at.z + _rng.randf_range(-3.5, 3.5), -7.0, 7.0)
		var low := terrain.floor_below(x, z, _at.y + 0.8)
		var high := low + 1.0
		while high < minf(low + 11.0, -0.5) and terrain.sample(Vector3(x, high, z)) < 128.0:
			high += 0.5
		if high - low < 2.5:
			continue
		var rock := Models.put(_things, "torrao", Vector3(x, high, z), _rng.randf() * TAU, _rng.randf_range(1.6, 2.6))
		rock.hide()
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ink.albedo_color = Color(0.05, 0.03, 0.03, 0.75)
		var shade := Shape.add(_things, Shape.rod(0.5, 0.5, 0.03, 18), ink, Vector3(x, low + 0.06, z))
		shade.scale = Vector3.ONE * 0.01
		_rocks.append({"node": rock, "shade": shade, "low": low, "when": 2.6 + i * 0.62, "fall": 0.0})


func _desabamento(delta: float) -> void:
	if player.position.distance_to(_at) < 16.0:
		player._shake = maxf(player._shake, 0.45 if _t < 2.6 else 0.2)
	for r: Dictionary in _rocks:
		if r.when < 0.0 or _t < r.when - 1.3:
			continue
		r.shade.scale = Vector3.ONE * smoothstep(r.when - 1.3, r.when, _t) * 1.3
		if _t < r.when:
			continue
		var n: Node3D = r.node
		n.show()
		r.fall += 15.0 * delta
		n.position.y -= r.fall * delta
		n.rotation += Vector3(3, 1, 2) * delta
		var gap := player.position - n.position
		if Vector2(gap.x, gap.z).length() < 0.8 and gap.y < 0.3 and gap.y > -2.0 and player.knock(Vector3(gap.x, 0, gap.z).normalized() * 3.0 + Vector3.UP * 2.5):
			said.emit("Uma pedra na cabeça. Agora vocês se conhecem", 3.0)
		if n.position.y <= r.low + 0.2:
			r.when = -1.0
			n.hide()
			r.shade.hide()
			player.fx.hit(n.position, Vector3.UP, Terrain.COLORS[terrain.kind_at(n.position)], 1.0)
			Sfx.play("pedra", 0.6 * clampf(1.0 - gap.length() / 25.0, 0.0, 1.0), 0.7)
	if left <= 0.0 and not Net.guest:
		_gift(Vector3(_at.x, terrain.floor_below(_at.x, _at.z, _at.y + 0.8) + 0.2, _at.z), Balance.EVENTO.desabamento.premio)
		Net.shout("O desabamento trouxe minério. Está num saco, ali no chão", 5.0)


# ---------------------------------------------------------------- gás

func _begin_gas() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.55, 0.85, 0.25, 0.26)
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 0.8
	for i in 5:   # bolas umas dentro das outras: nuvem de desenho
		var at := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.6, 0.6), _rng.randf_range(-1, 1)) * float(i > 0)
		Shape.add(_things, Shape.ball(Balance.EVENTO.gas.raio * (0.95 if i == 0 else 0.55), 0.0, 20), m, _at + at).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bits := Fx.motes(40, Vector3.ONE * 1.6, 2.5)
	bits.position = _at
	Fx.tone(bits, Color(0.7, 1.0, 0.3, 0.8), Vector3(0, 0.3, 0))
	_things.add_child(bits)


func _gas(_delta: float) -> void:
	if player.position.distance_to(_at - Vector3.UP) < Balance.EVENTO.gas.raio:
		player.woozy = 1.0
		if player.flying:   # o fogo do jato
			ignite()
			return
	for i in _things.get_child_count() - 1:
		_things.get_child(i).visible = player.woozy == 0.0   # de dentro, quem esverdeia a tela é hud.gd
		_things.get_child(i).scale = Vector3.ONE * (1.0 + 0.08 * sin(_t * 1.7 + i * 1.4)) * minf(minf(_t, left) * 1.5, 1.0)


func blast(at: Vector3) -> void:
	if kind == "gas" and at.distance_to(_at) < 5.0:
		ignite()


## Fogo perto do gás: explode, abre um salão e quem acendeu fica com o que couber.
func ignite() -> void:
	if kind != "gas":
		return
	var at := _at
	finish()
	if Net.on:
		Net.event_over.rpc("gas", at)
	Sfx.play("explosao", 0.9)
	player.blast(at, Balance.EVENTO.gas.estouro)
	said.emit("O gás explodiu e abriu um salão", 4.0)


## Alguém acendeu o gás longe daqui.
func burst(at: Vector3) -> void:
	if kind == "gas":
		finish()
		player.fx.boom(at)


# ---------------------------------------------------------------- veio de ouro

func _begin_ouro() -> void:
	var out := Vector3.ZERO   # para onde a parede olha: onde há menos terra
	for way: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
		out += way * (255.0 - terrain.sample(_at + way * 0.6))
	out = out.normalized() if out.length() > 1.0 else Vector3.UP
	var n := Models.put(_things, "pepita", _at)
	n.basis = Basis.looking_at(-out, Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.8, 0.3)
	lamp.omni_range = 7.0
	lamp.light_energy = 2.2
	lamp.light_cull_mask = ~2
	lamp.position = _at + out * 1.2
	_things.add_child(lamp)
	var bits := Fx.motes(24, Vector3.ONE * 0.8, 1.6)
	bits.position = _at + out * 0.5
	Fx.tone(bits, Color(1.0, 0.85, 0.3), Vector3(0, 0.6, 0))
	_things.add_child(bits)
	Sfx.play("cristal", 0.6, 0.8)


func _ouro(_delta: float) -> void:
	_things.get_child(0).scale = Vector3.ONE * (1.0 + 0.05 * sin(_t * 5.0)) * (1.0 - 0.6 * _hits / float(Balance.EVENTO.ouro.golpes)) * minf(left * 2.0, 1.0)


## Cada pessoa tira a parte dela: ninguém briga pelo ouro.
func _mine_gold() -> void:
	var most: int = Balance.EVENTO.ouro.golpes
	if _hits >= most:
		return
	if Game.is_full():
		player._say_full()
		return
	_hits += 1
	var kg: float = Balance.chest_value(-_at.y) * Balance.EVENTO.ouro.premio / most / Balance.MATERIAIS.ouro.preco
	var got := {"ouro": minf(kg, Game.room())}
	Game.collect(got)
	player.gained.emit(Game.value_of(got, {}), false)
	player.fx.hit(_at, (player.camera.global_position - _at).normalized(), Color("ffc93c"), 0.5)
	Sfx.play("metal", 0.4, 1.0 + _hits * 0.05)
	if _hits == most:
		said.emit("Raspou o veio inteiro", 3.0)


# ---------------------------------------------------------------- enchente

func _begin_enchente() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/water.gdshader")
	var lake := PlaneMesh.new()
	lake.size = Vector2(16, 16)
	_water = Shape.add(_things, lake, m, _at)
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Sfx.play("molhado", 0.8, 0.6)


func _enchente(_delta: float) -> void:
	var y := _at.y + _level(_t)
	_water.position.y = y + 0.05 * sin(_t * 2.0)
	var p := player.position
	if maxf(absf(p.x), absf(p.z)) < 8.0 and p.y > _at.y - 12.0 and not Hideout.holds(p):
		player.water = _water.position.y


## Sobe em 14 s, espera e desce mais depressa.
func _level(t: float) -> float:
	var top: float = minf(Balance.EVENTO.enchente.sobe, -1.5 - _at.y)
	return top * minf(smoothstep(0.0, 14.0, t), 1.0 - smoothstep(26.0, 38.0, t))


# ---------------------------------------------------------------- toupeira

func _begin_toupeira() -> void:
	_mole = Models.put(_things, "toupeira", _at + Vector3.DOWN * 3.0, 0.0, 0.6)
	_mole_up = 0.0
	_pops = 0
	_loot = {}
	if Net.guest:
		return
	var best: Sack = null
	for s: Sack in sacks.all.values():
		if s.position.distance_to(_at) < 20.0 and (best == null or s.position.distance_to(_at) < best.position.distance_to(_at)):
			best = s
	if best:
		var at := best.position
		_loot = sacks.pour(best.id, INF)
		_pop(at)
		Net.shout("A toupeira pegou um saco! Acerte ela %d vezes" % Balance.EVENTO.toupeira.golpes, 5.0)
	elif _victim == multiplayer.get_unique_id():
		stolen(snatch())
	else:
		Net.mole_ask.rpc_id(_victim)


## Leva uma parte da mochila de quem foi escolhido.
func snatch() -> Dictionary:
	var part: float = Balance.EVENTO.toupeira.rouba
	var cargo := {"mochila": {}, "tralhas": {}}
	for k: String in Game.bag:
		cargo.mochila[k] = Game.bag[k] * part
	Game.lose(part)
	return cargo


## O dono recebe o que ela levou, e a caçada começa.
func stolen(cargo: Dictionary) -> void:
	if kind != "toupeira" or not _loot.is_empty():
		return
	_loot = cargo
	if Game.weight(cargo.mochila) > 1.0:
		Net.shout("A toupeira roubou parte da mochila! Acerte ela %d vezes" % Balance.EVENTO.toupeira.golpes, 5.0)
	else:
		Net.shout("A toupeira não achou nada para roubar. Ficou ofendida", 5.0)
	_pop(_spot_near(_at))


## Um pedaço de chão perto de quem está sendo roubado.
func _spot_near(old: Vector3) -> Vector3:
	var near: Vector3 = player.position if _victim == multiplayer.get_unique_id() else (Net.avatars[_victim].goal if Net.avatars.has(_victim) else old)
	for i in 20:
		var p := near + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(1.8, 4.0) + Vector3.UP * 1.2
		if maxf(absf(p.x), absf(p.z)) > 7.2 or terrain.sample(p) >= 128.0 or not sacks.clear_way(near + Vector3.UP * 1.2, p):
			continue
		var low := terrain.floor_below(p.x, p.z, p.y)
		if absf(low - near.y) < 2.5:
			return Vector3(p.x, low, p.z)
	return Vector3(near.x, terrain.floor_below(near.x, near.z, near.y + 0.8), near.z)


func _pop(at: Vector3) -> void:
	_pops += 1
	surface(at, _hits)
	if Net.on:
		Net.mole_pop.rpc(at, _hits)


## Ela aparece em `at`. Todos veem.
func surface(at: Vector3, hits: int) -> void:
	if _mole == null:
		return
	_hits = hits
	_at = at
	_mole.position = at + Vector3.DOWN
	_mole_up = 2.0
	player.fx.hit(at, Vector3.UP, Terrain.COLORS[terrain.kind_at(at + Vector3.DOWN * 0.5)], 0.6)
	Sfx.play("terra", 0.5)
	Sfx.play("fala", 0.35, 1.9)


func _toupeira(delta: float) -> void:
	_mole_up -= delta
	var way := player.position - _mole.position
	_mole.rotation.y = atan2(way.x, way.z)
	_mole.rotation.z = sin(_t * 9.0) * 0.12
	_mole.position.y = _at.y - 1.0 + smoothstep(0.0, 0.25, _mole_up) * smoothstep(2.0, 1.75, _mole_up)
	if Net.guest or _mole_up > -0.7 or _pops == 0:
		return
	if _pops >= Balance.EVENTO.toupeira.saidas or left < 1.0:
		_over("A toupeira fugiu com tudo. Ela vai pôr no currículo")
	else:
		_pop(_spot_near(_at))


## Só o dono conta os golpes.
func mole_hit() -> void:
	if kind != "toupeira" or _mole_up <= 0.0:
		return
	_mole_up = 0.0
	_hits += 1
	if _hits < Balance.EVENTO.toupeira.golpes:
		return
	var at := _at + Vector3.UP * 0.3
	if Game.weight(_loot.get("mochila", {})) > 1.0 or not _loot.get("tralhas", {}).is_empty():
		sacks.add(_loot, at)
	_gift(at + Vector3(0.5, 0.2, 0), Balance.EVENTO.toupeira.premio)
	Feats.add("toupeira")
	if Net.on:
		Net.event_over.rpc("pega", at)
	_over("Pegaram a toupeira! Ela devolveu tudo e ainda deixou o dela")


func _over(text: String) -> void:
	Net.shout(text, 5.0)
	finish()
	if Net.on:
		Net.event_over.rpc("fim", Vector3.ZERO)
