class_name Treasure
extends Node3D
## Um baú. Brilha, avisa quando você chega perto e abre com E.

signal opened(id: int)

const SENSE := 6.0

var id := 0
var player: Player
var terrain: Terrain
var locked := false         # o do vizinho só abre depois da conversa
var _lid: Node3D
var _open := false
var _born := 0.0
var _ground := 0.0
var _beep := 0.0
var _shine: GPUParticles3D
var _solid: StaticBody3D


static func places() -> Array[Vector3]:
	var all: Array[Vector3] = []
	for r: Array in Terrain.ROOMS:
		all.append(r[0])
	all[7] += Vector3(-1.6, 0, 1.2)   # ao lado do mamute
	all.append(Vector3(-5.6, Terrain.MINE.position.y, Terrain.MINE.get_center().z + 0.2))
	all.append(Vector3(5.2, Terrain.HALLS[1].y, 4.7))
	all.append(Vector3(-4.6, Terrain.HALLS[2].y, 5.0))
	all.append(Bunker.BRIBE)
	for i in Terrain.DENS.size():
		all.append(Den.chest_spot(i))
	return all


func _ready() -> void:
	_born = position.y
	_ground = position.y
	var body := Models.put(self, "bau", Vector3.ZERO, atan2(-position.x, -position.z))
	_lid = body.find_child("tampa*", true, false)
	_solid = Shape.solid(self, Vector3(0.9, 0.7, 0.9), Vector3(0, 0.35, 0))
	_shine = Fx.motes(14, Vector3(0.6, 0.4, 0.6), 1.6)
	_shine.position.y = 0.7
	Fx.tone(_shine, Color(1.0, 0.85, 0.3), Vector3(0, 0.5, 0))
	add_child(_shine)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.8, 0.35)
	lamp.light_energy = 1.3
	lamp.omni_range = 4.0
	lamp.position.y = 1.1
	lamp.light_cull_mask = ~2
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 25.0
	add_child(lamp)
	if Game.chests.has(id):   # já foi aberto em outro dia
		_vanish()


func _process(delta: float) -> void:
	if Engine.get_process_frames() % 12 == id % 12:   # cavaram embaixo: cai até o chão
		_ground = terrain.floor_below(position.x, position.z, position.y + 0.4)
	if _ground < _born - 0.25:
		position.y = move_toward(position.y, _ground, delta * 7.0)
	if _open:
		return
	if Game.chests.has(id):   # alguém abriu: mostra o tesouro, encolhe e some
		_open = true
		_shine.emitting = false
		var tw := create_tween()
		tw.tween_property(_lid, "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.7)
		tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_callback(_vanish)
		return
	# Bipe de detector: mais rápido e agudo quanto mais perto.
	var gap := position.distance_to(player.position)
	var reach := SENSE * Game.mult("bau")
	_beep -= delta
	if not locked and gap < reach and _beep <= 0.0 and Game.playing():
		_beep = lerpf(0.25, 1.3, gap / reach)
		Sfx.play("clique", 0.22, lerpf(2.2, 1.1, gap / reach))


## O nó fica, porque a lista de baús é por número; o baú, não.
func _vanish() -> void:
	_open = true
	hide()
	_solid.process_mode = PROCESS_MODE_DISABLED
	(_solid.get_child(0) as CollisionShape3D).disabled = true
	set_process(false)


func center(_p: Vector3) -> Vector3:
	return global_position + Vector3.UP * 0.5


func in_reach(p: Vector3) -> bool:
	return not _open and position.distance_to(p) < 2.6


func prompt() -> Array:
	return ["Este é do Edemilson. Fale com ele antes", false] if locked else ["Abrir o baú", true]


func use() -> void:
	if not locked and not _open and not Game.chests.has(id):
		opened.emit(id)
