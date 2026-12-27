class_name Bunker
extends Hideout
## O segredo do vizinho. Uma gruta na terra leva a uma porta vermelha, a um corredor, à sala dos patinhos de borracha e pintinhos de corda e à casa dele.
## Fica fora da grade do terreno, atrás da parede oeste: aqui o chão e as paredes são caixas.
# shortcut: a porta abre para cada pessoa da sala por conta própria; mande pela rede se alguém estranhar o amigo atravessando a porta fechada.

const FLOOR := -7.0
const HOUSE := -4.2                      # chão da sala dele
const BRIBE := Vector3(-28.9, HOUSE, 1.9)   # o baú que compra o seu silêncio
const HIM := Vector3(-28.6, HOUSE - 0.5, -0.4)   # o engradado dele fica escondido no chão
const CONFESSED := 1001                  # em Game.heard: já conversou com ele lá dentro
const OUT := Vector3(-15.4, 0.1, -3.0)   # por onde se sai no quintal
const FLOCK := ["pintinho", "pato", "pintinho", "pato_rei", "pintinho", "pato_marujo", "pintinho", "pato_gala"]
## O que passa na tevê: tools/tv_photos.gd fotografa com os modelos do jogo.
const PHOTOS := ["Hora do banho. Dá para ver que ele é o mais animado", "Jantar à luz de vela. O Reinaldo pediu milho", "Férias na praia. Todos de protetor", "Retrato de família. O Reinaldo ficou por cima, claro", "Aniversário do Reinaldo. Cinco anos, corpinho de três", "Foto do documento do Reinaldo. Saiu sério"]
const SLIDE := 4.5                       # s de cada foto

var neighbor: Npc
var chest: Treasure
var _leaf: Node3D
var _gate: StaticBody3D
var _door: Spot
var _wall := []                          # onde o vizinho mora: [lugar, giro]
var _globe: Node3D
var _screen := StandardMaterial3D.new()
var _photos: Array[Texture2D] = []
var _photo := 0
var _slide := 0.0
var _greeted := false
var _hinted := false


static func inside(p: Vector3) -> bool:
	return p.x < -7.6 and p.x > -32.0 and absf(p.z) < 4.6 and p.y > FLOOR - 1.0 and p.y < -0.6


func _ready() -> void:
	_wall = [neighbor.position, neighbor.rotation.y]
	neighbor.confessed.connect(_confess)
	chest.locked = not Game.heard.has(CONFESSED)
	terrain.protected[self] = AABB(Vector3(-8.1, FLOOR - 1.6, -2.0), Vector3(3.2, 5.0, 4.0))   # ninguém derruba a porta
	_entrance()
	_red_room()
	_living_room()
	_indoors()


func _process(delta: float) -> void:
	var p := player.position
	var indoors := inside(p)
	visible = p.y < 0.5 and p.y > -30.0
	if neighbor.caught and not (indoors and p.x < -8.6):   # também quando se sai pela porta da frente
		neighbor.move_to(_wall[0], _wall[1], false)
	if not visible:
		return
	_globe.rotation.y += delta * 0.7
	_slide += delta
	if _slide > SLIDE:
		_next_photo()
	_screen.albedo_color = Color.WHITE if _slide > 0.12 else Color(0.25, 0.3, 0.4)   # pisca na troca
	if indoors and p.x < -9.2 and not neighbor.caught:   # ele só troca de lugar com você no corredor, sem ver o muro
		neighbor.move_to(HIM, PI / 2.0, true)
		_greeted = false
	if neighbor.caught and p.x < -25.2 and not _greeted:
		_greeted = true
		neighbor._speak("Edemilson", "AI! Quem deixou você entrar pelo porão?" if not Game.heard.has(CONFESSED) else "Ah, é você. Limpou os pés?")
	if not _hinted and not Game.heard.has(KNOWN) and p.distance_to(Vector3(-7.0, FLOOR, 0.0)) < 6.5 and p.y < -3.5:
		_hinted = true
		said.emit("Você", "Tem música lenta tocando atrás dessa terra?")


