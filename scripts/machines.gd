class_name Machines
extends Node3D
## Máquinas construídas com B: escolha, prévia no chão, regras de apoio e jogo salvo.

signal said(text: String, seconds: float)

const CLEAR := 3.2          # m entre uma máquina e a casa do morador
const ORDER := ["elevador", "esteira", "broca"]

var terrain: Terrain
var player: Player
var lift: Lift
var belt: Belt
var drill: Drill

var building := ""          # máquina sendo posicionada; "" = nenhuma
var home := Vector3.INF      # casa do morador: ninguém passa obra em cima
var hint := ""              # por que não dá para colocar; "" = dá
var _spot := Vector3.ZERO
var _ghost: Node3D
var _good := _ghost_mat(Color(0.4, 0.95, 0.45, 0.4))
var _bad := _ghost_mat(Color(1.0, 0.3, 0.2, 0.4))


func _ready() -> void:
	terrain.changed.connect(func(at: Vector3, radius: float) -> void:
		if lift and radius < 1.34:   # golpes do jogador, não os das próprias máquinas
			lift.follow(at))


func _ghost_mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func clear_of(at: Vector3) -> bool:
	return not (lift and lift.column.distance_to(Vector2(at.x, at.z)) < CLEAR or drill and Vector2(drill.position.x - at.x, drill.position.z - at.z).length() < CLEAR)


func built(id: String) -> bool:
	return {"elevador": lift, "esteira": belt, "broca": drill}[id] != null


func _unhandled_input(event: InputEvent) -> void:
	if Game.busy:
		return
	if event.is_action_pressed("build"):
		_next()
	elif building != "" and event.is_action_pressed("dig"):
		if hint == "":
			if Net.guest:
				Net.build.rpc_id(1, building, _spot)
			else:
				place(building, _spot)
			Sfx.play("compra", 0.5, 0.8)
			_choose("")
		else:
			Sfx.play("pedra", 0.3)


## B escolhe primeiro o que falta construir, depois passa pelas outras e sai.
func _next() -> void:
	var mine := ORDER.filter(func(id: String) -> bool: return Game.owned.has(id))
	if mine.is_empty():
		said.emit("Compre uma máquina em Automação, com Tab", 3.0)
		return
	if building == "":
		var missing := mine.filter(func(id: String) -> bool: return not built(id))
		_choose(missing[0] if missing else mine[0])
		return
	var i := mine.find(building) + 1
	_choose(mine[i] if i < mine.size() else "")


func _choose(id: String) -> void:
	building = id
	if _ghost:
		_ghost.queue_free()
		_ghost = null


func _process(_delta: float) -> void:
	if building != "":
		_aim()


func _aim() -> void:
	var cam := player.camera
	var hit := terrain.raycast(cam.global_position, -cam.global_basis.z, 14.0)
	hint = ""
	if building == "esteira":
		if lift == null:
			hint = "Construa o elevador antes: a esteira sai dele"
	elif hit == Vector3.INF:
		hint = "Aponte para dentro do buraco"
	elif hit.y > -1.5:
		hint = "Cave pelo menos 1,5 m antes"
	else:
		_spot = snap(building, hit)
		hint = _blocked(building, _spot)
	if _ghost:
		_ghost.free()
		_ghost = null
	if building == "esteira" and lift:
		_ghost = Belt.new()
		add_child(_ghost)
		(_ghost as Belt).setup(lift.column, _good)
	elif building != "esteira" and hit != Vector3.INF:
		_ghost = Node3D.new()
		add_child(_ghost)
		var mat := _good if hint == "" else _bad
		if building == "elevador":
			var side := signf(_spot.x)
			Shape.add(_ghost, Shape.box(Vector3(1.7, -_spot.y + 2.2, 1.7)), mat, Vector3(_spot.x, _spot.y / 2.0 + 1.1, _spot.z))
			Shape.add(_ghost, Shape.box(Vector3(absf(side * 9.0 - _spot.x), 0.12, 1.5)), mat, Vector3((_spot.x + side * 9.0) / 2.0, 0.1, _spot.z))
		else:
			Shape.add(_ghost, Shape.box(Vector3(1.4, 2.2, 1.4)), mat, _spot + Vector3.UP * 1.1)


## Afasta da escada e da ponte, que precisam continuar livres.
static func snap(id: String, at: Vector3) -> Vector3:
	var side := -1.0 if at.x < 0.0 else 1.0
	if id == "elevador":
		return Vector3(side * clampf(absf(at.x), 2.4, 6.4), at.y, clampf(at.z, -6.4, 6.4))
	var way := Vector2(at.x - Ladder.AT.x, at.z - Ladder.AT.z)
	if way.length() < 2.3:
		way = (way.normalized() if way.length() > 0.1 else Vector2(0, 1)) * 2.3
	return Vector3(clampf(Ladder.AT.x + way.x, -6.0, 6.0), at.y, clampf(Ladder.AT.z + way.y, -6.0, 6.0))


