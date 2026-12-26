class_name Lift
extends Node3D
## Elevador de carga. O pórtico se apoia no gramado; a cabine desce até onde o buraco for.

const HALF := 0.85          # meia largura da cabine
const TOP_Y := 0.06
const NEAR := 3.3           # distância para usar com E
const REACH := 6.0          # o que se cava até aqui puxa o fundo para baixo

signal delivered(cargo: Dictionary)

var terrain: Terrain
var player: Player
var has_belt := false
var column := Vector2.ZERO
var bottom := 0.0
var y := TOP_Y
var target := 0             # 1 = subindo, -1 = descendo, 0 = parado
var cargo := {}             # {"mochila", "tralhas"} despachados sem o jogador

var net_y := TOP_Y          # na sala de um amigo: altura que ele mandou
var _rode := false          # já andou desde que você embarcou
var _stood := 0.0           # s a bordo sem sair do lugar
var _goal := 0.0
var _wait := 0.0
var _cabin := AnimatableBody3D.new()
var _cable := MeshInstance3D.new()
var _load_mesh: Node3D
var _motor := Sfx.loop_3d("motor")


func _ready() -> void:
	_cabin.sync_to_physics = false
	add_child(_cabin)
	Models.put(_cabin, "cabine", Vector3.ZERO)
	_load_mesh = Models.put(_cabin, "carga", Vector3.ZERO)
	_load_mesh.hide()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HALF * 2.0, 0.12, HALF * 2.0)
	shape.shape = box
	shape.position.y = -0.06
	_cabin.add_child(shape)
	var lamp := OmniLight3D.new()
	lamp.position.y = 1.7
	lamp.light_color = Color(1.0, 0.85, 0.6)
	lamp.light_energy = 1.4
	lamp.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
	lamp.omni_range = 7.0
	_cabin.add_child(lamp)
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
	if Vector2(at.x - column.x, at.z - column.y).length() < REACH:
		_goal = minf(_goal, at.y)


func at_bottom() -> bool:
	return target == 0 and y <= bottom + 0.3


func at_top() -> bool:
	return target == 0 and y >= TOP_Y - 0.01


## A bordo quando ela anda, você vai junto, mesmo que outra pessoa tenha chamado.
func _carry(delta: float) -> void:
	if player.riding == null and target != 0 and _over(player.position) and absf(player.position.y - y) < 0.6:
		player.riding = self
		_stood = 0.0
	if player.riding != self:
		_rode = false
		return
	_rode = _rode or target != 0
	_stood = 0.0 if target != 0 else _stood + delta
	# Chegou de verdade, e não só no aviso: solto antes, você atravessaria o piso. Ou o dono da sala não ouviu.
	if Net.guest and (_rode and target == 0 and absf(y - net_y) < 0.02 or _stood > 2.0):
		y = net_y
		player.position = Vector3(column.x, y + 0.02, column.y)
		player.riding = null
		if _rode and has_belt and at_top() and Game.load_value() > 0.0:
			Net.lift_send.rpc_id(1, Game.take_load(), false)


func _physics_process(delta: float) -> void:
	_carry(delta)
	if Net.guest:
		y = net_y if absf(net_y - y) > 4.0 else lerpf(y, net_y, 1.0 - exp(-16.0 * delta))
		_motor.stream_paused = target == 0
		_move_cabin()
		return
	if bottom > _goal + 0.1:
		var resting := at_bottom()
		bottom = maxf(bottom - 0.12, _goal)
		terrain.dig(Vector3(column.x, bottom + 0.5, column.y), 1.35, 50.0)
		if bottom <= _goal + 0.1:   # abriu para uma caverna? vai até o chão dela
			var ground := terrain.floor_below(column.x, column.y, bottom)
			if ground < bottom - 1.5:
				_goal = ground
		if resting:
			y = minf(y, bottom + 0.1)
	_wait -= delta
	if target != 0 and _wait <= 0.0:
		_travel(delta)
	elif target == 0 and _wait <= 0.0 and has_belt and at_top() and player.riding == null and not _on_board() and bottom < -1.5:
		target = -1   # com a esteira, volta sozinho para buscar mais
	_motor.stream_paused = target == 0 or _wait > 0.0
	_move_cabin()


