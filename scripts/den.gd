class_name Den
extends Hideout
## Um esconderijo por camada, de 15 m para baixo: bar, baile, sauna, cartório e achados e perdidos. O da terra é o bunker.
## Tudo aqui é medido a partir da porta: +z sai para o buraco, -z entra na sala. O nó gira para o lado certo.
# shortcut: como no bunker, cada pessoa abre a porta por si; mande pela rede se alguém estranhar.

const FIRST := 1010                      # em Game.heard: abriu a porta do primeiro
const DEEP := 7.6                        # m da porta ao fundo da sala
const WIDE := 3.6                        # m do meio à parede
const TALL := 3.1
const BPM := 135.0                       # da música do baile, medida

## Na ordem de Terrain.DENS. "baú" é o lugar dele na sala; "fala" roda a cada E em quem mora lá.
const PLACES := [
	{"placa": "BAR DO FUNDO", "abrir": "Empurrar a porta do bar", "faro": "Cheiro de pastel, atrás de pedra maciça?", "bau": Vector3(-2.8, 0, -1.2),
		"piso": ["6d4a30", "madeira"], "parede": ["8a5a3c", "tijolos"], "porta": "7a3b26", "quem": "Freguês", "usar": "Puxar papo com o freguês", "onde": Vector3(0.75, 1.3, -4.2),
		"fala": ["A conta já vem? Pedi em 1952", "O pastel daqui é ótimo. Estou aqui há setenta anos por causa dele", "O Edemilson aparece toda quinta, com uma sacola que faz piu", "Emagreci, né? É o ar da mina"]},
	{"placa": "BAILE DO FUNGO", "abrir": "Entrar no baile", "faro": "Isso é um grave? A caverna está tremendo no ritmo", "bau": Vector3(2.9, 0, -6.7),
		"piso": ["2b2440", "tinta"], "parede": ["4b3a78", "reboco"], "porta": "7a2fa0", "quem": "DJ Champignon", "usar": "Pedir uma música", "onde": Vector3(0, 1.3, -5.4),
		"fala": ["Só toca a que já está tocando", "Sem tênis não entra. Você passou porque eu não tenho pé para comparar", "O Edemilson pede sempre música lenta. E dança abraçado com uma caixa", "Aqui todo mundo é gente boa. Só não morde ninguém"]},
	{"placa": "SAUNA", "abrir": "Abrir a sauna", "faro": "Vapor. No meio do gelo. Claro", "bau": Vector3(2.9, 0, -1.3),
		"piso": ["b98a58", "madeira"], "parede": ["d2a066", "madeira"], "porta": "c98a4b", "quem": "Pinguim", "usar": "Perguntar se está quente", "onde": Vector3(0.9, 1.6, -5.4),
		"fala": ["Fecha a porta! Está entrando frio", "Meu sócio ali é de neve. Eu avisei, ele quis vir", "O Edemilson reserva às nove, para doze pessoas. Todas baixinhas", "Toalha é obrigatória. Isto aqui é ambiente de família"]},
	{"placa": "CARTÓRIO DA SELVA", "abrir": "Entrar no cartório", "faro": "Barulho de carimbo. Alguém trabalha aqui embaixo", "bau": Vector3(2.9, 0, -6.7),
		"piso": ["9aa58c", "lajotas"], "parede": ["b9c7a4", "reboco"], "porta": "3f7a52", "quem": "Atendente", "usar": "Pedir para ser atendido", "onde": Vector3(0, 1.3, -4.6),
		"fala": ["Senha, por favor. A sua é a 4.812. Estamos na 3", "Buraco sem alvará? Preencha em três vias e volte ontem", "O Edemilson registrou quarenta e sete filhos aqui. Todos amarelos", "O sistema caiu. Caiu mesmo, está lá na cidade perdida"]},
	{"placa": "ACHADOS E PERDIDOS", "abrir": "Entrar nos achados e perdidos", "faro": "Achados e perdidos. Enfim uma pista decente", "bau": Vector3(2.9, 0, -1.3),
		"piso": ["8c7a58", "lajotas"], "parede": ["cdb98a", "tijolos"], "porta": "3fa39c", "quem": "Toupeira", "usar": "Perguntar pela moeda", "onde": Vector3(0, 1.3, -4.6),
		"fala": ["Moeda de um real? Passou agora há pouco, com pressa", "Tenho 3.412 meias. Nenhuma faz par", "Um senhor de chapéu perdeu um pintinho de corda. Chorou no balcão. Devolvi", "Todo guarda-chuva do mundo termina aqui. Pode levar um. Não chove"]},
]

