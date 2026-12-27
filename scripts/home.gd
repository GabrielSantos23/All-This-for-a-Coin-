class_name Home
extends Hideout
## A sua casa por dentro. Fica no alto, longe de tudo: a porta do quintal leva até lá.
## Os móveis são melhorias do ramo "casa"; a estante mostra troféus de quem joga aqui e as lembranças do buraco.

const AT := Vector3(0, 90, 70)
const WIDE := 5.6            # m do meio à parede
const DEEP := 4.0
const TALL := 3.2
const DOOR := Vector3(0, 1.2, 16.4)   # no quintal

signal catalog
signal moved                 # passou pela porta

var _stale := true
var _put := {}               # móvel -> já está na sala
var _fish: Node3D
var _globe: Node3D
var _screen: Label3D
var _glass: StandardMaterial3D
var _channel := 0
var _trophy := 0
var _cups: MultiMeshInstance3D
var _cup_n := -1
var _keepsakes := Node3D.new()
var _keep_spot: Spot
var _cup_spot: Spot


static func inside(p: Vector3) -> bool:
	return absf(p.x - AT.x) < WIDE + 0.5 and absf(p.z - AT.z) < DEEP + 0.5 and p.y > AT.y - 1.0 and p.y < AT.y + TALL + 0.5


func _ready() -> void:
	position = AT
	_shell()
	var out := Spot.make(get_parent(), player, DOOR, "Entrar em casa", go_in)
	out.reach = 2.6
	Spot.make(self, player, Vector3(0, 1.2, DEEP - 0.2), "Voltar ao quintal", go_out)
	Spot.make(self, player, Vector3(1.75, 1.3, DEEP - 0.3), "Ver catálogo de móveis", func() -> void: catalog.emit())
	for k in 3:   # revistas de móveis
		Shape.add(self, Shape.box(Vector3(0.32, 0.03, 0.24)), Shape.mat([Color("e8473a"), Color("ffc93c"), Color("2fa08a")][k]), Vector3(1.75, 0.97 + k * 0.03, DEEP - 0.42), Vector3(0, 0.3 * k - 0.2, 0))
	Shape.add(self, Shape.box(Vector3(0.8, 0.95, 0.45)), Shape.mat(Color("8a5630"), "madeira", 0.8), Vector3(1.75, 0.475, DEEP - 0.35))
	# Estante de troféus à esquerda, lembranças à direita da janela.
	for y: float in [1.05, 1.6, 2.15]:
		Shape.add(self, Shape.box(Vector3(0.34, 0.05, 3.0)), Shape.mat(Color("b8763e"), "madeira", 0.8), Vector3(-WIDE + 0.18, y, -0.9))
	_sign("TROFÉUS", Vector3(-WIDE + 0.06, 2.8, -0.9), PI / 2.0, 0.0026)
	_cup_spot = Spot.make(self, player, Vector3(-WIDE + 0.5, 1.4, -0.9), "", _read_trophy)
	_cup_spot.reach = 3.0
	for y: float in [1.05, 1.75]:
		Shape.add(self, Shape.box(Vector3(0.36, 0.05, 2.7)), Shape.mat(Color("b8763e"), "madeira", 0.8), Vector3(WIDE - 0.18, y, -1.9))
	_sign("LEMBRANÇAS DO BURACO", Vector3(WIDE - 0.06, 2.55, -1.9), -PI / 2.0, 0.0024)
	add_child(_keepsakes)
	_keep_spot = Spot.make(self, player, Vector3(WIDE - 0.5, 1.4, -1.9), "", _keep_one)
	_keep_spot.reach = 3.0
	Game.changed.connect(func() -> void: _stale = true)


func _process(_delta: float) -> void:
	visible = player.position.y > AT.y - 20.0
	if not visible:
		return
	if _stale:   # só com você em casa: longe dela, cada conquista travava um quadro
		_refresh()
	var t := Time.get_ticks_msec() * 0.001
	if _fish:
		_fish.position.x = sin(t * 0.7) * 0.36
		_fish.rotation.y = 0.0 if cos(t * 0.7) > 0.0 else PI
	if _globe:
		_globe.rotation.y = t * 0.6


