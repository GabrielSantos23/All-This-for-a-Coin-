class_name Day
## Dia e noite. O relógio é o tempo de jogo, que já fica salvo e que o dono da sala manda para as visitas.

const DIA := 480.0           # s de sol
const NOITE := 180.0         # s de lua
const MANHA := 90.0          # hora em que um jogo novo começa
const FADE := 28.0           # s de passagem

## [luz ambiente, energia, neblina, cor da luz do céu, energia dela] em cada hora.
const SOL := [Color(0.83, 0.87, 0.95), 0.46, Color(0.75, 0.86, 0.92), Color(1.0, 0.94, 0.82), 1.0]
const POENTE := [Color(0.98, 0.78, 0.76), 0.42, Color(0.94, 0.70, 0.55), Color(1.0, 0.66, 0.38), 0.9]
const LUA := [Color(0.50, 0.60, 0.98), 0.42, Color(0.10, 0.14, 0.27), Color(0.60, 0.72, 1.0), 0.42]


## A hora em `played` segundos de jogo: cores, direção da luz, `noite` e `poente` de 0 a 1.
static func at(played: float) -> Dictionary:
	var t := fposmod(played + MANHA, DIA + NOITE)
	var moon := t >= DIA
	var p := (t - DIA) / NOITE if moon else t / DIA   # caminho da luz no céu
	var edge := minf(t - DIA, DIA + NOITE - t) if moon else minf(t, DIA - t)   # s até trocar de astro
	var night := smoothstep(-FADE, FADE * 0.5, edge if moon else -edge)
	var dusk := 0.0 if moon else 1.0 - smoothstep(FADE * 0.6, FADE * 2.4, edge)
	var out := {"noite": night, "poente": dusk * (1.0 - night), "giro": Vector3(-(0.2 + 0.85 * sin(p * PI)), lerpf(1.7, -0.5, p), 0), "luar": moon}
	for i in 5:
		out[i] = lerp(lerp(SOL[i], POENTE[i], dusk), LUA[i], night)
	out[3] = LUA[3] if moon else lerp(SOL[3], POENTE[3], dusk)
	# O sol e a lua são a mesma luz: ela se apaga, muda de lado e volta. Nunca zera, porque desligar a sombra trava um quadro.
	out[4] = maxf((LUA[4] if moon else lerpf(SOL[4], POENTE[4], dusk)) * smoothstep(0.0, FADE * 0.7, edge), 0.02)
	return out


## O próximo anoitecer ou amanhecer a pelo menos `gap` s daqui: [segundos de jogo, nome].
static func deadline(played: float, gap: float) -> Array:
	var t := fposmod(played + MANHA, DIA + NOITE)
	var edge := DIA if t < DIA else DIA + NOITE
	while edge - t < gap:
		edge += NOITE if is_equal_approx(fposmod(edge, DIA + NOITE), DIA) else DIA
	return [played + edge - t, "anoitecer" if is_equal_approx(fposmod(edge, DIA + NOITE), DIA) else "amanhecer"]


## Postes e janelas. Luz de verdade entra no grupo "noite", com a força em meta.
static func lamps(tree: SceneTree, night: float) -> void:
	for l: Light3D in tree.get_nodes_in_group("noite"):
		l.visible = night > 0.02
		l.light_energy = night * l.get_meta("forca")
	Models.night(night)


static func lamp(parent: Node3D, pos: Vector3, reach: float, power: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(1.0, 0.82, 0.52)
	l.omni_range = reach
	l.light_cull_mask = ~2   # as mãos têm luz própria (hands.gd)
	l.set_meta("forca", power)
	l.add_to_group("noite")
	l.visible = false
	parent.add_child(l)
	return l