var id := 0
var _here := {}
var _leaf := Node3D.new()
var _gate: StaticBody3D
var _door: Spot
var _alive: Array[Node3D] = []           # quem balança sozinho
var _tiles: Array[StandardMaterial3D] = []
var _hinted := false
var _line := 0
var _t := 0.0
var _song: AudioStreamPlayer3D           # a do baile, quando veio da pasta "midia"
var _film: VideoStreamPlayer             # o telão


static func inside(i: int, p: Vector3) -> bool:
	var q := Terrain.den_frame(i).affine_inverse() * p
	return absf(q.x) < WIDE + 0.4 and q.z < 0.6 and q.z > -DEEP - 0.6 and q.y > -1.0 and q.y < TALL + 0.5


static func chest_spot(i: int) -> Vector3:
	return Terrain.den_frame(i) * (PLACES[i].bau as Vector3)


func _ready() -> void:
	_here = PLACES[id]
	transform = Terrain.den_frame(id)
	terrain.protected[self] = Terrain.den_box(id, Vector3(-2.0, -1.6, 0.0), Vector3(2.0, 3.4, 3.0))   # ninguém derruba a porta
	_shell()
	[_bar, _party, _sauna, _office, _lost][id].call()
	Spot.make(self, player, _here.onde, _here.usar, _talk)
	_indoors()
	if Game.heard.has(FIRST + id):
		open_door(false)


func _process(delta: float) -> void:
	visible = absf(player.position.y - position.y) < 16.0
	if _film:
		_film.paused = not visible
	if not visible:
		return
	_t += delta
	if id == 1:
		_dance()
	else:
		for i in _alive.size():
			_alive[i].scale.y = 1.0 + sin(_t * 1.8 + i * 1.3) * 0.02
			_alive[i].rotation.z = sin(_t * 3.2 + i * 2.1) * 0.02
	if not _hinted and not Game.heard.has(FIRST + id) and player.position.distance_to(position) < 7.0:
		_hinted = true
		said.emit("Você", _here.faro)


## Um pulo por batida, um lado por vez. O piso troca junto.
func _dance() -> void:
	var beat := (_song.get_playback_position() + AudioServer.get_time_since_last_mix() if _song else _t) * BPM / 60.0
	for i in _alive.size():
		var home: Transform3D = _alive[i].get_meta("casa")
		var hop := absf(sin(beat * PI))
		var side := sin(beat * PI + i * PI)
		var turn := Basis.from_euler(Vector3(0.0, sin(beat * PI / 4.0 + i) * 0.5, side * 0.2))
		_alive[i].transform = Transform3D(home.basis * turn.scaled_local(Vector3(1.08 - hop * 0.12, 0.88 + hop * 0.2, 1.08 - hop * 0.12)), home.origin + Vector3(side * 0.07, hop * 0.13, 0))
	for i in _tiles.size():
		_tiles[i].emission_energy_multiplier = 0.35 + 1.1 * float(int(beat + i) % _tiles.size() == 0)


