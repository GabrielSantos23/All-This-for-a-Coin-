class_name Hideout
extends Node3D
## O que o bunker e os esconderijos das camadas têm em comum: salas de caixas atrás da parede do buraco, fora da grade do terreno.

signal said(who: String, text: String)

const LAYER := 4                         # camada que o sol não ilumina
const KNOWN := 1000                      # em Game.heard: abriu a porta do bunker; os outros vêm a partir de Den.FIRST

var terrain: Terrain
var player: Player


## Sala secreta conta como lugar permitido, mesmo fora do quintal.
static func holds(p: Vector3) -> bool:
	return Bunker.inside(p) or Home.inside(p) or range(Terrain.DENS.size()).any(func(i: int) -> bool: return Den.inside(i, p))


## Anota a descoberta. A conquista conta quantos lugares diferentes já foram abertos.
static func discover(id: int) -> void:
	Game.heard[id] = true
	Feats.reach("esconderijo", ([KNOWN] + range(Den.FIRST, Den.FIRST + Terrain.DENS.size())).filter(func(i: int) -> bool: return Game.heard.has(i)).size())
	Game.save()


## O sol não entra e, de longe, nada disto é desenhado.
func _indoors() -> void:
	for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		g.layers = LAYER
		g.visibility_range_end = 45.0


## Uma laje com colisão.
func _slab(from: Vector3, to: Vector3, mat: Material) -> void:
	var size := (to - from).abs()
	Shape.add(self, Shape.box(size), mat, (from + to) / 2.0)
	Shape.solid(self, size, (from + to) / 2.0)


func _lamp(at: Vector3, color: Color, reach: float, power: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = color
	l.omni_range = reach
	l.light_energy = power
	l.light_cull_mask = ~2
	l.shadow_enabled = shadow
	l.distance_fade_enabled = true
	l.distance_fade_begin = 26.0
	add_child(l)
	return l


func _sign(text: String, at: Vector3, turn: float, size := 0.0042) -> Label3D:
	var l := Station.plate(self, text, at, size)
	l.rotation.y = turn
	return l


## Modelo com uma caixa de colisão em volta.
func _heavy(id: String, at: Vector3, turn: float, size: Vector3) -> Node3D:
	var n := Models.put(self, id, at, turn)
	Shape.solid(self, size, at + Vector3.UP * size.y / 2.0).rotation.y = turn
	return n
