extends SceneTree
## Mede o custo de cavar e confere a malha. Uso: godot --headless --path . --script res://tests/medir.gd

var _t: Terrain


func _initialize() -> void:
	var t0 := Time.get_ticks_usec()
	_t = Terrain.new()
	print("gerar a grade: %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	assert(hash(_t.density) == 1381960314 and hash(_t.kinds) == 1030437935, "o mundo mudou: os jogos salvos guardam só a diferença e abririam errados")
	root.add_child(_t)
	_run.call_deferred()


func _run() -> void:
	_check_mesh(Vector3i(1, 0, 1))
	_t.stats = {"build_ms": [], "apply_ms": [], "wait_ms": []}
	var dig_ms := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for i in 260:   # um poço largo descendo até uns 12 m
		var y := -i * 0.05
		for k in 2:
			var p := Vector3(rng.randf_range(-2.0, 2.0), y, rng.randf_range(-2.0, 2.0))
			var t := Time.get_ticks_usec()
			_t.dig(p, 1.5, 1.0)
			dig_ms.append((Time.get_ticks_usec() - t) / 1000.0)
		_t.flush()
	for name: String in _t.stats:
		_report(name, _t.stats[name])
	_report("cavar", dig_ms)
	for y in 3:
		_check_mesh(Vector3i(1, y, 1))
		_check_mesh(Vector3i(2, y, 2))
	# Conservação: a massa que sai é a que some da grade.
	var before := 0
	for d in _t.density: before += d
	var got := _t.dig(Vector3(5, -0.4, 5), 1.0, 0.4)
	var after := 0
	for d in _t.density: after += d
	assert(absf((before - after) / 255.0 * Terrain.CELL_LITERS * 1000.0 - got.terra) < 0.01)
	assert(_t.dig(Vector3(20, -5, 0), 1.0, 1.0).is_empty(), "cavou fora do buraco")
	assert(_t.dig(Vector3(5, -25, 5), 1.0, 2.0, INF, 1).is_empty() and _t.blocked >= 2, "pá cavou pedra")
	assert(not _t.dig(Vector3(5, -25, 5), 1.0, 2.0, INF, 2).is_empty(), "picareta não cavou pedra")
	var some := _t.dig(Vector3(-5, -5, -5), 1.5, 9.0, 300.0)
	assert(absf(some.values().reduce(func(a: float, b: float) -> float: return a + b) - 300.0) < 0.01, "passou do limite da mochila")
	var unique := {}
	for i in _t._cells: unique[i] = true
	assert(unique.size() == _t._cells.size() and _t.is_solid_at_start(Vector3(0, -2, 0)), "o terreno original foi alterado")
	print("OK terreno")
	_t.free()
	root.get_node("Sfx").stop_all()   # sair com a próxima música ainda abrindo derruba o Godot; o jogo faz isto em Game.quit()
	quit()


func _report(name: String, list: Array) -> void:
	list.sort()
	var sum := 0.0
	for v: float in list: sum += v
	print("%-9s média %.2f ms | pior 1%% %.2f ms | máx %.2f ms (%d)" % [name, sum / list.size(), list[int(list.size() * 0.99)], list[-1], list.size()])


## Toda face deve apontar para o ar.
func _check_mesh(block: Vector3i) -> void:
	var r := Mesher.build(_t.density, block, Terrain.NY)
	var wrong := 0
	for i in range(0, r.faces.size(), 3):
		var a: Vector3 = r.faces[i]
		var n: Vector3 = (r.faces[i + 2] - a).cross(r.faces[i + 1] - a).normalized()
		var c: Vector3 = (a + r.faces[i + 1] + r.faces[i + 2]) / 3.0
		if n.length() > 0.5 and _t.sample(c + n * 0.2) > _t.sample(c - n * 0.2):
			wrong += 1
	assert(wrong <= 3, "bloco %s: %d de %d faces viradas" % [block, wrong, r.faces.size() / 3])