func open_door(slow := true) -> void:
	_door.on = false
	(_gate.get_child(0) as CollisionShape3D).set_deferred("disabled", true)
	if not slow:
		_leaf.rotation.y = 1.7
		return
	create_tween().tween_property(_leaf, "rotation:y", 1.7, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play("porta", 0.5, 1.3)
	discover(FIRST + id)


func _talk() -> void:
	said.emit(_here.quem, _here.fala[_line])
	Sfx.play("fala", 0.45, [0.6, 1.5, 1.3, 0.7, 0.9][id])
	_line = (_line + 1) % (_here.fala as Array).size()


# ---------------------------------------------------------------- construção

## Batente, porta, chão, teto e paredes.
func _shell() -> void:
	var wall := Shape.mat(Color(_here.parede[0] as String), _here.parede[1], 0.5)
	var wood := Shape.mat(Color(_here.porta as String).darkened(0.35), "madeira", 0.7)
	_slab(Vector3(-WIDE, -0.3, -DEEP), Vector3(WIDE, 0.0, -0.1), Shape.mat(Color(_here.piso[0] as String), _here.piso[1], 0.6))
	_slab(Vector3(-1.0, -0.3, -0.1), Vector3(1.0, 0.02, 0.5), wood)
	_slab(Vector3(-WIDE, TALL, -DEEP), Vector3(WIDE, TALL + 0.3, 0.0), Shape.mat(Color(_here.parede[0] as String).darkened(0.35)))
	_slab(Vector3(-WIDE, 0, -DEEP - 0.3), Vector3(WIDE, TALL, -DEEP), wall)
	for s: float in [-1.0, 1.0]:
		_slab(Vector3(s * WIDE, 0, -DEEP), Vector3(s * (WIDE + 0.3), TALL, 0.0), wall)
		_slab(Vector3(s * 0.8, 0, -0.35), Vector3(s * WIDE, TALL, -0.05), wall)
		_slab(Vector3(s * 0.75, 0, -0.1), Vector3(s * 1.25, 2.6, 0.5), wood)
	_slab(Vector3(-0.8, 2.15, -0.35), Vector3(0.8, TALL, -0.05), wall)
	_slab(Vector3(-1.25, 2.12, -0.1), Vector3(1.25, 2.6, 0.5), wood)
	_leaf.position = Vector3(-0.75, 0, 0.15)
	add_child(_leaf)
	Shape.add(_leaf, Shape.box(Vector3(1.5, 2.12, 0.12)), Shape.mat(Color(_here.porta as String), "madeira", 0.8), Vector3(0.75, 1.06, 0))
	Shape.add(_leaf, Shape.ball(0.07), Shape.mat(Color("ffc93c")), Vector3(1.32, 1.0, 0.1))
	_gate = Shape.solid(self, Vector3(1.6, 2.2, 0.3), Vector3(0, 1.1, 0.15))
	_door = Spot.make(self, player, Vector3(0, 1.1, 0.6), _here.abrir, open_door)
	_sign(_here.placa, Vector3(0, 2.36, 0.53), 0.0, 0.0024)
	_lamp(Vector3(0, 2.5, 1.5), Color(1.0, 0.82, 0.5), 6.0, 1.8)


func _many(model: String, places: Array) -> void:
	var all: Array[Transform3D] = []
	for p: Array in places:   # [lugar, giro, tamanho]
		all.append(Transform3D(Basis(Vector3.UP, p[1]).scaled(Vector3.ONE * p[2]), p[0]))
	Models.many(self, model, all)


func _bar() -> void:
	_heavy("balcao", Vector3(0.4, 0, -4.8), 0.0, Vector3(3.5, 1.1, 0.8))
	Models.put(self, "garrafeira", Vector3(0.4, 0, -DEEP + 0.02))
	for x: float in [-0.7, 0.05, 1.5]:
		Models.put(self, "banqueta", Vector3(x, 0, -3.85))
	Models.put(self, "banqueta", Vector3(0.75, 0, -3.85))
	_alive.append(Models.put(self, "caveira", Vector3(0.75, 0, -3.85), PI))
	_heavy("vitrola", Vector3(-3.1, 0, -4.4), PI / 2.0, Vector3(1.0, 1.5, 0.7))
	_heavy("vagonete", Vector3(2.7, 0, -1.7), 0.0, Vector3(1.3, 1.0, 0.9))
	Models.put(self, "carvao", Vector3(2.7, 0.75, -1.7), 0.4, 1.6)
	_sign("FIADO SÓ QUANDO\nACHAR O FUNDO", Vector3(-2.4, 2.3, -DEEP + 0.05), 0.0, 0.0021)
	_sign("DIAS SEM DESABAR: 0", Vector3(3.55, 2.1, -4.2), -PI / 2.0, 0.0028)
	_lamp(Vector3(0.4, 2.6, -4.6), Color(1.0, 0.72, 0.38), 7.5, 2.6)
	_lamp(Vector3(-2.4, 1.6, -3.9), Color(1.0, 0.75, 0.25), 4.0, 1.6)
	_lamp(Vector3(1.6, 2.6, -1.6), Color(1.0, 0.7, 0.4), 5.0, 1.4)
	_music(Vector3(-3.0, 1.0, -4.4), 1.0)


func _party() -> void:
	for c: String in ["ff4f8b", "3ce8be", "ffc02e", "6b7bff"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c).darkened(0.45)
		m.emission_enabled = true
		m.emission = Color(c)
		_tiles.append(m)
	for i in 4:
		var spots: Array[Transform3D] = []
		for x in 5:
			for z in 4:
				if (x + z * 3) % 4 == i:
					spots.append(Transform3D(Basis.IDENTITY, Vector3(-1.8 + x * 0.9, 0.02, -4.6 + z * 0.9)))
		Shape.many(self, Shape.box(Vector3(0.84, 0.04, 0.84)), _tiles[i], spots)
	_heavy("som", Vector3(0, 0, -6.3), 0.0, Vector3(3.5, 1.6, 0.8))
	_alive.append(Models.put(self, "fungo", Vector3(0, 0.45, -6.95), 0.0, 1.3))
	for p: Array in [[-1.6, -3.9, 0.6], [1.4, -4.2, -0.5], [-0.9, -2.5, 2.6], [1.9, -2.6, -1.9], [-2.7, -2.0, 1.2]]:
		_alive.append(Models.put(self, "fungo", Vector3(p[0], 0.04, p[1]), p[2]))
	Models.put(self, "globo", Vector3(0, 2.4, -3.3))
	for a in _alive:
		a.set_meta("casa", a.transform)
	_many("cogumelo1", [[Vector3(3.1, 0, -0.9), 0.0, 1.8], [Vector3(-3.1, 0, -0.9), 1.0, 1.5]])
	_screen()
	_sign("PROIBIDO COGUMELO SEM CHAPÉU", Vector3(0, 2.7, -DEEP + 0.05), 0.0, 0.003)
	_lamp(Vector3(-1.8, 2.5, -3.0), Color(1.0, 0.3, 0.6), 6.0, 2.4)
	_lamp(Vector3(1.8, 2.5, -4.0), Color(0.3, 0.9, 1.0), 6.0, 2.4)
	_lamp(Vector3(0, 2.4, -5.9), Color(0.8, 0.6, 1.0), 4.5, 1.8)
	var song := _music(Vector3(0, 1.2, -6.0), 1.25)
	Sfx.lend(song, "baile.ogg", func() -> void:
		_song = song
		song.pitch_scale = 1.0
		song.volume_linear = 0.5
		song.max_distance = 14.0
		song.play())


## Telão ao lado do DJ, em pé como o vídeo. Só existe com o arquivo na pasta "midia".
func _screen() -> void:
	var path := Sfx.media.path_join("baile.ogv")
	if not FileAccess.file_exists(path):
		return
	_film = VideoStreamPlayer.new()
	_film.stream = VideoStreamTheora.new()
	_film.stream.file = path
	_film.loop = true
	_film.hide()   # aparece só na parede
	add_child(_film)
	_film.play()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_texture = _film.get_video_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.6, 2.84)
	var at := Transform3D(Basis(Vector3.UP, 0.5), Vector3(-2.7, 1.52, -5.3))   # na frente da caixa de som, virado para a porta
	var frame := Vector3(1.76, 3.0, 0.1)
	Shape.add(self, Shape.box(frame), Shape.mat(Color("1c1826")), at.origin, Vector3(0, 0.5, 0))
	Shape.solid(self, frame, at.origin).rotation.y = 0.5
	Shape.add(self, quad, glow, at * Vector3(0, 0, 0.06), Vector3(0, 0.5, 0))
	_lamp(at * Vector3(0, 0, 1.0), Color(1.0, 0.9, 0.85), 3.5, 1.0)


