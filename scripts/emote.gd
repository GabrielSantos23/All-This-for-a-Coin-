class_name Emote
## Os gestos da roda: que pose o boneco faz em cada instante. Quem mexe as peças é scripts/avatar.gd.

## "dura" em segundos; 0 = até a pessoa se mexer. "foto": instante que o representa parado na roda.
const TODOS := {
	"aceno": {"nome": "Acenar", "dura": 2.8, "foto": 0.72},
	"aponta": {"nome": "Apontar", "dura": 3.0, "foto": 0.9},
	"palmas": {"nome": "Aplaudir", "dura": 3.4, "foto": 0.9},
	"viva": {"nome": "Comemorar", "dura": 3.0, "foto": 1.14},
	"danca": {"nome": "Dançar", "dura": 0.0, "foto": 1.15},
	"sei_la": {"nome": "Sei lá", "dura": 2.6, "foto": 0.8},
	"choro": {"nome": "Chorar", "dura": 4.4, "foto": 2.2},
	"soneca": {"nome": "Tirar soneca", "dura": 0.0, "foto": 4.0},
	"toca": {"nome": "Toca aqui", "dura": 7.0, "foto": 0.5, "dupla": 1.7},      # dupla: s depois que alguém responde
	"abraco": {"nome": "Abraçar", "dura": 7.0, "foto": 1.0, "dupla": 2.6},
}
const BATE := 0.45           # s até as mãos se encontrarem
const PALMA := 0.34          # s entre uma palma e outra
const PULO := 0.75           # s de um pulo da comemoração
const TEMPO := 0.46          # s de cada batida da dança
const REPOUSO := Vector3(0.12, -0.53, 0.05)
const QUADRIL := Vector3(0.07, -0.42, 0.1)


static func over(id: String, t: float, met := -1.0) -> bool:
	if met >= 0.0:
		return met >= TODOS[id].dupla
	return TODOS[id].dura > 0.0 and t >= TODOS[id].dura


## Parado, de braços soltos. Vetores do ombro ao pulso, com x para fora do corpo, y para cima e z para a frente.
static func rest() -> Dictionary:
	return {
		"esq": REPOUSO, "dir": REPOUSO,
		"cot_esq": Vector3(0.5, -0.4, -0.7), "cot_dir": Vector3(0.5, -0.4, -0.7),       # para onde o cotovelo aponta
		"palma_esq": Vector3(-1, 0, 0), "palma_dir": Vector3(-1, 0, 0),                 # para onde a palma olha
		"dedos_esq": Vector3.ZERO, "dedos_dir": Vector3.ZERO,                           # zero = na linha do antebraço
		"mao_esq": "aberta", "mao_dir": "aberta",
		"sobe": 0.0, "deita": 0.0, "gira": 0.0,        # corpo inteiro: m do chão, 0 em pé a 1 deitado, giro
		"agacha": 0.0, "pernas": Vector2.ZERO, "joelhos": Vector2.ZERO,
		"tronco": Vector3.ZERO, "cabeca": Vector3.ZERO, "ombros": 0.0, "mola": 0.0,     # mola: + estica, - achata
		"olhos": "abre", "boca": "sorri", "testa": Vector2.ZERO, "olhar": Vector2.ZERO, # testa: altura, tristeza
	}


## A pose no instante t: entra passando um pouco do ponto, feito desenho, e sai macio.
static func pose(id: String, t: float, pitch := 0.0, met := -1.0) -> Dictionary:
	var p := _pose(id, t, pitch) if not TODOS[id].has("dupla") else _pair(id, t, met)
	var long: float = TODOS[id].dura
	var w := _back(clampf(t / 0.32, 0.0, 1.0))
	if met >= 0.0:
		t = met
		long = TODOS[id].dupla
	if long > 0.0:
		w *= 1.0 - smoothstep(long - 0.3, long, t)
	return blend(rest(), p, w)


static func blend(a: Dictionary, b: Dictionary, w: float) -> Dictionary:
	var p := b if w > 0.5 else a
	p = p.duplicate()
	for k: String in p:
		if not p[k] is String:
			p[k] = lerp(a[k], b[k], w)
	return p


