extends Node
## Conquistas de quem joga neste computador. Ficam fora do jogo salvo e valem também na sala de um amigo.

signal earned(id: String)

var path := "user://conquistas.cfg"   # os testes trocam
var counts := {}
var done := {}

var _dirty := false
var _wait := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	load_file()


func load_file() -> void:
	counts = {}
	done = {}
	var c := ConfigFile.new()
	c.load(path)   # sem arquivo, começa do zero
	for id: String in FeatList.TODAS:
		var key: String = FeatList.TODAS[id].conta
		var v: Variant = c.get_value("contagem", key, 0.0)
		counts[key] = maxf(v, 0.0) if (v is float or v is int) and is_finite(v) else 0.0
		if c.get_value("feitas", id, false) == true:
			done[id] = true
	var best: Variant = c.get_value("contagem", "corrida_kg", 0.0)   # recorde da corrida, que não dá conquista
	counts.corrida_kg = maxf(best, 0.0) if (best is float or best is int) and is_finite(best) else 0.0


func save_file() -> void:
	_dirty = false
	var c := ConfigFile.new()
	for k: String in counts:
		c.set_value("contagem", k, counts[k])
	for id: String in done:
		c.set_value("feitas", id, true)
	var error := c.save(path)
	if error != OK:
		push_error("Não deu para salvar as conquistas: %s" % error_string(error))


func add(key: String, amount := 1.0) -> void:
	reach(key, counts.get(key, 0.0) + amount)


## Leva a contagem até `value`, se for mais do que já tinha.
func reach(key: String, value: float) -> void:
	if value <= counts.get(key, 0.0):
		return
	counts[key] = value
	_dirty = true
	for id: String in FeatList.TODAS:
		var f: Dictionary = FeatList.TODAS[id]
		if f.conta == key and value >= f.meta and not done.has(id):
			done[id] = true
			save_file()
			earned.emit(id)


func _process(delta: float) -> void:
	_wait -= delta
	if _dirty and _wait <= 0.0:
		_wait = 10.0
		save_file()