func _sauna() -> void:
	_heavy("arquibancada", Vector3(0.6, 0, -6.4), 0.0, Vector3(3.6, 0.5, 1.3))
	_alive.append(Models.put(self, "pinguim", Vector3(0.9, 0.98, -6.6)))
	_alive.append(Models.put(self, "pinguim", Vector3(1.8, 0.48, -5.95), -0.3, 0.8))
	_alive.append(Models.put(self, "pinguim", Vector3(-0.3, 0.98, -6.6), 0.2, 0.9))
	_heavy("boneco_neve", Vector3(-1.3, 0, -3.4), 0.7, Vector3(0.7, 1.2, 0.7))
	_heavy("fogareiro", Vector3(-2.8, 0, -5.4), PI / 2.0, Vector3(0.9, 1.0, 0.8))
	Models.put(self, "balde", Vector3(-2.3, 0, -4.3))
	_sign("TOALHA OBRIGATÓRIA", Vector3(0.6, 2.6, -DEEP + 0.05), 0.0, 0.003)
	_sign("TEMPERATURA: SIM", Vector3(-3.55, 2.2, -2.6), PI / 2.0, 0.003)
	_lamp(Vector3(-2.2, 1.3, -5.0), Color(1.0, 0.45, 0.15), 5.0, 2.6)
	_lamp(Vector3(0.8, 2.7, -4.0), Color(1.0, 0.82, 0.55), 7.5, 2.4)
	var steam := Fx.motes(26, Vector3(2.6, 0.8, 2.6), 3.5)
	steam.position = Vector3(0, 1.2, -4.0)
	Fx.tone(steam, Color(1.0, 1.0, 1.0, 0.5), Vector3(0, 0.35, 0))
	add_child(steam)