static func _back(x: float) -> float:
	return 1.0 + 2.4 * pow(x - 1.0, 3.0) + 1.4 * pow(x - 1.0, 2.0)


static func _pose(id: String, t: float, pitch: float) -> Dictionary:
	var p := rest()
	match id:
		"aceno":
			var way := sin(t * 11.0)
			p.dir = Vector3(0.28 + 0.12 * way, 0.37 - 0.03 * absf(way), 0.1)
			p.cot_dir = Vector3(1, -0.7, 0.1)
			p.palma_dir = Vector3(0, 0, 1)
			p.dedos_dir = Vector3(0.45 * sin(t * 11.0 - 0.7), 1, 0)   # a mão atrasa um pouco em relação ao braço
			p.esq = QUADRIL
			p.cot_esq = Vector3(1, 0.1, -0.35)
			p.mao_esq = "punho"
			p.tronco = Vector3(0, 0.12, 0.07 + 0.03 * way)
			p.cabeca = Vector3(-0.06, -0.1, -0.13 + 0.05 * way)
			p.agacha = 0.12 + 0.1 * absf(sin(t * 5.5))
			p.boca = "ri"
			p.testa.x = 1.0
		"aponta":
			# Puxa o braço para trás e só então espeta o ar.
			var go := _back(clampf((t - 0.22) / 0.2, 0.0, 1.0))
			var tap := maxf(0.0, sin(t * 9.0)) * 0.05 * float(t > 0.7)
			p.dir = Vector3(0.12, -0.2, -0.12).lerp(Vector3(-0.1, sin(pitch), cos(pitch)) * (0.54 - tap), go)
			p.cot_dir = Vector3(0.8, -0.6, -0.2)
			p.palma_dir = Vector3(-0.35, -1, 0)
			p.mao_dir = "dedo"
			p.esq = QUADRIL
			p.cot_esq = Vector3(1, 0.1, -0.35)
			p.mao_esq = "punho"
			p.tronco = Vector3(-0.12, -0.25, 0).lerp(Vector3(0.16, 0.22, 0), go)
			p.pernas = Vector2(-0.3, 0.32) * go
			p.joelhos = Vector2(0.3, 0.05) * go
			p.sobe = -0.03 * go
			p.cabeca = Vector3(-pitch * 0.6 - 0.1, -0.2 * go, 0.0)
			p.olhos = "abre"
			p.boca = "o" if t < 1.5 else "ri"
			p.testa = Vector2(1.2, 0.0)
		"palmas":
			var gap := pow(absf(sin(t * PI / PALMA)), 0.7)
			p.esq = Vector3(-0.2 + 0.17 * gap, 0.03 + 0.04 * gap, 0.4)
			p.dir = p.esq
			p.cot_esq = Vector3(1, -0.8, -0.1)
			p.cot_dir = p.cot_esq
			p.dedos_esq = Vector3(0.25 * gap, 0.75, 0.65)
			p.dedos_dir = p.dedos_esq
			p.tronco = Vector3(0.05 - 0.05 * gap, 0.1 * sin(t * PI / PALMA * 0.5), 0.06 * sin(t * PI / PALMA * 0.5))
			p.cabeca = Vector3(-0.05 + 0.08 * gap, 0, 0.1 * sin(t * PI / PALMA * 0.5))
			p.agacha = 0.1 + 0.12 * (1.0 - gap)
			p.olhos = "ri"
			p.boca = "ri"
			p.testa.x = 0.8
		"viva":
			# Agacha, estica no ar, achata na queda.
			var k := fmod(t, PULO) / PULO
			var air := clampf((k - 0.24) / 0.6, 0.0, 1.0)
			var high := 4.0 * air * (1.0 - air)
			var low := 1.0 - smoothstep(0.0, 0.24, absf(k - 0.12)) if k < 0.24 else smoothstep(0.84, 1.0, k)
			p.sobe = 0.42 * high
			p.agacha = 0.7 * low
			p.mola = 0.12 * high - 0.1 * low
			var up := Vector3(0.24, 0.47, 0.04)
			var down := Vector3(0.24, -0.06, 0.3)
			p.esq = down.lerp(up, smoothstep(0.1, 0.42, k) * (1.0 - smoothstep(0.86, 1.0, k)))
			p.dir = p.esq
			p.cot_esq = Vector3(1, -0.5, 0.2)
			p.cot_dir = p.cot_esq
			p.palma_esq = Vector3(0, 0, 1)
			p.palma_dir = p.palma_esq
			p.mao_esq = "punho"
			p.mao_dir = "punho"
			var side := 1.0 if int(t / PULO) % 2 == 0 else -1.0
			p.pernas = Vector2(-0.75 if side > 0.0 else 0.25, 0.25 if side > 0.0 else -0.75) * high
			p.joelhos = Vector2(1.25, 1.25) * high
			p.cabeca = Vector3(-0.28 * high + 0.1 * low, 0, 0.12 * side)
			p.olhos = "ri"
			p.boca = "ri"
			p.testa.x = 1.3
		"danca":
			p = _dance(t / TEMPO)
		"sei_la":
			var up := 0.85 + 0.15 * sin(t * 6.0)
			p.esq = Vector3(0.24, -0.13 + 0.05 * up, 0.24)
			p.dir = p.esq
			p.cot_esq = Vector3(0.35, -1, -0.45)
			p.cot_dir = p.cot_esq
			p.palma_esq = Vector3(0, 1, 0.15)
			p.palma_dir = p.palma_esq
			p.dedos_esq = Vector3(0.9, 0.0, 0.55)
			p.dedos_dir = p.dedos_esq
			p.ombros = 0.075 * up
			p.tronco = Vector3(-0.07, 0, 0.05)
			p.cabeca = Vector3(0.08, 0.12, 0.26 * up)
			p.olhar = Vector2(-1.0 if fmod(t, 1.6) < 0.8 else 1.0, 0.7)
			p.boca = "triste"
			p.testa = Vector2(1.5, 0.35)
			p.pernas = Vector2(0.04, -0.12)
			p.joelhos = Vector2(0.0, 0.2)
		"choro":
			# Esfrega os olhos soluçando e aí abre o berreiro.
			var sob := sin(t * 15.0) * 0.5 + 0.5
			var wail := smoothstep(1.25, 1.5, t)
			var rub := Vector3(0.02 * sin(t * 12.0), 0.02 * cos(t * 12.0), 0)
			p.esq = (Vector3(-0.04, 0.23, 0.33) + rub).lerp(Vector3(0.2, -0.4, 0.14 + 0.03 * sob), wail)
			p.dir = (Vector3(-0.04, 0.23, 0.33) - rub).lerp(Vector3(0.2, -0.4, 0.14 + 0.03 * sob), wail)
			p.cot_esq = Vector3(1, -0.7, 0.1).lerp(Vector3(1, 0, -0.6), wail)
			p.cot_dir = p.cot_esq
			p.dedos_esq = Vector3(-0.75, 0.65, -0.1).lerp(Vector3(0.3, -0.9, 0.35), wail)
			p.dedos_dir = p.dedos_esq
			p.palma_esq = Vector3(-0.3, 0.1, -1).lerp(Vector3(0, -0.3, -1), wail)
			p.palma_dir = p.palma_esq
			p.mao_esq = "punho"
			p.mao_dir = "punho"
			p.ombros = 0.035 * sob + 0.02
			p.cabeca = Vector3(0.26 + 0.05 * sob, 0, 0).lerp(Vector3(-0.42 + 0.05 * sob, 0, 0.09 * sin(t * 5.0)), wail)
			p.tronco = Vector3(0.12, 0, 0).lerp(Vector3(-0.1, 0, 0.05 * sin(t * 5.0)), wail)
			p.agacha = 0.22 + 0.06 * sob
			p.olhos = "fecha"
			p.boca = "triste"
			p.testa = Vector2(0.4, 1.0)
		"soneca":
			# Espreguiça bocejando, deita e cruza a perna.
			var yawn := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.95, 1.25, t))
			var lie := smoothstep(1.05, 1.6, t)
			var air := sin((t - 1.6) * 1.9) * lie
			p.deita = lie
			p.esq = REPOUSO.lerp(Vector3(0.24, 0.48, 0.0), yawn).lerp(Vector3(-0.02, 0.36, -0.07), lie)
			p.dir = p.esq
			p.cot_esq = Vector3(1, 0.1, 0.0).lerp(Vector3(1, 0.35, -0.05), lie)
			p.cot_dir = p.cot_esq
			p.dedos_esq = Vector3(0, 1, 0).lerp(Vector3(-1, 0.15, 0), lie)
			p.dedos_dir = p.dedos_esq
			p.palma_esq = Vector3(0, 0, 1)
			p.palma_dir = p.palma_esq
			p.mao_esq = "punho" if lie < 0.5 else "aberta"
			p.mao_dir = p.mao_esq
			p.pernas = Vector2(-0.8, -1.12) * lie
			p.joelhos = Vector2(1.45, 0.95 + 0.12 * sin(t * 2.6)) * lie
			p.tronco = Vector3(-0.14 * yawn, 0, 0)
			p.cabeca = Vector3(-0.22 * yawn + 0.18 * lie, 0, 0.05 * air)
			p.mola = 0.07 * yawn
			p.sobe = 0.012 * air
			p.olhos = "fecha"
			p.boca = "o" if yawn > 0.3 or air > 0.4 else "sorri"
			p.testa.x = yawn + 0.3
	return p