func go_in() -> void:
	Sfx.play("porta", 0.5, 1.3)
	player.position = AT + Vector3(0, 0.05, DEEP - 1.3)
	player.velocity = Vector3.ZERO
	player.rotation.y = 0.0
	player.pitch = -0.1
	moved.emit()


func go_out() -> void:
	Sfx.play("porta", 0.5, 1.3)
	player.position = Vector3(DOOR.x, 0.1, DOOR.z - 1.2)
	player.velocity = Vector3.ZERO
	player.rotation.y = 0.0
	moved.emit()


# ---------------------------------------------------------------- o que muda

func _refresh() -> void:
	_stale = false
	for id: String in Balance.MELHORIAS:
		if Balance.MELHORIAS[id].ramo == "casa" and Game.owned.has(id) and not _put.has(id):
			_put[id] = true
			_place(id)
			_indoors()
	if Feats.done.size() != _cup_n:
		_cup_n = Feats.done.size()
		if _cups:
			_cups.queue_free()
		var spots: Array[Transform3D] = []
		for i in _cup_n:
			spots.append(Transform3D(Basis(Vector3.UP, PI / 2.0).scaled(Vector3.ONE * 0.72), Vector3(-WIDE + 0.2, 1.08 + (i % 3) * 0.55, -2.3 + (i / 3) * 0.225)))
		_cups = Models.many(self, "trofeu", spots) if spots else null
		_indoors()
	_cup_spot.ok = _cup_n > 0
	_cup_spot.text = "Ver troféus, %d de %d" % [_cup_n, FeatList.TODAS.size()] if _cup_n else "Estante vazia. Cada conquista vira um troféu"
	var kinds := _kinds()
	if _keepsakes.get_child_count() != Game.kept.size():
		for c in _keepsakes.get_children():
			_keepsakes.remove_child(c)
			c.queue_free()
		for i in kinds.size():
			if Game.kept.has(kinds[i]):
				Models.put(_keepsakes, {"relíquia": "reliquia", "picolé": "picole", "cogumelo": "cogumelo1"}.get(kinds[i], kinds[i]), Vector3(WIDE - 0.2, (1.08 if i < 5 else 1.78) + 0.12, -3.0 + (i % 5) * 0.55), -PI / 2.0, 0.9 if kinds[i] != "cogumelo" else 0.5)
		_indoors()
	var fresh := _fresh()
	_keep_spot.ok = not fresh.is_empty()
	_keep_spot.text = "Guardar de lembrança: %s" % (Balance.TRALHAS[fresh[0]].nome as String).to_lower() if fresh else ("Estante completa. Que vista" if Game.kept.size() == kinds.size() else "Traga uma tralha de cada tipo, %d de %d" % [Game.kept.size(), kinds.size()])


static func _kinds() -> Array:
	return Balance.TRALHAS.keys().filter(func(k: String) -> bool: return not Balance.TRALHAS[k].has("litros"))


## As que estão na mochila e ainda não estão na estante.
func _fresh() -> Array:
	return _kinds().filter(func(k: String) -> bool: return not Game.kept.has(k) and Game.trinkets.get(k, 0) > 0)


func _keep_one() -> void:
	var fresh := _fresh()
	if fresh.is_empty():
		return
	Game.hand_over(fresh[0], 1)
	Sfx.play("item", 0.5)
	if Net.guest:
		Net.keep.rpc_id(1, fresh[0])
	else:
		keep(fresh[0])


## Só o dono: a estante é da casa. Completa, rende um prêmio.
func keep(kind: String) -> void:
	if Game.kept.has(kind) or kind not in _kinds():
		return
	Game.kept[kind] = true
	if Game.kept.size() == _kinds().size():
		Game.earn(Balance.LEMBRANCAS)
		if Net.on:
			Net.shelf_full.rpc()
		shelf_full()
	Game.changed.emit()
	Game.save()


