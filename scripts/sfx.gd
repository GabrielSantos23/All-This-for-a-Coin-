extends Node
## Sons curtos, com variação de tom, o ambiente de cada camada e a música de fundo.

## Ambiente: [m em que começa a entrar, já inteiro, começa a sair, sumiu].
const PLACES := {"ar_quintal": [-2.0, -1.0, 1.0, 10.0], "ar_pedra": [2.0, 10.0, 44.0, 50.0], "ar_caverna": [44.0, 50.0, 78.0, 84.0], "ar_gelo": [78.0, 84.0, 118.0, 124.0], "ar_selva": [118.0, 124.0, 158.0, 164.0], "ar_cidade": [158.0, 164.0, 900.0, 901.0]}
const AIR := 0.45
## Lofis de HoliznaCC0 (domínio público) e Purrple Cat (CC BY 4.0). Baixados por tools/make_music.sh.
const SONG := "res://assets/music/%s.ogg"
const SONGS := ["city_in_the_rearview", "families", "opinions", "old_age", "dream_pop", "autumn", "blue_skies", "letting_go_of_the_past", "puppy_love", "clouds", "happy_but_a_little_off", "new_shoes",
	"beach_resort", "bookworm", "box_of_kittens", "cloud_watching", "coffee_jelly", "getting_a_haircut", "its_going_to_be_a_good_day", "just_relax", "lets_go_shopping", "loading_screen", "my_cookie_fell_apart", "opening_the_window_for_some_fresh_air", "saturday_morning", "squeaky_computer_chair", "stale_cookies_still_taste_pretty_good", "tiny_ballerina", "turtle_sandbox", "walking_to_the_park_at_3_am"]
## Músicas de quem joga: entram no sorteio.
const KINDS := ["mp3", "ogg", "wav"]
const BIGGEST := 300 * 1024 * 1024   # shortcut: o arquivo inteiro vai para a memória; ler aos poucos se alguém quiser maiores

signal songs_changed

var _players := {}
var _air := {}
var folder := "user://musicas"
var media := "user://midia"    # música do baile, telão e radinho: de terceiros, fora do jogo publicado (tools/make_media.sh)
var mine: Array[String] = []   # o que há na pasta
var broken: Array[String] = [] # o que não abriu
var song := ""                 # caminho da que está tocando
var _queue: Array = []
var _next := ""                # a seguinte, aberta em outra thread: aqui travaria até 16 ms
var _next_stream: AudioStream
var _task := -1
var _change := true            # hora de trocar
var _music := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS   # o menu de pausa também faz som
	for n: String in ["colher", "pa", "picareta", "marreta", "britadeira", "macarico", "laser", "clique", "pedra", "terra", "passo", "queda", "item", "moeda", "corda", "venda", "compra", "fala", "porta", "tremor", "final", "cristal", "metal", "ladrilho", "passo_pedra", "sorte", "conquista", "recorde", "embalo", "bau", "boing", "abastece", "explosao", "molhado", "oferta", "cheia", "pancada", "palma"]:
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
	scan()


func _process(_delta: float) -> void:
	_music.stream_paused = not Game.tune_on
	if _task < 0:
		_fetch()
	elif _change and Game.tune_on and WorkerThreadPool.is_task_completed(_task):
		_start()
	var near := INF   # perto do radinho a música dá lugar à dele
	var eye := get_viewport().get_camera_3d()
	if eye and Game.music > 0.0:
		for r: Node3D in get_tree().get_nodes_in_group("radinho"):
			near = eye.global_position.distance_to(r.global_position)
	# shortcut: as de fora costumam vir uns 6 dB mais altas que as do jogo; medir cada uma se incomodar.
	_music.volume_linear = Game.tune * smoothstep(5.0, 16.0, near) * (0.5 if song in mine else 1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():   # voltou da pasta
		scan()


## Relê a pasta de quem joga.
func scan() -> void:
	var now: Array[String] = []
	for f in DirAccess.get_files_at(folder) if DirAccess.dir_exists_absolute(folder) else PackedStringArray():
		if f.get_extension().to_lower() in KINDS:
			now.append(folder.path_join(f))
	if now != mine:
		mine = now
		broken.clear()
		reshuffle()
		songs_changed.emit()


func songs() -> Array:
	var good := mine.filter(func(p: String) -> bool: return p not in broken)
	if Game.tune_mine and not good.is_empty():
		return good
	return SONGS.map(func(n: String) -> String: return SONG % n) + good


## A lista mudou: sorteia de novo e larga a que saiu dela.
func reshuffle() -> void:
	_queue.clear()
	if song != "" and song not in songs():
		next_song()


func next_song() -> void:
	_change = true


## Sorteia sem repetir: toca todas antes de embaralhar de novo.
func _fetch() -> void:
	if _queue.is_empty():
		_queue = songs()
		_queue.shuffle()
		if _queue[-1] == song:
			_queue.push_front(_queue.pop_back())
	_next = _queue.pop_back()
	_task = WorkerThreadPool.add_task(_open_next)


func _open_next() -> void:
	_next_stream = _open(_next)


func _start() -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _next not in songs():   # saiu da lista enquanto esperava
		return
	if _next_stream == null:
		broken.append(_next)
		songs_changed.emit()
		return
	_change = false
	song = _next
	_music.stream = _next_stream
	_music.play()


static func _open(path: String) -> AudioStream:
	if path.begins_with("res://"):
		return load(path)
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > BIGGEST:
		return null
	f.close()
	var s: AudioStream
	match path.get_extension().to_lower():
		"mp3": s = AudioStreamMP3.load_from_file(path)
		"ogg": s = AudioStreamOggVorbis.load_from_file(path)
		"wav": s = AudioStreamWAV.load_from_file(path)
	return s if s and s.get_length() > 0.0 else null


## Troca o som de `p` por um arquivo da pasta "midia", se ele existir. Abre em outra thread: 45 min de música travariam a abertura.
func lend(p: AudioStreamPlayer3D, file: String, done: Callable) -> void:
	var path := media.path_join(file)
	if not FileAccess.file_exists(path):
		return
	var got: Array[AudioStream] = []
	var task := WorkerThreadPool.add_task(func() -> void: got.append(_open(path)))
	while not WorkerThreadPool.is_task_completed(task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(task)
	if got[0] and is_instance_valid(p) and is_processing():   # parado = o jogo está fechando
		if got[0] is AudioStreamOggVorbis:
			got[0].loop = true
		p.stream = got[0]
		done.call()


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
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_next_stream = null
	for p: AudioStreamPlayer in _players.values() + _air.values() + [_music]:
		p.stop()
		p.stream = null
	for p: AudioStreamPlayer3D in get_tree().get_nodes_in_group("maquinas_som"):
		p.stop()
		p.stream = null
