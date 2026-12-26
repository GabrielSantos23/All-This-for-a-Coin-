extends Node
## Sons curtos, com variação de tom, e o ambiente de cada camada.

## Ambiente: [m em que começa a entrar, já inteiro, começa a sair, sumiu].
const PLACES := {"ar_quintal": [-2.0, -1.0, 1.0, 10.0], "ar_pedra": [2.0, 10.0, 44.0, 50.0], "ar_caverna": [44.0, 50.0, 78.0, 84.0], "ar_gelo": [78.0, 84.0, 118.0, 124.0], "ar_selva": [118.0, 124.0, 158.0, 164.0], "ar_cidade": [158.0, 164.0, 900.0, 901.0]}
const AIR := 0.45

var _players := {}
var _air := {}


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
	for p: AudioStreamPlayer in _players.values() + _air.values():
		p.stop()
		p.stream = null
	for p: AudioStreamPlayer3D in get_tree().get_nodes_in_group("maquinas_som"):
		p.stop()
		p.stream = null