func shelf_full() -> void:
	Feats.add("lembranca")
	Sfx.play("recorde", 0.5)
	said.emit("Estante completa", "Um museu ofereceu %s só para olhar. Você aceitou" % Game.reais(Balance.LEMBRANCAS))


func _read_trophy() -> void:
	var mine: Array = Feats.done.keys()
	if mine.is_empty():
		return
	_trophy %= mine.size()
	var f: Dictionary = FeatList.TODAS[mine[_trophy]]
	said.emit(f.nome, f.texto)
	Sfx.play("clique", 0.4)
	_trophy += 1


func _zap() -> void:
	_channel = (_channel + 1) % Texts.CANAIS.size()
	_screen.text = Texts.CANAIS[_channel][1]
	_glass.albedo_color = [Color("4a6fa5"), Color("5a9a8a"), Color("7a8f4a"), Color("a0527a")][_channel]
	Sfx.play("clique", 0.5, 0.8)
	said.emit(Texts.CANAIS[_channel][0], (Texts.CANAIS[_channel][1] as String).replace("\n", " "))


# ---------------------------------------------------------------- construção

func _shell() -> void:
	var wall := Shape.mat(Color("f0d9a8"), "reboco", 0.4)
	_slab(Vector3(-WIDE, -0.3, -DEEP), Vector3(WIDE, 0, DEEP), Shape.mat(Color("a8703f"), "madeira", 0.6))
	_slab(Vector3(-WIDE, TALL, -DEEP), Vector3(WIDE, TALL + 0.3, DEEP), Shape.mat(Color("fff4de")))
	for s: float in [-1.0, 1.0]:
		_slab(Vector3(s * WIDE, 0, -DEEP), Vector3(s * (WIDE + 0.3), TALL, DEEP), wall)
		_slab(Vector3(-WIDE, 0, s * DEEP), Vector3(WIDE, TALL, s * (DEEP + 0.3)), wall)
		Shape.add(self, Shape.box(Vector3(WIDE * 2.0, 0.16, 0.05)), Shape.mat(Color("fff4de")), Vector3(0, 0.08, s * (DEEP - 0.02)))
	# Porta, e uma janela que só mostra céu.
	Shape.add(self, Shape.box(Vector3(1.3, 2.3, 0.1)), Shape.mat(Color("2fa08a"), "madeira", 0.8), Vector3(0, 1.15, DEEP - 0.04))
	Shape.add(self, Shape.box(Vector3(1.55, 2.45, 0.05)), Shape.mat(Color("fff4de")), Vector3(0, 1.2, DEEP - 0.01))
	Shape.add(self, Shape.ball(0.06), Shape.mat(Color("ffc93c")), Vector3(-0.5, 1.1, DEEP - 0.12))
	var sky := StandardMaterial3D.new()
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.albedo_color = Color("9fdcf0")
	Shape.add(self, Shape.box(Vector3(2.0, 1.3, 0.04)), sky, Vector3(2.6, 1.75, -DEEP + 0.02))
	for b: Array in [[Vector3(2.2, 0.1, 0.1), Vector3(0, 0.68, 0)], [Vector3(2.2, 0.1, 0.1), Vector3(0, -0.68, 0)], [Vector3(0.08, 1.4, 0.1), Vector3(-1.05, 0, 0)], [Vector3(0.08, 1.4, 0.1), Vector3(1.05, 0, 0)], [Vector3(0.06, 1.4, 0.07), Vector3.ZERO]]:
		Shape.add(self, Shape.box(b[0]), Shape.mat(Color("fff4de")), Vector3(2.6, 1.75, -DEEP + 0.05) + b[1])
	_lamp(Vector3(-2.2, 2.8, 0.2), Color(1.0, 0.9, 0.72), 8.0, 1.5)
	_lamp(Vector3(2.4, 2.8, 0.2), Color(1.0, 0.9, 0.72), 8.0, 1.5)
	_indoors()