func _confess() -> void:
	if Game.heard.has(CONFESSED):
		return
	Game.heard[CONFESSED] = true
	chest.locked = false
	Game.save()


func open_door(slow := true) -> void:
	_door.on = false
	(_gate.get_child(0) as CollisionShape3D).set_deferred("disabled", true)
	if not slow:
		_leaf.rotation.y = 1.75
		return
	create_tween().tween_property(_leaf, "rotation:y", 1.75, 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	Sfx.play("metal", 0.6, 0.6)
	Feats.add("segredo")
	discover(KNOWN)


func _next_photo() -> void:
	_slide = 0.0
	_photo = (_photo + 1) % _photos.size()
	_screen.albedo_texture = _photos[_photo]


# ---------------------------------------------------------------- construção

func _entrance() -> void:
	var door := Models.put(self, "porta_bunker", Vector3(-7.75, FLOOR, 0), PI / 2.0)
	_leaf = door.find_child("folha*", true, false)
	_gate = Shape.solid(self, Vector3(0.4, 2.2, 1.6), Vector3(-7.75, FLOOR + 1.1, 0))
	for z: float in [-1.0, 1.0]:
		Shape.solid(self, Vector3(0.6, 2.6, 0.45), Vector3(-7.75, FLOOR + 1.3, z))
	_door = Spot.make(self, player, Vector3(-7.2, FLOOR + 1.1, 0), "Girar o volante da porta vermelha", open_door)
	_lamp(Vector3(-6.7, FLOOR + 2.3, 0), Color(1.0, 0.2, 0.14), 7.0, 2.6)
	_sign("PARTICULAR", Vector3(-7.45, FLOOR + 2.28, 0), PI / 2.0, 0.003)
	Models.put(self, "pato", Vector3(-5.6, FLOOR, 0.85), 2.1, 1.0)   # caiu da caixa: a primeira pista
	Models.put(self, "cogumelo1", Vector3(-5.4, FLOOR - 0.05, -1.3), 0.4, 1.0)
	if Game.heard.has(KNOWN):
		open_door(false)
	# Corredor.
	var wall := Shape.mat(Color("8d8378"), "reboco", 0.4)
	var low := Shape.mat(Color("7d2a2c"), "lajotas", 0.6)
	_slab(Vector3(-10.8, FLOOR - 0.3, -1.3), Vector3(-7.5, FLOOR + 0.02, 1.3), Shape.mat(Color("6b625c"), "lajotas", 0.5))
	_slab(Vector3(-10.8, FLOOR + 2.3, -1.3), Vector3(-7.9, FLOOR + 2.6, 1.3), wall)
	for z: float in [-1.0, 1.0]:
		_slab(Vector3(-10.8, FLOOR, z * 1.0), Vector3(-7.9, FLOOR + 2.4, z * 1.35), wall)
		Shape.add(self, Shape.box(Vector3(2.9, 0.8, 0.04)), low, Vector3(-9.35, FLOOR + 0.4, z * 0.98))
	_lamp(Vector3(-9.4, FLOOR + 2.0, 0), Color(1.0, 0.3, 0.2), 5.0, 1.6)
	_sign("TIRE OS SAPATOS", Vector3(-9.3, FLOOR + 1.6, -0.95), 0.0, 0.0022)
	_sign("ELES ESTÃO DORMINDO", Vector3(-9.6, FLOOR + 1.6, 0.95), PI, 0.0022)


func _red_room() -> void:
	var paint := Shape.mat(Color("8e1c26"), "tinta", 0.4)
	var x0 := -20.4
	var x1 := -10.6
	_slab(Vector3(x0, FLOOR - 0.3, -3.6), Vector3(x1, FLOOR, 3.6), Shape.mat(Color("6d3a2a"), "madeira", 0.6))
	_slab(Vector3(x0, FLOOR + 3.3, -3.6), Vector3(x1, FLOOR + 3.6, 3.6), Shape.mat(Color("4a1420")))
	for z: float in [-1.0, 1.0]:
		_slab(Vector3(x0, FLOOR, z * 3.5), Vector3(x1, FLOOR + 3.4, z * 3.8), paint)
		for x: float in [x0, x1]:   # as duas pontas, com o vão de passagem no meio
			_slab(Vector3(x - 0.15, FLOOR, z * 1.0), Vector3(x + 0.15, FLOOR + 3.4, z * 3.6), paint)
			var curtain := 0.22 if x == x0 else -0.22
			Models.put(self, "cortina", Vector3(x + curtain, FLOOR + 0.1, z * 1.35), PI / 2.0)
	for x: float in [x0, x1]:
		_slab(Vector3(x - 0.15, FLOOR + 2.4, -1.1), Vector3(x + 0.15, FLOOR + 3.4, 1.1), paint)
	# Estantes cheias dos dois lados.
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	var flock := {}
	for id: String in FLOCK:
		flock[id] = [] as Array[Transform3D]
	for s: Array in [[-12.15, -3.46, 0.0], [-14.95, -3.46, 0.0], [-12.15, 3.46, PI]]:
		var case := Models.put(self, "prateleira", Vector3(s[0], FLOOR, s[1]), s[2])
		Shape.solid(self, Vector3(2.7, 2.6, 0.5), Vector3(s[0], FLOOR + 1.3, s[1] - signf(s[1]) * 0.22))
		for row in 4:
			for k in 5:
				var id: String = FLOCK[rng.randi() % FLOCK.size()]
				var size := rng.randf_range(0.75, 1.05) if row else 1.1
				var spot := case.transform * Vector3(-1.0 + k * 0.5, 0.135 + row * 0.6, 0.24)
				flock[id].append(Transform3D(Basis(Vector3.UP, s[2] + rng.randf_range(-0.35, 0.35)).scaled(Vector3.ONE * size), spot))
	# O preferido, a poltrona de onde se admira e a hora do banho.
	Models.put(self, "pato_ouro", Vector3(-14.35, FLOOR, 2.75), PI)
	Shape.solid(self, Vector3(1.0, 1.9, 1.0), Vector3(-14.35, FLOOR + 0.95, 2.75))
	Models.put(self, "poltrona", Vector3(-19.2, FLOOR, -1.75), 2.2)
	Shape.solid(self, Vector3(1.1, 0.9, 1.0), Vector3(-19.2, FLOOR + 0.45, -1.75))
	Models.put(self, "reinaldo", Vector3(-19.17, FLOOR + 0.68, -1.8), 2.2, 1.35)   # ele manda na poltrona e na tevê
	_lamp(Vector3(-18.5, FLOOR + 1.9, -1.0), Color(1.0, 0.92, 0.7), 2.4, 0.8)
	_punishment()
	_television()
	Models.put(self, "banheira", Vector3(-16.2, FLOOR, 2.5), PI / 2.0)
	Shape.solid(self, Vector3(2.0, 0.8, 1.2), Vector3(-16.2, FLOOR + 0.4, 2.5))
	for d: Array in [[-16.7, 2.4, 2.6], [-16.2, 2.7, 3.4], [-15.7, 2.35, -2.6]]:
		flock["pintinho"].append(Transform3D(Basis(Vector3.UP, d[2]).scaled(Vector3.ONE * 0.8), Vector3(d[0], FLOOR + 0.74, d[1])))
	for id: String in flock:
		Models.many(self, id, flock[id])
	Models.put(self, "neon", Vector3(-20.2, FLOOR + 2.35, 0.0), PI / 2.0, 0.5)
	Models.put(self, "quadro_dono", Vector3(-19.4, FLOOR + 2.1, -3.45), 0.0, 0.8)
	Models.put(self, "quadro_pato", Vector3(-16.2, FLOOR + 2.2, 3.45), PI, 0.9)
	_globe = Models.put(self, "globo", Vector3(-15.6, FLOOR + 2.55, 0.0))
	_sign("PROIBIDO APERTAR SEM CARINHO", Vector3(-13.5, FLOOR + 2.95, -3.42), 0.0, 0.0028)
	_sign("HORA DO BANHO: 21H", Vector3(-15.95, FLOOR + 1.35, 3.42), PI, 0.0026)
	_lamp(Vector3(-15.6, FLOOR + 2.7, 0), Color(1.0, 0.16, 0.14), 8.0, 3.4)
	_lamp(Vector3(-18.6, FLOOR + 2.5, 0.4), Color(1.0, 0.25, 0.3), 7.0, 2.2)
	_lamp(Vector3(-14.35, FLOOR + 2.7, 1.8), Color(1.0, 0.8, 0.4), 3.2, 1.6)   # o foco no de ouro
	_lamp(Vector3(-12.4, FLOOR + 1.9, 0), Color(1.0, 0.55, 0.35), 4.5, 1.2)
	var song := Sfx.loop_3d("radio", 0.32, 12.0)   # música lenta, no fundo do corredor
	song.bus = "Musica"
	song.pitch_scale = 0.8
	song.add_to_group("radinho")
	song.stream_paused = false
	song.position = Vector3(-14.0, FLOOR + 1.5, 0)
	add_child(song)
	Spot.make(self, player, Vector3(-14.35, FLOOR + 1.4, 2.2), "Apertar o de ouro, com carinho", func() -> void:
		Sfx.play("boing", 0.35, 2.2)
		said.emit("Pato de ouro", "Quá"))


## O cantinho do castigo: correntes, algemas e um pintinho no xadrez.
func _punishment() -> void:
	var back := 3.48
	Shape.add(self, Shape.box(Vector3(2.7, 2.7, 0.06)), Shape.mat(Color("6b625c"), "tijolos", 0.6), Vector3(-18.9, FLOOR + 1.35, back))
	Models.put(self, "correntes", Vector3(-18.9, FLOOR + 2.25, back - 0.03), PI)
	for x: float in [-19.97, -17.83]:
		Models.put(self, "algemas", Vector3(x, FLOOR + 1.6, back - 0.03), PI, 1.35)
	var cell := _heavy("cela", Vector3(-18.9, FLOOR, 2.95), PI, Vector3(1.1, 1.0, 0.8))
	Models.put(self, "pintinho", cell.position + Vector3(0, 0.08, 0.05), PI + 0.3, 1.2)   # com cara de inocente
	Models.put(self, "cadeado", cell.position + Vector3(0, 0.22, -0.42), PI, 0.9)
	Models.put(self, "pato_marujo", Vector3(-17.75, FLOOR, 3.0), PI - 0.4)   # o carcereiro
	_sign("CANTINHO DO CASTIGO", Vector3(-18.9, FLOOR + 2.85, back - 0.08), PI, 0.0026)
	_sign("PIOU DEPOIS DAS 22H", cell.position + Vector3(0, 1.1, -0.36), PI, 0.0012)
	_lamp(Vector3(-18.9, FLOOR + 2.4, 2.0), Color(1.0, 0.75, 0.55), 3.4, 1.5)


func _television() -> void:
	var at := Vector3(-17.4, FLOOR, -3.1)
	_heavy("tv_fotos", at, 0.0, Vector3(1.9, 1.8, 0.7))
	for i in PHOTOS.size():
		_photos.append(load("res://assets/textures/tv%d.png" % (i + 1)))
	_screen.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_screen.albedo_texture = _photos[0]
	var glass := QuadMesh.new()
	glass.size = Vector2(1.24, 0.93)
	Shape.add(self, glass, _screen, at + Vector3(-0.14, 1.17, 0.31))
	_lamp(at + Vector3(0, 1.2, 1.0), Color(0.75, 0.85, 1.0), 2.8, 0.9)
	Spot.make(self, player, at + Vector3(0, 1.1, 0.7), "Ver a próxima foto", func() -> void:
		_next_photo()
		Sfx.play("clique", 0.35, 0.8)
		said.emit("Legenda, com letra do Edemilson", PHOTOS[_photo]))
	Spot.make(self, player, Vector3(-19.0, FLOOR + 1.2, -1.6), "Cumprimentar o Reinaldo", func() -> void:
		Sfx.play("boing", 0.3, 2.8)
		said.emit("Reinaldo", "Piu"))


func _living_room() -> void:
	var wall := Shape.mat(Color("d9c08c"), "reboco", 0.35)
	var wood := Shape.mat(Color("9a6a42"), "madeira", 0.6)
	# Escada: degraus à vista e uma rampa por baixo, para subir sem pular.
	for i in 14:
		Shape.add(self, Shape.box(Vector3(0.36, 0.22, 2.0)), wood, Vector3(-20.6 - i * 0.33, FLOOR + 0.1 + i * 0.2, 0))
	var ramp := Shape.solid(self, Vector3(5.6, 0.3, 2.2), Vector3(-22.75, FLOOR + 1.28, 0))
	ramp.rotation.z = -atan2(HOUSE - FLOOR, 4.62)
	for z: float in [-1.0, 1.0]:
		_slab(Vector3(-25.2, FLOOR, z * 1.0), Vector3(-20.4, -0.8, z * 1.3), Shape.mat(Color("7d2a2c"), "reboco", 0.35))
	_slab(Vector3(-25.2, -1.0, -1.3), Vector3(-20.4, -0.7, 1.3), wall)
	_slab(Vector3(-20.55, FLOOR + 3.3, -1.3), Vector3(-20.25, -0.7, 1.3), wall)
	_lamp(Vector3(-23.0, HOUSE + 2.4, 0), Color(1.0, 0.6, 0.4), 6.0, 1.3)
	_slab(Vector3(-31.4, HOUSE - 0.3, -3.4), Vector3(-25.0, HOUSE, 3.4), wood)
	_slab(Vector3(-31.4, -0.95, -3.4), Vector3(-25.0, -0.65, 3.4), Shape.mat(Color("efe4cc")))
	_slab(Vector3(-31.4, HOUSE, -3.4), Vector3(-31.1, -0.7, 3.4), wall)
	for z: float in [-1.0, 1.0]:
		_slab(Vector3(-31.4, HOUSE, z * 3.2), Vector3(-25.0, -0.7, z * 3.5), wall)
		_slab(Vector3(-25.3, HOUSE, z * 1.0), Vector3(-25.0, -0.7, z * 3.4), wall)
	_slab(Vector3(-25.3, HOUSE + 2.5, -1.1), Vector3(-25.0, -0.7, 1.1), wall)
	Models.put(self, "sala_dele", Vector3(-28.4, HOUSE, -0.2))
	Shape.solid(self, Vector3(2.3, 0.9, 1.1), Vector3(-28.4, HOUSE + 0.45, -2.1))
	Shape.solid(self, Vector3(0.8, 1.3, 1.4), Vector3(-30.5, HOUSE + 0.65, 1.2))
	Models.put(self, "quadro_dono", Vector3(-29.6, HOUSE + 2.1, -3.16), 0.0, 0.8)
	_lamp(Vector3(-27.0, HOUSE + 2.5, 0.6), Color(1.0, 0.84, 0.6), 8.0, 2.0)
	_lamp(Vector3(-29.8, HOUSE + 1.4, 1.5), Color(0.55, 0.75, 1.0), 3.5, 0.9)
	# A porta da frente dá no quintal: um atalho de volta.
	var front := Vector3(-26.6, HOUSE, 3.16)
	Shape.add(self, Shape.box(Vector3(1.4, 2.35, 0.1)), Shape.mat(Color("f4eedf")), front + Vector3(0, 1.17, 0))
	Shape.add(self, Shape.box(Vector3(1.1, 2.1, 0.14)), Shape.mat(Color("2fa08a"), "madeira", 0.8), front + Vector3(0, 1.05, 0))
	Shape.add(self, Shape.ball(0.06), Shape.mat(Color("ffc93c")), front + Vector3(0.4, 1.0, -0.12))
	_sign("RUA", front + Vector3(0, 2.6, -0.05), PI, 0.003)
	Spot.make(self, player, front + Vector3(0, 1.1, -0.2), "Sair pela porta da frente e pular o muro", func() -> void:
		player.position = OUT
		player.velocity = Vector3.ZERO
		Sfx.play("passo", 0.5)
		said.emit("Você", "Atalho aprovado. Dignidade do vizinho, nem tanto"))