## Oito tempos: quatro de discoteca, três de rolinho e um giro. `b` em batidas.
static func _dance(b: float) -> Dictionary:
	var p := rest()
	var k := fmod(b, 8.0)
	var hit := fmod(b, 1.0)
	var pulse := pow(1.0 - hit, 2.0)         # cai na batida e volta
	var side := 1.0 if int(b) % 2 == 0 else -1.0
	var sway := lerpf(-side, side, _back(clampf(hit / 0.45, 0.0, 1.0)))
	p.agacha = 0.16 + 0.34 * pulse
	p.mola = 0.05 - 0.09 * pulse
	p.tronco = Vector3(0.04, 0.2 * sway, 0.15 * sway)
	p.cabeca = Vector3(0.12 * pulse - 0.05, -0.12 * sway, -0.16 * sway)
	p.olhos = "ri"
	p.boca = "ri"
	p.testa.x = 1.0
	p.pernas = Vector2(-0.32, 0.05) if sway > 0.0 else Vector2(0.05, -0.32)
	p.pernas *= absf(sway) * (1.0 - pulse)
	p.joelhos = Vector2(0.75, 0.0) if sway > 0.0 else Vector2(0.0, 0.75)
	p.joelhos *= absf(sway) * (1.0 - pulse)
	if k < 4.0:
		var up := sway * 0.5 + 0.5
		p.dir = Vector3(-0.2, -0.3, 0.3).lerp(Vector3(0.32, 0.38, 0.1), up)
		p.mao_dir = "dedo"
		p.palma_dir = Vector3(-0.2, -0.3, 1)
		p.cot_dir = Vector3(1, -0.6, 0.0)
		p.esq = QUADRIL
		p.cot_esq = Vector3(1, 0.1, -0.35)
		p.mao_esq = "punho"
	else:
		var a := b * TAU
		p.esq = Vector3(-0.12, -0.1 + 0.09 * sin(a), 0.31 + 0.08 * cos(a))
		p.dir = Vector3(-0.12, -0.1 - 0.09 * sin(a), 0.31 - 0.08 * cos(a))
		p.cot_esq = Vector3(1, -0.35, 0)
		p.cot_dir = p.cot_esq
		p.palma_esq = Vector3(0, -0.3, -1)
		p.palma_dir = p.palma_esq
		p.mao_esq = "punho"
		p.mao_dir = "punho"
	if k >= 7.0:
		p.gira = TAU * smoothstep(0.0, 0.9, k - 7.0)
		p.esq = Vector3(0.45, 0.12, 0.05)
		p.dir = p.esq
		p.palma_esq = Vector3(0, -1, 0)
		p.palma_dir = p.palma_esq
		p.mao_esq = "aberta"
		p.mao_dir = "aberta"
	return p


