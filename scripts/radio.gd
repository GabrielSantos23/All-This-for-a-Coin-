class_name Radio
extends Node3D
## O radinho do Edemilson, em cima do muro. Toca em loop enquanto há alguém perto; sem ninguém, para, e depois segue de onde estava.
## O dono da sala marca o tempo, então todos ouvem o mesmo trecho. O arquivo fica na pasta "midia" de quem joga; sem ele, toca o lofi de sempre.

const FILE := "radinho.ogg"
const ENTER := 12.0         # m para "chegou perto"
const LEAVE := 17.0         # e para "foi embora": de lá já não se ouve (16 m)

var player: Player
var on := false
var clock := 0.0            # s tocados até agora
var song := Sfx.loop_3d("radio", 0.4, LEAVE - 1.0)
var lent := false           # o arquivo existe e está em uso
var _near := {}             # quem está perto


func _ready() -> void:
	add_to_group("radinho")
	song.bus = "Musica"
	song.autoplay = false
	song.stream_paused = false
	add_child(song)
	Sfx.lend(song, FILE, func() -> void:
		lent = true
		tune(on, clock))


func _process(delta: float) -> void:
	if on:
		clock += delta
	if Net.guest:
		return
	var people := {0: player.position}
	for id: int in Net.avatars:
		people[id] = Net.avatars[id].goal
	var came := false
	for id: int in _near.keys():
		if not people.has(id) or people[id].distance_to(global_position) > LEAVE:
			_near.erase(id)
	for id: int in people:
		if not _near.has(id) and people[id].distance_to(global_position) < ENTER:
			_near[id] = true
			came = true   # quem entrou na sala depois também precisa saber em que ponto está
	if came or on and _near.is_empty():
		tune(not _near.is_empty(), clock)
		if Net.on:
			Net.radio.rpc(on, clock)


func tune(play: bool, at: float) -> void:
	on = play
	clock = at
	var spot := fmod(at, song.stream.get_length())
	if not on:
		song.stop()   # e não pausa: logo depois de play(), o Godot a ignora
	elif not song.playing or absf(song.get_playback_position() - spot) > 1.0:   # já no ponto, não dá salto
		song.play(spot)
