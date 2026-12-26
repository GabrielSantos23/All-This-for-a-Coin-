class_name Hands
extends Node3D
## Mãos e ferramenta na frente da câmera, com a animação do golpe.

const REST := {"colher": Vector3(0.24, -0.23, -0.5), "pa": Vector3(0.27, -0.3, -0.55),
	"picareta": Vector3(0.27, -0.32, -0.5), "britadeira": Vector3(0.2, -0.36, -0.62)}

var sway := Vector2.ZERO
var _shown := ""
var _drop := 0.0          # 1 = abaixada, ao trocar de ferramenta


func show_tool(id: String) -> void:
	if id == _shown:
		return
	_shown = id
	_drop = 1.0
	for c in get_children():
		remove_child(c)
		c.queue_free()
	add_child(Models.make(id, true))


## `t` vai de 0 a 1 ao longo do golpe; -1 = parado. `hit` é o instante do impacto.
func pose(t: float, hit: float, walk: float, moving: float, delta: float) -> void:
	_drop = move_toward(_drop, 0.0, delta * 4.0)
	sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta))
	var wind := 0.0      # recuo antes de bater
	var strike := 0.0    # avanço no impacto
	var scoop := 0.0     # giro de quem arranca a terra
	if t >= 0.0 and _shown == "britadeira":
		strike = 0.3 + 0.35 * sin(t * PI)   # encosta e martela
	elif t >= 0.0:
		var ready_at := hit * 0.6
		wind = smoothstep(0.0, ready_at, t) * (1.0 - smoothstep(ready_at, hit, t))
		strike = smoothstep(ready_at, hit, t) * (1.0 - smoothstep(hit + 0.1, 1.0, t))
		scoop = smoothstep(hit, hit + 0.2, t) * (1.0 - smoothstep(0.75, 1.0, t))
	var big := {"colher": 1.0, "pa": 1.9, "picareta": 2.6, "britadeira": 0.8}[_shown] as float
	position = REST[_shown] + Vector3(cos(walk * PI) * 0.007, absf(sin(walk * PI)) * -0.01, 0) * moving
	position += Vector3(0, 0.035, 0.055) * wind * big + Vector3(-0.07, -0.02, -0.15) * strike * big + Vector3(0, 0.05, 0.03) * scoop * big
	position += Vector3(sway.x, sway.y, 0) * 0.0006
	position.y -= _drop * 0.4
	rotation = Vector3(0.12, 0.16 if _shown != "britadeira" else 0.05, 0.0) + Vector3(0.3, 0, 0) * wind * big + Vector3(-0.38, 0.06, 0) * strike + Vector3(0.4, 0, -0.35) * scoop
