extends Node
## Sons curtos, com variação de tom.

var _players := {}


func _ready() -> void:
	for n: String in ["colher", "pa", "picareta", "britadeira", "clique", "pedra", "terra", "passo", "queda", "item", "moeda", "corda", "venda", "compra", "fala"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.ogg" % n)
		p.max_polyphony = 8
		add_child(p)
		_players[n] = p


func play(n: String, volume := 0.6, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _players[n]
	p.volume_linear = volume
	p.pitch_scale = pitch * randf_range(0.94, 1.06)
	p.play()


## Som contínuo de máquina, preso a um lugar. Começa em silêncio.
func loop_3d(n: String) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = load("res://assets/audio/%s.ogg" % n)
	(p.stream as AudioStreamOggVorbis).loop = true
	p.unit_size = 3.0
	p.max_distance = 35.0
	p.volume_linear = 0.5
	p.autoplay = true
	p.stream_paused = true
	p.add_to_group("maquinas_som")
	return p


func stop_all() -> void:
	for p: AudioStreamPlayer in _players.values():
		p.stop()
		p.stream = null
	for p: AudioStreamPlayer3D in get_tree().get_nodes_in_group("maquinas_som"):
		p.stop()
		p.stream = null
