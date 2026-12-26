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

var _goal := 0.0
var _wait := 0.0
var _cabin := AnimatableBody3D.new()
var _cable := MeshInstance3D.new()
var _load_mesh: MeshInstance3D
var _motor := Sfx.loop_3d("motor")


func _ready() -> void:
	var steel := Shape.mat(Color(0.86, 0.55, 0.16))
	var dark := Shape.mat(Color(0.24, 0.24, 0.28))
	_cabin.sync_to_physics = false
	add_child(_cabin)
	Shape.add(_cabin, Shape.box(Vector3(HALF * 2.0, 0.12, HALF * 2.0)), dark, Vector3(0, -0.06, 0))
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		Shape.add(_cabin, Shape.box(Vector3(0.07, 2.1, 0.07)), steel, Vector3(c.x * 0.8, 1.05, c.y * 0.8))
	Shape.add(_cabin, Shape.box(Vector3(1.75, 0.08, 1.75)), steel, Vector3(0, 2.14, 0))
	_load_mesh = Shape.add(_cabin, Shape.ball(0.62, 0.8, 7), Shape.mat(Terrain.COLORS[0]), Vector3(0, 0.1, 0))
	_load_mesh.hide()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HALF * 2.0, 0.12, HALF * 2.0)
	shape.shape = box
	shape.position.y = -0.06
	_cabin.add_child(shape)
	var lamp := OmniLight3D.new()
	lamp.position.y = 1.95
	lamp.light_color = Color(1.0, 0.85, 0.6)
	lamp.light_energy = 1.4
	lamp.omni_range = 7.0
	_cabin.add_child(lamp)
	_cabin.add_child(_motor)
	var rope := Shape.rod(0.02, 0.02, 1.0, 5)
	rope.material = dark
	_cable.mesh = rope
	add_child(_cable)
	_build_frame(steel, dark)
	_move_cabin()


## Passarela e pórtico, da beira do gramado até a coluna.
func _build_frame(steel: Material, dark: Material) -> void:
	var side := signf(column.x)
	var from := column.x + side * (HALF + 0.05)
	var length := absf(side * 9.0 - from)
	var mid := (from + side * 9.0) / 2.0
	Shape.add(self, Shape.box(Vector3(length, 0.1, 1.5)), dark, Vector3(mid, 0.05, column.y))
	Shape.solid(self, Vector3(length, 0.12, 1.5), Vector3(mid, 0.06, column.y))
	for z: float in [-0.75, 0.75]:
		Shape.add(self, Shape.box(Vector3(length + 1.0, 0.16, 0.1)), steel, Vector3(mid + side * 0.5, 0.0, column.y + z))
		Shape.add(self, Shape.box(Vector3(0.14, 3.2, 0.14)), steel, Vector3(side * 8.6, 1.6, column.y + z))
	var reach := absf(side * 8.6 - column.x)
	Shape.add(self, Shape.box(Vector3(reach + 0.6, 0.18, 0.18)), steel, Vector3((column.x + side * 8.6) / 2.0, 3.2, column.y))
	Shape.add(self, Shape.box(Vector3(0.14, 0.14, 1.64)), steel, Vector3(side * 8.6, 3.2, column.y))
	Shape.add(self, Shape.rod(0.2, 0.2, 0.3, 10), dark, Vector3(column.x, 3.1, column.y), Vector3(PI / 2.0, 0, 0))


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


func _physics_process(delta: float) -> void:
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
	return target < 0 and player.position.y < y - 0.1 and player.position.y > y - 2.4 and _over(player.position, HALF + 0.3)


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
	var length := 3.1 - (y + 2.18)
	_cable.scale.y = maxf(length, 0.01)
	_cable.position = Vector3(column.x, 3.1 - length / 2.0, column.y)


func _over(p: Vector3, half := HALF) -> bool:
	return absf(p.x - column.x) < half and absf(p.z - column.y) < half


func _on_board() -> bool:
	return _over(player.position) and absf(player.position.y - y) < 0.6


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
	if target != 0:
		return ["Saia de baixo do elevador" if _blocked() else "Elevador a caminho", false]
	if not _cabin_near():
		return ["Chamar o elevador", true]
	if _can_dispatch():
		return ["Mandar a carga para a venda, %s" % Game.reais(Game.load_value()), true]
	if at_top():
		return ["Descer de elevador", true] if bottom < -1.5 else ["Cave mais para o elevador ter aonde ir", false]
	return ["Subir de elevador", true]


func use() -> void:
	if target != 0 or at_top() and _cabin_near() and bottom >= -1.5:
		return
	Sfx.play("clique", 0.5)
	if not _cabin_near():
		target = 1 if player.position.y > y else -1
	elif _can_dispatch():
		dispatch(Game.take_load())
	else:
		player.riding = self
		target = -1 if at_top() else 1
	_wait = maxf(_wait, 0.2)
