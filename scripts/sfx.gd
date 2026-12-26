extends Node
## Sons curtos, com variação de tom, o ambiente de cada camada e a música de fundo.

## Ambiente: [m em que começa a entrar, já inteiro, começa a sair, sumiu].
const PLACES := {"ar_quintal": [-2.0, -1.0, 1.0, 10.0], "ar_pedra": [2.0, 10.0, 44.0, 50.0], "ar_caverna": [44.0, 50.0, 78.0, 84.0], "ar_gelo": [78.0, 84.0, 118.0, 124.0], "ar_selva": [118.0, 124.0, 158.0, 164.0], "ar_cidade": [158.0, 164.0, 900.0, 901.0]}
const AIR := 0.45
## Lofis de HoliznaCC0, em domínio público. Baixados por tools/make_music.sh.
const SONG := "res://assets/music/%s.ogg"
const SONGS := ["city_in_the_rearview", "families", "opinions", "old_age", "dream_pop", "autumn", "blue_skies", "letting_go_of_the_past", "puppy_love", "clouds", "happy_but_a_little_off", "new_shoes"]

var _players := {}
var _air := {}
var song := ""                 # a que está tocando
var _queue: Array = []
var _music := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS   # o menu de pausa também faz som
	for n: String in ["colher", "pa", "picareta", "britadeira", "clique", "pedra", "terra", "passo", "queda", "item", "moeda", "corda", "venda", "compra", "fala", "porta", "tremor", "final", "cristal", "metal", "ladrilho", "passo_pedra", "sorte", "conquista", "recorde", "embalo", "bau", "boing", "abastece", "explosao", "molhado", "oferta", "cheia", "pancada"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.ogg" % n)
		p.max_polyphony = 8
		add_child(p)
		_players[n] = p
	for n: String in PLACES.keys() + ["ar_magma"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.ogg" % n)
		(p.stream as AudioStreamOggVorbis).loop = true
		add_child(p)
		_air[n] = p
	add_child(_music)
	_music.finished.connect(next_song)


func _process(_delta: float) -> void:
	_music.stream_paused = not Game.tune_on
	if Game.tune_on and song == "":
		next_song()
	var near := INF   # perto do radinho a música dá lugar à dele
	var eye := get_viewport().get_camera_3d()
	if eye and Game.music > 0.0:
		for r: Node3D in get_tree().get_nodes_in_group("radinho"):
			near = eye.global_position.distance_to(r.global_position)
	_music.volume_linear = Game.tune * smoothstep(5.0, 16.0, near)


## Sorteia sem repetir: toca todas antes de embaralhar de novo.
func next_song() -> void:
	_shuffle()
	song = _queue.pop_back()
	var path := SONG % song
	_music.stream = ResourceLoader.load_threaded_get(path) if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE else load(path)
	_music.play()
	_shuffle()
	ResourceLoader.load_threaded_request(SONG % _queue[-1])   # a seguinte, em outra thread: aqui travaria até 16 ms


func _shuffle() -> void:
	if _queue.is_empty():
		_queue = SONGS.duplicate()
		_queue.shuffle()
		if _queue[-1] == song:
			_queue.push_front(_queue.pop_back())


## Mistura o ambiente da profundidade com o calor do magma (0 a 1).
func breathe(depth: float, heat: float) -> void:
	for n: String in _air:
		var v := heat
		if n != "ar_magma":
			var e: Array = PLACES[n]
			v = smoothstep(e[0], e[1], depth) * (1.0 - smoothstep(e[2], e[3], depth)) * (1.0 - heat * 0.7)
		var p: AudioStreamPlayer = _air[n]
		p.volume_linear = v * AIR
		if v > 0.01 and not p.playing:
			p.play()
		elif v <= 0.01 and p.playing:
			p.stop()


func play(n: String, volume := 0.6, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _players[n]
	p.volume_linear = volume
	p.pitch_scale = pitch * randf_range(0.94, 1.06)
	p.play()


## Som contínuo, preso a um lugar. Começa em silêncio.
func loop_3d(n: String, volume := 0.5, reach := 35.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = load("res://assets/audio/%s.ogg" % n)
	(p.stream as AudioStreamOggVorbis).loop = true
	p.unit_size = 3.0
	p.max_distance = reach
	p.volume_linear = volume
	p.autoplay = true
	p.stream_paused = true
	p.add_to_group("maquinas_som")
	return p


func stop_all() -> void:
	set_process(false)
	for p: AudioStreamPlayer in _players.values() + _air.values() + [_music]:
		p.stop()
		p.stream = null
	for p: AudioStreamPlayer3D in get_tree().get_nodes_in_group("maquinas_som"):
		p.stop()
		p.stream = null