func _blocked(id: String, at: Vector3) -> String:
	var other := (drill as Node3D) if id == "elevador" else (lift as Node3D)
	if other:
		var there := Vector2(drill.position.x, drill.position.z) if id == "elevador" else lift.column
		if there.distance_to(Vector2(at.x, at.z)) < 2.9:
			return "Muito perto %s" % ("da broca" if id == "elevador" else "do elevador")
	if Vector2(home.x - at.x, home.z - at.z).length() < CLEAR:
		return "Tem gente morando aí embaixo"
	if absf(at.x) < 6.0 and at.z < Gate.SPOT.z + 4.0:
		return "Tem algo grande lá embaixo. Escolha outro canto"
	if id == "broca" and Vector2(player.position.x - at.x, player.position.z - at.z).length() < 1.3:
		return "Dê um passo para trás"
	return ""


func place(id: String, at: Vector3) -> void:
	match id:
		"elevador":
			var old := lift
			var kept := {}
			if old:
				kept = old.cargo
				player.stations.erase(old)
				player.riding = null
				old.queue_free()
			_make_lift(Vector2(at.x, at.z))
			lift.follow(at)
			lift.cargo = {}
			if not kept.is_empty():   # carga que estava subindo não se perde
				Game.sell_cargo(kept)
			if belt:
				var waiting := belt.pending()
				belt.free()
				_make_belt()
				for c in waiting:
					belt.send(c)
		"esteira":
			if belt == null:
				_make_belt()
		"broca":
			var hopper := {}
			if drill:
				hopper = drill.hopper
				player.stations.erase(drill)
				drill.free()
			terrain.dig(at + Vector3.UP * 1.2, 1.9, 50.0)
			_make_drill(Vector3(at.x, terrain.floor_below(at.x, at.z, at.y + 1.0), at.z), hopper)
	Game.save()
	if Net.on:
		Net.built.rpc(state())


func _make_lift(column: Vector2) -> void:
	lift = Lift.new()
	lift.terrain = terrain
	lift.player = player
	lift.column = column
	lift.has_belt = belt != null
	lift.delivered.connect(func(cargo: Dictionary) -> void:
		if Net.guest:   # quem recebe é o dono da sala
			return
		if belt:
			belt.send(cargo)
		else:
			Game.sell_cargo(cargo))
	add_child(lift)
	player.stations.append(lift)
	if drill:
		drill.lift = lift


func _make_belt() -> void:
	belt = Belt.new()
	add_child(belt)
	belt.setup(lift.column)
	belt.arrived.connect(func(cargo: Dictionary) -> void:
		if not Net.guest:
			Game.sell_cargo(cargo)
		Sfx.play("venda", 0.25))
	lift.has_belt = true


func _make_drill(at: Vector3, hopper: Dictionary) -> void:
	drill = Drill.new()
	drill.terrain = terrain
	drill.player = player
	drill.lift = lift
	drill.hopper = hopper
	drill.position = at
	add_child(drill)
	player.stations.append(drill)


## O que muda a cada instante, para quem assiste da casa de um amigo.
func pulse() -> Dictionary:
	var d := {}
	if lift:
		d.elevador = [lift.y, lift.bottom, lift.target, not lift.cargo.is_empty()]
	if drill:
		d.broca = [drill._ground, drill.hopper]
	return d


func follow_pulse(d: Dictionary) -> void:
	if lift and d.has("elevador"):
		lift.net_y = d.elevador[0]
		lift.bottom = d.elevador[1]
		lift.target = d.elevador[2]
		lift.show_load(d.elevador[3])
	if drill and d.has("broca"):
		drill.net_y = d.broca[0]
		drill.hopper = d.broca[1]


func rebuild(s: Dictionary) -> void:
	player.riding = null
	for m: Node in [lift, belt, drill]:
		if m:
			player.stations.erase(m)
			m.free()
	lift = null
	belt = null
	drill = null
	restore(s)


## Carga que um convidado mandou: de baixo, pela cabine; se ela está ocupada, direto na esteira.
func receive(cargo: Dictionary, from_below: bool) -> void:
	if from_below and lift and lift.at_bottom() and lift.cargo.is_empty() and belt:
		lift.dispatch(cargo)
	elif belt:
		belt.send(cargo)
	else:
		Game.sell_cargo(cargo)


func state() -> Dictionary:
	var s := {}
	if lift:
		var moving: Array[Dictionary] = []
		if not lift.cargo.is_empty():
			moving.append(lift.cargo)
		if belt:
			moving.append_array(belt.pending())
		s.elevador = {"coluna": lift.column, "fundo": lift.bottom, "a_bordo": player.riding != null, "cargas": moving.duplicate(true)}
	if belt:
		s.esteira = true
	if drill:
		s.broca = {"lugar": drill.position, "deposito": drill.hopper.duplicate()}
	return s


func restore(s: Dictionary) -> void:
	if s.has("elevador"):
		_make_lift(s.elevador.coluna)
		lift.restore(s.elevador.fundo)
		if s.has("esteira"):
			_make_belt()
			lift.y = lift.bottom + 0.1
			for c: Dictionary in s.elevador.cargas:
				belt.send(c)
	if s.has("broca"):
		_make_drill(s.broca.lugar, s.broca.deposito)