func _travel(delta: float) -> void:
	# Espera se o jogador está embaixo da cabine que desce.
	if _blocked():
		return
	y += target * Balance.JOGADOR.elevador * Game.mult("elevador") * delta
	if target > 0 and y >= TOP_Y:
		y = TOP_Y
		_arrive()
	elif target < 0 and y <= bottom + 0.1:
		y = bottom + 0.1
		_arrive()


func _blocked() -> bool:
	return target < 0 and Net.bodies().any(func(p: Vector3) -> bool: return p.y < y - 0.1 and p.y > y - 2.4 and _over(p, HALF + 0.3))


func _arrive() -> void:
	var up := target > 0
	target = 0
	_wait = 0.8
	Sfx.play("queda", 0.25)
	if player.riding == self:
		player.riding = null
		if up and has_belt:
			cargo = Game.take_load()
	if up and not cargo.is_empty():
		delivered.emit(cargo)
		cargo = {}
	_load_mesh.hide()


func _move_cabin() -> void:
	_cabin.position = Vector3(column.x, y, column.y)
	var length := 3.0 - (y + 2.6)
	_cable.visible = length > 0.01
	_cable.scale.y = maxf(length, 0.01)
	_cable.position = Vector3(column.x, 3.0 - length / 2.0, column.y)


func show_load(on: bool) -> void:
	_load_mesh.visible = on


func _over(p: Vector3, half := HALF) -> bool:
	return absf(p.x - column.x) < half and absf(p.z - column.y) < half


func _on_board() -> bool:
	return Net.bodies().any(func(p: Vector3) -> bool: return _over(p) and absf(p.y - y) < 0.6)


## Pedido para subir (1) ou descer (-1).
func go(way: int) -> void:
	if Net.guest:
		Net.lift_go.rpc_id(1, way)
	elif target == 0:
		target = way
		_wait = maxf(_wait, 0.2)


## Manda uma carga para cima sem ninguém a bordo.
func dispatch(what: Dictionary) -> void:
	cargo = what
	_load_mesh.show()
	target = 1
	_wait = 0.5


func center(p: Vector3) -> Vector3:
	return Vector3(column.x, p.y + 1.0, column.y)


func in_reach(p: Vector3) -> bool:
	if Vector2(p.x - column.x, p.z - column.y).length() > NEAR:
		return false
	return absf(p.y - TOP_Y) < 1.5 or absf(p.y - bottom) < 3.5 or absf(p.y - y) < 1.5


func _cabin_near() -> bool:
	return absf(player.position.y - y) < 3.5


func _can_dispatch() -> bool:
	return has_belt and at_bottom() and not _on_board() and Game.load_value() > 0.0


func prompt() -> Array:
	if _trapped():
		return ["Subir na cabine", true]
	if target != 0:
		return ["Tem gente embaixo do elevador" if _blocked() else "Elevador a caminho", false]
	if not _cabin_near():
		return ["Chamar o elevador", true]
	if _can_dispatch():
		return ["Mandar a carga para a venda, %s" % Game.reais(Game.load_value()), true]
	if at_top():
		return ["Descer de elevador", true] if bottom < -1.5 else ["Cave mais para o elevador ter aonde ir", false]
	return ["Subir de elevador", true]


## A cabine espera porque você está embaixo dela. Com a mochila cheia não dá para cavar uma saída.
func _trapped() -> bool:
	return player.riding == null and _blocked() and player.position.y < y and _over(player.position, HALF + 0.3)


func use() -> void:
	if _trapped():
		Sfx.play("clique", 0.5)
		player.riding = self   # termina de descer com você e solta lá embaixo
		_stood = 0.0
		return
	if target != 0 or at_top() and _cabin_near() and bottom >= -1.5:
		return
	Sfx.play("clique", 0.5)
	if not _cabin_near():
		go(1 if player.position.y > y else -1)
	elif _can_dispatch():
		if Net.guest:
			Net.lift_send.rpc_id(1, Game.take_load(), true)
		else:
			dispatch(Game.take_load())
	else:
		player.riding = self
		_stood = 0.0
		go(-1 if at_top() else 1)
