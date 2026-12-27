class_name Street
extends Node3D
## Uma rua num barranco, atrás da cerca: casas, comércio, postes com fios, carros que saem de um túnel e entram no outro, e gente na calçada. Só enfeite.
## A mesma cena serve dos dois lados do quintal: a do sul é girada meia volta.

const UP := 2.7              # altura do barranco: abaixo disso a cerca esconderia tudo
const FAR := 73.0            # onde os carros somem e voltam do outro lado, já no escuro do túnel
const LANES := {-37.2: 1.0, -40.4: -1.0}   # z da faixa -> sentido em x
const COLORS := [Color("e8473a"), Color("2f7fc4"), Color("ffc02e"), Color("f7f0e0"), Color("3fb56c"), Color("9a5be0")]
const HOMES := [["sobrado", "casa", "sobrado", "mercado", "casa", "sobrado", "sobrado", "casa", "sobrado"],
	["sobrado", "padaria", "sobrado", "casa", "sobrado", "sobrado", "mercado", "casa", "sobrado"]]
const SIGNS := {"mercado": "MERCADINHO", "padaria": "PADARIA"}
## Mobiliário: [modelo, x, z, giro]. A calçada de cá fica em -34.6 e a de lá em -43.
const PROPS := [
	[["ponto", -13.0, -43.2, 0.0], ["orelhao", 5.5, -34.6, 0.0], ["banco", 9.5, -34.7, PI], ["lixeira", 11.6, -34.6, PI], ["placa", -22.0, -34.3, PI / 2.0], ["pare", 26.0, -34.3, -PI / 2.0], ["jornal", 20.0, -44.6, 0.0], ["lixeira", -34.0, -43.2, 0.0], ["banco", 33.0, -43.3, 0.0], ["escadaria", 14.5, -30.1, 0.0]],
	[["ponto", 24.0, -43.2, 0.0], ["orelhao", -16.0, -34.6, 0.0], ["banco", -12.0, -34.7, PI], ["lixeira", -10.0, -34.6, PI], ["placa", 18.0, -34.3, PI / 2.0], ["pare", -27.0, -34.3, -PI / 2.0], ["jornal", -21.0, -44.6, 0.0], ["lixeira", 13.0, -43.2, 0.0], ["banco", -36.0, -43.3, 0.0], ["escadaria", -14.5, -30.1, 0.0]]]

var player: Player
var south := false
var _cars: Array[Dictionary] = []
var _folk: Array[Dictionary] = []


func _ready() -> void:
	var kind := int(south)
	rotation.y = PI * kind
	var grass := Shape.mat(Color(0.56, 0.72, 0.30), "folhas", 0.3)
	Shape.add(self, Shape.box(Vector3(150, UP, 30)), grass, Vector3(0, UP / 2.0, -48.6))
	var slope := PrismMesh.new()
	slope.left_to_right = 1.0
	slope.size = Vector3(7.0, UP, 150)
	Shape.add(self, slope, grass, Vector3(0, UP / 2.0, -30.1), Vector3(0, PI / 2.0, 0))
	_pave()
	for x: float in [-Hills.MOUTH, Hills.MOUTH]:
		var mouth := Models.put(self, "tunel", Vector3(x, UP, -Hills.ROAD), -PI / 2.0 * signf(x))
		Station.plate(mouth, "TÚNEL DA MOEDA" if not south else "TÚNEL DO TROCO", Vector3(0, 7.55, 0.28), 0.0062)
	var posts: Array[Transform3D] = []
	var wires: Array[Transform3D] = []
	for i in 8:
		var x := -56.0 + i * 16.0
		posts.append(Transform3D(Basis.IDENTITY, Vector3(x, UP + 0.1, -43.4)))
		if i < 7:
			wires.append(Transform3D(Basis.IDENTITY, Vector3(x + 8.0, UP + 0.1, -43.4)))
		Day.lamp(self, Vector3(x, UP + 5.2, -41.4), 14.0, 5.0)
	Models.many(self, "poste", posts)
	Models.many(self, "fios", wires)
	_build_homes(HOMES[kind])
	for p: Array in PROPS[kind]:
		Models.put(self, p[0], Vector3(p[1], 0.0 if p[0] == "escadaria" else UP + 0.17, p[2]), p[3])
	var pots: Array[Transform3D] = []
	for i in 7:
		pots.append(Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-47.0 + i * 15.6 + 3.0 * kind, UP + 0.17, -34.6 if i % 2 else -43.3)))
	Models.many(self, "canteiro", pots)
	var bushes: Array[Transform3D] = []
	for i in 22:   # o barranco
		var deep := fmod(i * 2.63, 5.0) - 2.5
		var x := -60.0 + i * 5.7
		if absf(x - PROPS[kind][-1][1]) > 3.0:
			bushes.append(Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * (0.8 + 0.12 * (i % 5))), Vector3(x, UP * (0.5 - deep / 7.0) - 0.25, -30.1 + deep)))
	Models.many(self, "arbusto", bushes)
	for x: float in ([-49.0, -21.0, 7.0, 35.0] if south else [-49.0, -21.0, 20.5, 49.0]):
		Models.put(self, "arvore", Vector3(x, UP, -48.5), x, 1.5)
	for i in 7:
		var z: float = LANES.keys()[i % 2]
		var bus := i == 3 + kind
		var car := Models.put(self, "onibus" if bus else "carro", Vector3(-FAR + i * FAR * 2.0 / 7.0, UP + 0.07, z), PI / 2.0 * LANES[z])
		Models.dye(car, COLORS[(i + kind * 2) % COLORS.size()])
		_cars.append({"node": car, "z": z, "speed": 8.5 if i % 2 == 0 else 10.0})
	for i in 4:
		var who := Avatar.dress({"cor": (i * 2 + 1 + kind) % Avatar.CORES.size(), "chapeu": (i + kind) % 4, "macacao": (i * 2 + kind) % Avatar.MACACOES.size(), "barba": (i * 3 + kind) % Avatar.BARBAS.size(), "oculos": (i + kind * 2) % Avatar.OCULOS.size()})
		who.position = Vector3(-30.0 + i * 17.0, UP + 0.18, -35.0)
		who.rotation.y = PI / 2.0 * (1 if i % 2 == 0 else -1)
		add_child(who)
		_folk.append({"node": who, "legs": ["perna_e*", "perna_d*", "canela_e*", "canela_d*"].map(func(n: String) -> Node: return who.find_child(n, true, false)), "arms": ["ombro_e*", "ombro_d*"].map(func(n: String) -> Node: return who.find_child(n, true, false)), "way": 1.0 if i % 2 == 0 else -1.0, "pace": 1.2 + i * 0.15})
	Models.shadeless(self)