func _office() -> void:
	_heavy("guiche", Vector3(0, 0, -5.2), 0.0, Vector3(2.5, 1.4, 0.8))
	_alive.append(Models.put(self, "sapo", Vector3(0, 0, -5.95)))
	for x: float in [-1.0, 1.0]:   # quem espera olha para o guichê
		_heavy("cadeiras", Vector3(x * 1.9, 0, -2.0), PI, Vector3(1.9, 0.9, 0.6))
	Models.put(self, "caveira", Vector3(2.5, -0.33, -2.0), PI)   # senha 4
	_heavy("senha", Vector3(-2.2, 0, -4.2), 0.4, Vector3(0.4, 1.4, 0.4))
	for p: Array in [["bananeira", Vector3(-3.0, 0, -6.9), 0.55], ["arbusto", Vector3(3.0, 0, -4.4), 0.7]]:
		Models.put(self, p[0], p[1], 0.8, p[2])
	_sign("SENHA 3", Vector3(0, 2.4, -5.02), 0.0, 0.003)
	_sign("VOLTAMOS EM 5 MINUTOS\n(DESDE 1893)", Vector3(-3.55, 2.0, -2.8), PI / 2.0, 0.0024)
	_sign("SORRIA, VOCÊ ESTÁ SENDO IGNORADO", Vector3(3.55, 2.1, -3.4), -PI / 2.0, 0.0022)
	_lamp(Vector3(0, 2.7, -3.0), Color(0.9, 1.0, 0.85), 7.5, 2.4)
	_lamp(Vector3(0, 2.6, -5.9), Color(0.95, 1.0, 0.8), 4.5, 1.6)


func _lost() -> void:
	_heavy("balcao", Vector3(0, 0, -5.2), 0.0, Vector3(3.5, 1.1, 0.8))
	_alive.append(Models.put(self, "toupeira", Vector3(0, 0.25, -6.0)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var stuff := {"guarda_chuva": [], "meia": [], "chaveiro": [], "dentadura": [], "achado2": []}
	for s: float in [-1.0, 1.0]:
		var case := _heavy("prateleira", Vector3(s * (WIDE - 0.02), 0, -4.0), -s * PI / 2.0, Vector3(2.7, 2.6, 0.5))
		for row in 4:
			for k in 5:
				var kind: String = ["meia", "chaveiro", "meia", "dentadura"][rng.randi() % 4]
				stuff[kind].append([case.transform * Vector3(-1.0 + k * 0.5, 0.135 + row * 0.6, 0.24), case.rotation.y + rng.randf_range(-0.5, 0.5), rng.randf_range(0.95, 1.25)])
	for i in 9:   # um canto só de guarda-chuvas
		stuff.guarda_chuva.append([Vector3(-3.1 + (i % 3) * 0.32, 0.13, -1.4 + (i / 3) * 0.32), i * 0.9, 1.0])
	for i in 14:
		stuff.meia.append([Vector3(rng.randf_range(1.6, 2.6), 0.0, rng.randf_range(-6.9, -6.0)), rng.randf() * TAU, 1.1])
	stuff.achado2.append([Vector3(1.1, 1.2, -5.1), 0.4, 1.0])
	for kind: String in stuff:
		_many(kind, stuff[kind])
	_sign("PERDEU, TÁ AQUI", Vector3(0, 2.6, -DEEP + 0.05), 0.0, 0.0036)
	_sign("MOEDAS: PROCURE MAIS EMBAIXO", Vector3(0, 0.55, -4.83), 0.0, 0.0022)
	_lamp(Vector3(0, 2.7, -3.4), Color(1.0, 0.86, 0.6), 7.5, 2.4)
	_lamp(Vector3(0, 2.6, -6.2), Color(1.0, 0.9, 0.65), 4.5, 1.6)


## O radinho de sempre, abafado, em outra rotação.
func _music(at: Vector3, speed: float) -> AudioStreamPlayer3D:
	var song := Sfx.loop_3d("radio", 0.32, 10.0)
	song.bus = "Musica"
	song.pitch_scale = speed
	song.add_to_group("radinho")
	song.stream_paused = false
	song.position = at
	add_child(song)
	return song
