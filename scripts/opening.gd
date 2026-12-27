class_name Opening
extends Camera3D
## Tela inicial: o quintal visto de cima, com o buraco salvo, na hora do dia em que parou, e a rua passando. O jogo fica parado.

const AT := Vector3(-5.6, 4.9, 11.2)
const LOOK := Vector3(-3.9, 0.9, -3.0)

var player: Player
var awake: Array[Node] = []   # o que continua se mexendo com o jogo parado
var _t := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n in awake:
		n.process_mode = PROCESS_MODE_ALWAYS
	fov = 58.0
	near = 0.05
	far = 220.0
	look_at_from_position(AT, LOOK)
	player.hands.hide()
	make_current()


func _process(delta: float) -> void:
	Sfx.breathe(0.0, 0.0)
	if Game.shake:   # quem desligou o tremor não quer a câmera balançando
		_t += delta
		look_at_from_position(AT + Vector3(sin(_t * 0.17) * 0.9, sin(_t * 0.11) * 0.3, 0.0), LOOK)


func finish() -> void:
	for n in awake:
		n.process_mode = PROCESS_MODE_INHERIT
	player.hands.show()
	player.camera.make_current()
	queue_free()