## Cada móvel tem o seu canto; ninguém precisa arrumar nada.
func _place(id: String) -> void:
	match id:
		"planta": Models.put(self, "arvorezinha", Vector3(-4.9, 0, 3.2), 0.4, 0.42)
		"abajur":
			Models.put(self, "abajur", Vector3(-3.6, 0, -3.4))
			_lamp(Vector3(-3.6, 1.6, -3.2), Color(1.0, 0.75, 0.4), 4.5, 1.6)
		"tapete":
			Shape.add(self, Shape.box(Vector3(3.4, 0.03, 2.4)), Shape.mat(Color("b5382f")), Vector3(-1.7, 0.015, -0.9))
			Shape.add(self, Shape.box(Vector3(2.9, 0.035, 1.9)), Shape.mat(Color("ffe08a")), Vector3(-1.7, 0.018, -0.9))
		"sofa":
			_heavy("sofa", Vector3(-1.7, 0, 0.9), PI, Vector3(2.3, 0.8, 0.9))
			Models.put(self, "mesinha", Vector3(-1.7, 0, -0.6))
		"cama": _heavy("cama", Vector3(4.55, 0, 1.6), PI, Vector3(1.7, 0.6, 2.3))
		"teve":
			Shape.add(self, Shape.box(Vector3(1.7, 0.5, 0.5)), Shape.mat(Color("7e4c2a"), "madeira", 0.8), Vector3(-1.7, 0.25, -DEEP + 0.35))
			Shape.add(self, Shape.box(Vector3(1.5, 1.05, 0.4)), Shape.mat(Color("2e2a3a")), Vector3(-1.7, 1.03, -DEEP + 0.35))
			Shape.solid(self, Vector3(1.7, 1.5, 0.5), Vector3(-1.7, 0.75, -DEEP + 0.35))
			_glass = StandardMaterial3D.new()
			_glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_glass.albedo_color = Color("4a6fa5")
			Shape.add(self, Shape.box(Vector3(1.32, 0.86, 0.02)), _glass, Vector3(-1.7, 1.03, -DEEP + 0.56))
			_screen = _sign(Texts.CANAIS[0][1], Vector3(-1.7, 1.03, -DEEP + 0.58), 0.0, 0.00125)
			_screen.outline_size = 10
			_screen.width = 1000.0
			_screen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			Spot.make(self, player, Vector3(-1.7, 1.1, -DEEP + 0.8), "Mudar de canal", _zap)
		"geladeira": _heavy("geladeira", Vector3(0.0, 0, -DEEP + 0.42), 0.0, Vector3(0.85, 1.8, 0.75))
		"cozinha": _heavy("cozinha", Vector3(2.3, 0, -DEEP + 0.34), 0.0, Vector3(2.1, 0.95, 0.65))
		"retrato": Models.put(self, "quadro_dono", Vector3(-3.7, 2.1, -DEEP + 0.02))
		"aquario":
			var tank := _heavy("aquario", Vector3(-3.4, 0, DEEP - 0.3), PI, Vector3(1.3, 1.4, 0.5))
			_fish = tank.find_child("peixe*", true, false)
		"vitrola":
			_heavy("vitrola", Vector3(3.2, 0, DEEP - 0.4), PI, Vector3(1.0, 1.5, 0.7))
			Spot.make(self, player, Vector3(3.2, 1.2, DEEP - 0.9), "Trocar a música", func() -> void:
				Sfx.next_song()
				Sfx.play("clique", 0.5))
		"banheira": _heavy("banheira", Vector3(1.4, 0, 1.3), PI / 2.0, Vector3(1.6, 0.7, 0.8))
		"lustre": _globe = Models.put(self, "globo", Vector3(0.2, TALL - 0.7, -0.4))
		"pato": _heavy("pato_ouro", Vector3(-4.9, 0, -3.3), PI / 4.0, Vector3(0.6, 1.2, 0.6))