## Asfalto, calçadas de pedra, faixas, travessia, lombada e bueiros.
func _pave() -> void:
	Shape.add(self, Shape.box(Vector3(150, 0.1, 7.0)), Shape.mat(Color("6a6976"), "asfalto", 0.16), Vector3(0, UP + 0.02, -38.8))
	for z: float in [-34.6, -43.0]:
		Shape.add(self, Shape.box(Vector3(150, 0.24, 1.4)), Shape.mat(Color("d8cfbc"), "lajotas", 0.55), Vector3(0, UP + 0.06, z))
		Shape.add(self, Shape.box(Vector3(150, 0.26, 0.16)), Shape.mat(Color("efe8d6")), Vector3(0, UP + 0.06, z - 0.72 * signf(z + 38.8)))
	var dashes: Array[Transform3D] = []
	for i in 38:
		dashes.append(Transform3D(Basis.IDENTITY, Vector3(-74.0 + i * 4.0, UP + 0.08, -38.8)))
	Shape.many(self, Shape.box(Vector3(2.0, 0.03, 0.18)), Shape.mat(Color("ffe08a"), "asfalto", 0.3), dashes)
	var stripes: Array[Transform3D] = []
	for x: float in [-4.0, 40.0]:
		for i in 8:
			stripes.append(Transform3D(Basis.IDENTITY, Vector3(x, UP + 0.085, -35.9 - i * 0.83)))
	Shape.many(self, Shape.box(Vector3(2.8, 0.03, 0.45)), Shape.mat(Color("f4eedf"), "asfalto", 0.3), stripes)
	var bumps: Array[Transform3D] = []
	for i in 10:
		bumps.append(Transform3D(Basis.IDENTITY, Vector3(-18.0, UP + 0.1, -35.65 - i * 0.7)))
	for tone in 2:
		var half: Array[Transform3D] = []
		for i in range(tone, 10, 2):
			half.append(bumps[i])
		Shape.many(self, Shape.box(Vector3(1.1, 0.12, 0.7)), Shape.mat(Color("ffc02e") if tone else Color("4a4652"), "asfalto", 0.3), half)
	var lids: Array[Transform3D] = []
	for x: float in [-41.0, -9.0, 16.0, 47.0]:
		lids.append(Transform3D(Basis.IDENTITY, Vector3(x, UP + 0.08, -39.9)))
	Shape.many(self, Shape.rod(0.42, 0.42, 0.03, 14), Shape.mat(Color("3c3a46")), lids)


func _build_homes(ids: Array) -> void:
	var walls: Array[Transform3D] = []
	var paths: Array[Transform3D] = []
	for i in ids.size():
		var id: String = ids[i]
		var at := Vector3(-56.0 + i * 14.0, UP, -50.5 - (i % 2) * 1.2)
		var home := Models.put(self, id, at, 0.0, 1.0 + 0.08 * (i % 3) if id == "sobrado" else 1.0)
		Models.dye(home, Hills.PAINT[(i * 3 + int(south) * 2) % Hills.PAINT.size()])
		if SIGNS.has(id):
			Station.plate(home, SIGNS[id], Vector3(0, 3.95, 3.22), 0.0062)
			paths.append(Transform3D(Basis.IDENTITY.scaled(Vector3(6.6, 1, 1)), Vector3(at.x, UP + 0.03, -45.8)))
			continue
		var gate := at.x + (2.0 if id == "casa" else -1.9)
		paths.append(Transform3D(Basis.IDENTITY, Vector3(gate, UP + 0.03, -45.8)))
		walls.append(Transform3D(Basis.IDENTITY, Vector3(gate - 3.2, UP, -45.0)))
		walls.append(Transform3D(Basis(Vector3.UP, PI), Vector3(gate + 3.2, UP, -45.0)))
	Models.many(self, "mureta", walls)
	Shape.many(self, Shape.box(Vector3(1.3, 0.1, 4.4)), Shape.mat(Color("c9bfa9"), "lajotas", 0.5), paths)


func _process(delta: float) -> void:
	visible = player.position.y > -12.0
	if not visible:
		return
	for c in _cars:
		var n: Node3D = c.node
		n.position.x = wrapf(n.position.x + LANES[c.z] * c.speed * delta, -FAR, FAR)
	for f in _folk:
		var n: Node3D = f.node
		n.position.x = wrapf(n.position.x + f.way * f.pace * delta, -45.0, 45.0)
		var phase: float = n.position.x * f.way * 1.08
		Avatar.stride(f.legs, phase, 0.8)
		for i in 2:
			f.arms[i].rotation = Vector3(-0.45 * sin(phase * PI + PI * i), 0, 0.12 * (i * 2 - 1))
