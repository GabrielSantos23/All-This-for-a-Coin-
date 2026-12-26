extends Node
## Sons curtos, com variação de tom.

var _players := {}


func _ready() -> void:
	for n: String in ["colher", "pa", "picareta", "britadeira", "clique", "pedra", "terra", "passo", "queda", "item", "moeda", "corda", "venda", "compra"]:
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


func stop_all() -> void:
	for p: AudioStreamPlayer in _players.values():
		p.stop()
		p.stream = null
