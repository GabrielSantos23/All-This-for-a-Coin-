class_name Doll
extends Node3D
## Boneco de pano: as peças do avatar viram corpos soltos, presos por juntas, até ele levantar.

## Peça do modelo: [tamanho da colisão, centro dela a partir do eixo, massa].
const PARTS := {
	"cabeca": [Vector3(0.44, 0.5, 0.42), Vector3(0, 0.27, 0), 3.0],
	"ombro_e": [Vector3(0.16, 0.62, 0.16), Vector3(0, -0.32, 0), 1.5], "ombro_d": [Vector3(0.16, 0.62, 0.16), Vector3(0, -0.32, 0), 1.5],
	"perna_e": [Vector3(0.2, 0.6, 0.24), Vector3(0, -0.33, 0.02), 3.0], "perna_d": [Vector3(0.2, 0.6, 0.24), Vector3(0, -0.33, 0.02), 3.0],
}

var goal := Vector3.ZERO     # onde a pessoa está de verdade: o tronco é puxado para lá
var trunk: RigidBody3D


static func make(parent: Node3D, body: Node3D, push: Vector3) -> Doll:
	var d := Doll.new()
	parent.add_child(d)
	d.global_transform = body.global_transform
	d.goal = d.global_position
	var copy := body.duplicate() as Node3D
	d.add_child(copy)
	copy.transform = Transform3D.IDENTITY
	copy.show()
	var pieces := {}
	for id: String in PARTS:
		pieces[id] = copy.find_child(id + "*", true, false)
	d.trunk = d._loose(copy, Vector3(0.5, 0.72, 0.42), Vector3(0, 1.0, 0), 8.0)
	for id: String in PARTS:
		var n: Node3D = pieces[id]
		var size: Array = PARTS[id]
		var limb := d._loose(n, size[0], size[1], size[2])
		var joint := ConeTwistJoint3D.new()
		joint.swing_span = 0.6 if id == "cabeca" else 1.3
		joint.twist_span = 0.4
		d.add_child(joint)
		joint.global_position = limb.global_position
		joint.global_basis = limb.global_basis * Basis(Vector3.FORWARD, PI / 2.0)   # o eixo do cone aponta para o membro
		joint.node_a = joint.get_path_to(d.trunk)
		joint.node_b = joint.get_path_to(limb)
		limb.linear_velocity = push
		limb.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-3, 3), randf_range(-6, 6))
	d.trunk.linear_velocity = push * 1.2
	d.trunk.angular_velocity = Vector3.UP.cross(push) * 1.4
	return d


## Tira a peça da árvore do modelo e a põe num corpo próprio, com o eixo no mesmo lugar.
func _loose(n: Node3D, size: Vector3, middle: Vector3, kilos: float) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.mass = kilos
	b.collision_layer = 2      # bate no terreno, não nas pessoas nem nas outras peças
	b.collision_mask = 1
	b.angular_damp = 1.5
	b.can_sleep = false
	add_child(b)
	b.global_transform = Transform3D(n.global_basis.orthonormalized(), n.global_position)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.position = middle
	b.add_child(cs)
	n.reparent(b)
	return b


func _physics_process(_delta: float) -> void:
	var way := goal - trunk.to_global(Vector3(0, 1.0, 0))
	if way.length() > 5.0:   # a física o prendeu longe: solta mais perto
		for c in get_children():
			if c is RigidBody3D:
				c.global_position += way
	trunk.apply_central_force(Vector3(way.x, 0, way.z) * 60.0)
