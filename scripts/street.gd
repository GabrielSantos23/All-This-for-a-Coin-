class_name Street
extends Node3D
## A rua atrás da cerca, num barranco: casas, postes, carros que passam e gente na calçada. Só enfeite.

const UP := 2.7              # altura do barranco: abaixo disso a cerca esconderia tudo
const FAR := 66.0            # onde os carros somem e voltam do outro lado
const LANES := {-37.2: 1.0, -40.4: -1.0}   # z da faixa -> sentido em x
const COLORS := [Color("e8473a"), Color("2f7fc4"), Color("ffc02e"), Color("f7f0e0"), Color("3fb56c"), Color("9a5be0")]

var player: Player
var _cars: Array[Dictionary] = []
var _folk: Array[Dictionary] = []


func _ready() -> void:
	var grass := Shape.mat(Color(0.4, 0.7, 0.3))
	Shape.add(self, Shape.box(Vector3(150, UP, 30)), grass, Vector3(0, UP / 2.0, -48.6))
	var slope := PrismMesh.new()
	slope.left_to_right = 1.0
	slope.size = Vector3(7.0, UP, 150)
	Shape.add(self, slope, grass, Vector3(0, UP / 2.0, -30.1), Vector3(0, PI / 2.0, 0))
	Shape.add(self, Shape.box(Vector3(150, 0.1, 7.0)), Shape.mat(Color("5b5a68")), Vector3(0, UP + 0.02, -38.8))
	for z: float in [-34.6, -43.0]:
		Shape.add(self, Shape.box(Vector3(150, 0.24, 1.4)), Shape.mat(Color("cfc6b4")), Vector3(0, UP + 0.06, z))
	var dashes: Array[Transform3D] = []
	for i in 38:
		dashes.append(Transform3D(Basis.IDENTITY, Vector3(-74.0 + i * 4.0, UP + 0.09, -38.8)))
	Shape.many(self, Shape.box(Vector3(2.0, 0.03, 0.22)), Shape.mat(Color("ffe08a")), dashes)
	var posts: Array[Transform3D] = []
	for i in 9:
		posts.append(Transform3D(Basis.IDENTITY, Vector3(-64.0 + i * 16.0, UP + 0.1, -43.4)))
	Models.many(self, "poste", posts)
	for i in 9:
		var home := Models.put(self, "sobrado" if i % 3 != 1 else "casa", Vector3(-56.0 + i * 14.0, UP, -50.5 - (i % 2) * 2.0), 0.0, 1.0 + 0.12 * (i % 3))
		Models.dye(home, [Color("f2a65a"), Color("8fd0c4"), Color("f4d35e"), Color("e88aa0")][i % 4])
	for x: float in [-70.0, -63.0, -49.0, -21.0, 7.0, 35.0, 63.0, 70.0]:
		Models.put(self, "arvore", Vector3(x, UP, -46.6 if absf(x) < 60.0 else -35.0 - absf(x) * 0.02), x, 1.5 if absf(x) < 60.0 else 2.4)
	for i in 7:
		var z: float = LANES.keys()[i % 2]
		var bus := i == 3
		var car := Models.put(self, "onibus" if bus else "carro", Vector3(-FAR + i * 19.0, UP + 0.07, z), PI / 2.0 * LANES[z])
		Models.dye(car, COLORS[i % COLORS.size()])
		_cars.append({"node": car, "z": z, "speed": 8.5 if i % 2 == 0 else 10.0})
	for i in 4:
		var who := Avatar.dress({"cor": (i * 2 + 1) % Avatar.CORES.size(), "chapeu": i % Avatar.CHAPEUS.size()})
		who.position = Vector3(-30.0 + i * 17.0, UP + 0.18, -34.6)
		who.rotation.y = PI / 2.0 * (1 if i % 2 == 0 else -1)
		add_child(who)
		_folk.append({"node": who, "legs": [who.find_child("perna_e*", true, false), who.find_child("perna_d*", true, false)], "way": 1.0 if i % 2 == 0 else -1.0, "pace": 1.2 + i * 0.15})
	Models.shadeless(self)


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
		var step := sin(n.position.x * 3.4) * 0.6
		f.legs[0].rotation.x = step
		f.legs[1].rotation.x = -step