## Gestos de duas pessoas: `met` < 0 é quem espera, de mão no ar; depois disso, os dois juntos.
static func _pair(id: String, t: float, met: float) -> Dictionary:
	var p := rest()
	var sad := smoothstep(4.6, 5.2, t) if met < 0.0 else 0.0   # ninguém veio
	p.testa = Vector2(1.0, 0.0).lerp(Vector2(0.6, 1.0), sad)
	p.boca = "triste" if sad > 0.5 else "ri"
	p.agacha = 0.12 + 0.08 * absf(sin(t * 5.0)) * (1.0 - sad)
	if id == "toca":
		var wait := Vector3(0.2 + 0.03 * sin(t * 5.0), 0.42 - 0.3 * sad, 0.2)
		var back := smoothstep(0.0, 0.26, met)
		var hit := smoothstep(0.3, BATE, met)
		var fist := smoothstep(0.85, 1.05, met)
		p.dir = wait.lerp(Vector3(0.24, 0.36, -0.12), back).lerp(Vector3(-0.27, 0.3, 0.36), hit).lerp(Vector3(0.2, 0.46, 0.12), fist)
		p.cot_dir = Vector3(1, -0.7, 0.0)
		p.palma_dir = Vector3(0, 0, 1)
		p.dedos_dir = Vector3(0.1, 1, 0.05)
		p.mao_dir = "punho" if fist > 0.5 else "aberta"
		p.esq = QUADRIL
		p.cot_esq = Vector3(1, 0.1, -0.35)
		p.mao_esq = "punho"
		p.tronco = Vector3(0, -0.12, 0).lerp(Vector3(-0.06, -0.35, 0), back).lerp(Vector3(0.1, 0.22, 0), hit).lerp(Vector3(-0.06, 0, 0), fist)
		p.mola = 0.07 * sin(clampf(inverse_lerp(BATE, BATE + 0.3, met), 0.0, 1.0) * PI)
		p.sobe = 0.16 * sin(clampf(inverse_lerp(0.9, 1.3, met), 0.0, 1.0) * PI)
		p.cabeca = Vector3(0.3 * sad - 0.08, 0, 0)
		if met >= BATE:
			p.olhos = "ri"
	else:
		var close := _back(clampf((met - 0.2) / 0.4, 0.0, 1.0)) if met >= 0.0 else 0.0
		var pat := absf(sin(maxf(met - 0.7, 0.0) * 7.0)) * 0.05
		p.esq = Vector3(0.42, 0.02 + 0.04 * sin(t * 4.0) - 0.25 * sad, 0.28).lerp(Vector3(-0.02, -0.1 + pat, 0.45), close)
		p.dir = Vector3(0.42, 0.02 - 0.04 * sin(t * 4.0) - 0.25 * sad, 0.28).lerp(Vector3(-0.02, 0.06 - pat, 0.45), close)
		p.cot_esq = Vector3(1, -0.4, -0.1)
		p.cot_dir = p.cot_esq
		p.palma_esq = Vector3(-0.5, 0, 1).lerp(Vector3(-0.3, 0, -1), close)
		p.palma_dir = p.palma_esq
		p.dedos_esq = Vector3(0.7, 0.3, 0.6).lerp(Vector3(-1, 0.1, 0.1), close)
		p.dedos_dir = p.dedos_esq
		p.tronco = Vector3(-0.05, 0, 0).lerp(Vector3(0.1, 0, 0.07 * sin(t * 3.0)), close)
		p.cabeca = Vector3(0.3 * sad - 0.05, 0, 0).lerp(Vector3(0.05, 0.1, 0.24), close)   # cada cabeça para um lado
		if close > 0.5:
			p.olhos = "fecha"
			p.boca = "sorri"
	return p
