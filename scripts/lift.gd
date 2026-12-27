class_name Lift
extends Node3D
## Elevador de carga: E junto da cabine manda para cima o que couber nela. Ninguém anda nele.

const HALF := 0.85          # meia largura da cabine
const TOP_Y := 0.06
const REACH := 6.0          # o que se cava até aqui puxa o fundo para baixo
const NEAR := 2.4           # do meio da cabine até quem põe carga nela

signal delivered(cargo: Dictionary)

var terrain: Terrain
var player: Player
var has_belt := false
var column := Vector2.ZERO
var bottom := 0.0
var y := TOP_Y
var target := 0             # 1 = subindo, -1 = descendo, 0 = parado
var cargo := {}             # {"mochila", "tralhas"} na cabine
var waiting := {}           # o mesmo, esperando a cabine lá embaixo

var net_y := TOP_Y          # na sala de um amigo: altura que ele mandou
var _goal := 0.0
var _rest := INF            # chão de verdade, logo abaixo do fundo
var _look := 0.0            # s até olhar o chão de novo
var _shut := 0              # ms até aceitar outra carga: na sala de um amigo, a cabine demora a sair
var _wait := 0.0
var _cabin := Node3D.new()
var _cable := MeshInstance3D.new()
var _load_mesh: Node3D
var _heap: Node3D
var _motor := Sfx.loop_3d("broca", 0.14, 14.0)


func _ready() -> void:
	add_child(_cabin)
	Models.put(_cabin, "cabine", Vector3.ZERO)
	_load_mesh = Models.put(_cabin, "carga", Vector3.ZERO)
	_load_mesh.hide()
	_heap = Models.put(self, "monte", Vector3.ZERO, 0.0, 0.35)   # carga que espera a cabine voltar
	_heap.hide()
	var lamp := OmniLight3D.new()
	lamp.position.y = 1.7
	lamp.light_color = Color(1.0, 0.85, 0.6)
	lamp.light_energy = 0.7
	lamp.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
	lamp.omni_range = 7.0
	_cabin.add_child(lamp)
	_motor.pitch_scale = 1.6
	_cabin.add_child(_motor)
	var rope := Shape.rod(0.02, 0.02, 1.0, 5)
	rope.material = Shape.mat(Color(0.18, 0.16, 0.22))
	_cable.mesh = rope
	add_child(_cable)
	_build_frame()
	_move_cabin()


## Passarela e pórtico, da beira do gramado até a coluna.
func _build_frame() -> void:
	var side := signf(column.x)
	var from := column.x + side * (HALF + 0.05)
	var length := absf(side * 9.0 - from)
	terrain.paved[self] = Rect2(minf(from, side * 9.0) - 0.3, column.y - 1.0, length + 0.6, 2.0)   # sem grama entre as tábuas
	Shape.solid(self, Vector3(length, 0.12, 1.5), Vector3((from + side * 9.0) / 2.0, 0.06, column.y))
	_row("passarela", from, side * 9.0, 0.0)
	_row("viga", column.x - side * 0.3, side * 8.6, 3.2)
	Models.put(self, "torre", Vector3(side * 8.6, 0, column.y), 0.0 if side > 0.0 else PI)
	Models.put(self, "roldana", Vector3(column.x, 3.0, column.y))


## Módulos de 1 m lado a lado, de `from` até `to`.
func _row(id: String, from: float, to: float, height: float) -> void:
	var n := ceili(absf(to - from))
	var step := (to - from) / n
	var places: Array[Transform3D] = []
	for i in n:
		places.append(Transform3D(Basis.from_scale(Vector3(absf(step), 1, 1)), Vector3(from + step * (i + 0.5), height, column.y)))
	Models.many(self, id, places)


func restore(depth: float) -> void:
	bottom = depth
	_goal = depth


## Cavaram em `at`: o fundo do elevador acompanha.
func follow(at: Vector3) -> void:
	if _across(at) < REACH:
		_goal = minf(_goal, at.y)


func _across(p: Vector3) -> float:
	return Vector2(p.x - column.x, p.z - column.y).length()


func at_bottom() -> bool:
	return target == 0 and y <= bottom + 0.3


func at_top() -> bool:
	return target == 0 and y >= TOP_Y - 0.01


func _physics_process(delta: float) -> void:
	if Net.guest:
		y = net_y if absf(net_y - y) > 4.0 else lerpf(y, net_y, 1.0 - exp(-16.0 * delta))
		_motor.stream_paused = target == 0
		_move_cabin()
		return
	if bottom > _goal + 0.1:
		var resting := at_bottom()
		bottom = maxf(bottom - 0.12, _goal)
		terrain.dig(Vector3(column.x, bottom + 0.5, column.y), 1.35, 50.0)
		_rest = INF
		_look = 0.0
		if resting:
			y = minf(y, bottom + 0.1)
	else:
		_settle(delta)
	_wait -= delta
	if _wait <= 0.0:
		if target != 0:
			_travel(delta)
		elif at_top() and bottom < -1.5:
			target = -1   # volta sozinho para buscar mais
		elif not waiting.is_empty() and at_bottom():
			_fill()
			target = 1
			_wait = 0.35
	_motor.stream_paused = target == 0 or _wait > 0.0
	_load_mesh.visible = not cargo.is_empty()
	_heap.visible = not waiting.is_empty() and not at_bottom()
	_heap.position = Vector3(column.x, bottom, column.y)
	_move_cabin()


