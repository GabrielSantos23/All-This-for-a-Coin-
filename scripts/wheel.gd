class_name Wheel
extends Control
## Roda de gestos: segurar T abre, o mouse (ou 1 a 9 e 0) escolhe e soltar faz. O jogo continua atrás.

const OUT := 410.0
const HOLE := 118.0
const MID := 292.0           # do centro ao boneco
const ROW := 5              # bonecos por linha da folha
const CELL := 300            # px de cada boneco na folha
const ROOM := 2.7            # m de cada boneco na folha
const NEED := 26.0           # px de mouse antes de valer: um esbarrão não escolhe

var player: Player
var picked := -1
var _pull := Vector2.ZERO    # para onde o mouse foi desde que abriu
var _sheet: SubViewport      # você fazendo os gestos, lado a lado
var _cast: Array[Avatar] = []
var _worn := {}              # com que roupa a folha foi montada


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func open() -> void:
	picked = -1
	_pull = Vector2.ZERO
	_dress_up()
	_sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	show()
	Sfx.play("clique", 0.2)


func close(go := false) -> void:
	_still(picked)
	hide()
	_sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if go and picked >= 0:
		player.start_emote(Emote.TODOS.keys()[picked])


## Monta a folha na primeira vez, e de novo se você trocou de roupa.
func _dress_up() -> void:
	if _worn == Net.me():
		return
	_worn = Net.me()
	_cast.clear()
	if _sheet:
		_sheet.queue_free()
	_sheet = SubViewport.new()
	_sheet.size = Vector2i(CELL * ROW, CELL * 2)
	_sheet.own_world_3d = true
	_sheet.transparent_bg = true
	_sheet.msaa_3d = Viewport.MSAA_4X
	add_child(_sheet)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = ROOM * 2.0
	eye.position = Vector3(ROOM * 2.0, 1.02 - ROOM * 0.5, 12.0)
	eye.environment = Environment.new()
	eye.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	eye.environment.ambient_light_color = Color("fff1dc")
	eye.environment.ambient_light_energy = 0.75
	_sheet.add_child(eye)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.5, 0)
	_sheet.add_child(sun)
	for i in Emote.TODOS.size():
		var id: String = Emote.TODOS.keys()[i]
		var a := Avatar.new()
		a.look = _worn
		a.position = Vector3((i % ROW) * ROOM, -floorf(i / float(ROW)) * ROOM, 0)
		a.yaw = PI + (0.3 if id != "aponta" else -1.25)   # de frente, o dedo some no peito
		if id == "soneca":   # deitado, só se entende de lado
			a.yaw = PI / 2.0
			a.position += Vector3(-0.95, 0.45, 0)
		elif id == "viva":   # sobra espaço para o pulo
			a.position.y -= 0.3
		_sheet.add_child(a)
		a._tag.hide()
		a.set_process(false)   # quem anda com o tempo é a roda
		_cast.append(a)
		_still(i)


## Volta o boneco `i` para a pose de foto.
func _still(i: int) -> void:
	if i < 0 or i >= _cast.size():
		return
	var id: String = Emote.TODOS.keys()[i]
	_act(i)
	if Emote.TODOS[id].has("dupla"):
		_cast[i].met = Emote.TODOS[id].foto
		_cast[i]._emote_t = 1.0
		_cast[i]._perform(0.0)
	else:
		_cast[i]._perform(Emote.TODOS[id].foto)


## Na roda, os gestos em dupla já aparecem respondidos.
func _act(i: int) -> void:
	_cast[i].act(Emote.TODOS.keys()[i])
	if Emote.TODOS.values()[i].has("dupla"):
		_cast[i].met = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	if Game.busy or player.watch:
		close()
	elif not Input.is_action_pressed("emote"):   # e não o aviso de soltar, que se perde se a janela sai do foco
		close(true)
	if picked >= 0:
		_cast[picked]._perform(delta)
		if _cast[picked].emote == "":
			_act(picked)
	queue_redraw()


## Antes da câmera e das ferramentas, que usam o mouse e os números.
func _input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("emote") and not Game.busy and not player.watch:
			open()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		_pull = (_pull + event.screen_relative).limit_length(90.0)
		if _pull.length() > NEED:
			_choose(posmod(roundi((_pull.angle() + PI / 2.0) / TAU * Emote.TODOS.size()), Emote.TODOS.size()))
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and picked < 0:
			return get_viewport().set_input_as_handled()
		close(event.button_index == MOUSE_BUTTON_LEFT)
	elif event.is_action_pressed("pause"):
		close()
	elif event is InputEventKey and event.pressed and event.physical_keycode - KEY_0 in range(10):
		picked = posmod(event.physical_keycode - KEY_0 - 1, 10)
		close(true)
	else:
		return   # andar continua valendo
	get_viewport().set_input_as_handled()


func _choose(i: int) -> void:
	if i != picked:
		_still(picked)
		picked = i
		_act(i)
		Sfx.play("clique", 0.08, 1.5)


func _draw() -> void:
	var mid := size / 2.0
	var n := Emote.TODOS.size()
	var bold := Ui.font(800)
	draw_circle(mid + Vector2(0, 6), OUT + 4.0, Color(Ui.INK, 0.55), true, -1.0, true)
	draw_circle(mid, OUT + 4.0, Ui.INK, true, -1.0, true)
	for i in n:
		var on := i == picked
		var way := Vector2.from_angle(i * TAU / n - PI / 2.0)
		var slice := PackedVector2Array()
		var half := PI / n
		for k in 13:
			slice.append(mid + way.rotated(lerpf(-half, half, k / 12.0) * 0.985) * OUT)
		for k in 13:
			slice.append(mid + way.rotated(lerpf(half, -half, k / 12.0) * 0.96) * HOLE)
		draw_colored_polygon(slice, Ui.ACTION if on else Ui.PAPER)
		slice.append(slice[0])
		draw_polyline(slice, Ui.INK, 4.0, true)
	for i in n:   # por cima de todas as fatias: braço aberto passa da linha
		var at := mid + Vector2.from_angle(i * TAU / n - PI / 2.0) * MID
		var tall := 168.0 if i == picked else 150.0
		draw_texture_rect_region(_sheet.get_texture(), Rect2(at + Vector2(-tall / 2.0, 36.0 - tall * 0.878), Vector2(tall, tall)), Rect2(i % ROW * CELL, floorf(i / float(ROW)) * CELL, CELL, CELL))
	for i in n:
		var at := mid + Vector2.from_angle(i * TAU / n - PI / 2.0) * MID
		var label: String = Emote.TODOS.values()[i].nome
		draw_string(bold, at + Vector2(-80, 58), label, HORIZONTAL_ALIGNMENT_CENTER, 160, 20, Ui.INK)
	draw_circle(mid, HOLE - 4.0, Ui.INK, true, -1.0, true)
	draw_circle(mid, HOLE - 8.0, Ui.PAPER, true, -1.0, true)
	var lines: Array = ["Mexa o", "mouse"] if picked < 0 else ["Solte T", "para fazer"]
	for k in 2:
		draw_string(bold, mid + Vector2(-90, -4 + k * 28), lines[k], HORIZONTAL_ALIGNMENT_CENTER, 180, 24, Ui.INK)