## Cavaram embaixo do poço, ou ele abriu para uma caverna: a cabine desce até encostar no chão.
func _settle(delta: float) -> void:
	_look -= delta
	if _look <= 0.0:
		_look = 0.3
		var ground := terrain.floor_below(column.x, column.y, bottom)
		if ground < bottom - 1.5:
			_goal = ground + 0.85   # o poço abre isso abaixo do fundo
			return
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:   # apoia no canto mais alto
			ground = maxf(ground, terrain.floor_below(column.x + corner.x * HALF, column.y + corner.y * HALF, bottom))
		_rest = ground
	if _rest < bottom:
		var resting := at_bottom()
		bottom = maxf(bottom - 0.06, _rest)
		_goal = minf(_goal, bottom)
		if resting:
			y = minf(y, bottom + 0.1)


## kg por viagem.
func holds() -> float:
	return Game.best("cabine", Balance.CABINE)


## Tem alguém junto da cabine?
func attended() -> bool:
	return _beside(player.position) or Net.avatars.values().any(func(a: Avatar) -> bool: return _beside(a.goal))


func _beside(p: Vector3) -> bool:
	return absf(p.y - bottom) < 3.0 and _across(p) < NEAR * Game.mult("alcance")


## Enche a cabine até o limite. Quem põe carga já respeita o limite; só sobra algo se dois amigos puserem juntos, e isso vai na próxima.
func _fill() -> void:
	var part := minf(holds() / maxf(Game.weight(waiting.mochila), 0.01), 1.0)
	cargo = {"mochila": {}, "tralhas": waiting.tralhas}
	for k: String in waiting.mochila:
		cargo.mochila[k] = waiting.mochila[k] * part
		waiting.mochila[k] -= cargo.mochila[k]
	waiting.tralhas = {}
	if part >= 1.0:
		waiting = {}


func _travel(delta: float) -> void:
	y += target * Balance.JOGADOR.elevador * Game.mult("elevador") * delta
	if target > 0 and y >= TOP_Y:
		y = TOP_Y
		target = 0
		_wait = 0.8
		if not cargo.is_empty():
			delivered.emit(cargo)
			cargo = {}
	elif target < 0 and y <= bottom + 0.1:
		y = bottom + 0.1
		target = 0
		_wait = 0.2


func _move_cabin() -> void:
	_cabin.position = Vector3(column.x, y, column.y)
	var length := 3.0 - (y + 2.6)
	_cable.visible = length > 0.01
	_cable.scale.y = maxf(length, 0.01)
	_cable.position = Vector3(column.x, 3.0 - length / 2.0, column.y)


func show_load(on: bool) -> void:
	_load_mesh.visible = on


## Recebe uma carga a qualquer hora; se a cabine está fora, ela espera no fundo do poço.
func take(what: Dictionary) -> void:
	for part: String in ["mochila", "tralhas"]:
		var pile: Dictionary = waiting.get_or_add(part, {})
		for k: String in what[part]:
			pile[k] = pile.get(k, 0) + what[part][k]


## Tudo que está no elevador, para o jogo salvo não perder nada.
func loads() -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for c in [cargo, waiting]:
		if not c.is_empty():
			all.append(c)
	return all


func center(p: Vector3) -> Vector3:
	return Vector3(column.x, p.y + 1.0, column.y)


func in_reach(p: Vector3) -> bool:
	return p.y < -1.0 and bottom < -1.5 and _beside(p) and Game.sale_value() > 0.0


func prompt() -> Array:
	if not _open():
		return ["A cabine já volta", false]
	var what := "a carga" if Game.load_kg() <= holds() else "%s kg" % Game.milhar(holds())
	var v := Game.sale_value(holds())
	return ["Mandar %s por %s" % [what, Game.reais(v * Game.mult("preco_esteira"))] if has_belt else "Mandar %s por %s, com 30%% de frete" % [what, Game.reais(v * (1.0 - Balance.FRETE))], true]


## A cabine está embaixo e vazia.
func _open() -> bool:
	return at_bottom() and waiting.is_empty() and Time.get_ticks_msec() >= _shut


func use() -> void:
	if not _open():
		return
	_shut = Time.get_ticks_msec() + 800
	Sfx.play("terra", 0.45)
	_throw()
	var load := Game.take_sale(holds())
	if Net.guest:
		Net.lift_send.rpc_id(1, load)
	else:
		take(load)


## Torrões voam da mochila até a cabine, ou até o fundo do poço.
func _throw() -> void:
	var from := player.camera.global_position + player.camera.global_basis * Vector3(0.1, -0.7, -1.1)
	var to := Vector3(column.x, clampf(y + 0.4, bottom + 0.4, player.position.y + 2.0), column.y)
	for i in 9:
		var lump := Models.put(self, "torrao", from, i * 1.3, 0.3)
		var tw := lump.create_tween()
		tw.tween_interval(i * 0.03)
		tw.tween_method(func(t: float) -> void:
			lump.scale = Vector3.ONE * lerpf(0.3, 0.8 + 0.15 * (i % 3), t)
			lump.position = from.lerp(to + Vector3((i % 3 - 1) * 0.25, 0, (i / 3 - 1) * 0.25), t) + Vector3.UP * sin(t * PI) * 0.9, 0.0, 1.0, 0.45)
		tw.tween_callback(lump.queue_free)
