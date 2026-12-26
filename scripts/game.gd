extends Node
## Estado do jogador: dinheiro, mochila, ferramentas, melhorias e o jogo salvo.

signal changed
signal bought(id: String)
signal sold(value: float, kg: float)
@warning_ignore("unused_signal")   # emitido pela bancada
signal shop_opened

const SAVE_VERSION := 1

var money := 0.0
var bag := {}                # material -> kg
var trinkets := {}           # tralha -> quantidade
var owned := {}              # id da melhoria -> true
var tool := "colher"
var shake := true
var coin_step := 0
var layer := 0               # camada mais funda já visitada
var sold_kg := 0.0
var found := {}              # descoberta (0 a 5) -> true
var heard := {}              # fala do vizinho -> já dita
var played := 0.0            # segundos de jogo

var save_path := "user://buraco.save"   # os testes trocam, para não tocar no jogo salvo
var world: Callable                     # devolve o estado do buraco para salvar

var _stats := {}
var _saving := -1


func _ready() -> void:
	get_tree().auto_accept_quit = false


func _process(delta: float) -> void:
	played += delta


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit()


func reset() -> void:
	money = 0.0
	bag = {}
	trinkets = {}
	owned = {}
	tool = "colher"
	coin_step = 0
	layer = 0
	sold_kg = 0.0
	found = {}
	heard = {}
	played = 0.0
	refresh()


## Chame depois de mexer em `owned` direto.
func refresh() -> void:
	_stats = {}
	changed.emit()


## Salva, para os sons e espera a thread de áudio soltá-los, senão o Godot acusa vazamento.
func quit() -> void:
	save()
	wait_save()
	get_tree().paused = true
	Sfx.stop_all()
	for i in 3:
		await get_tree().process_frame
		OS.delay_msec(40)
	get_tree().quit()


## Produto dos efeitos comprados sobre um atributo.
func mult(stat: String) -> float:
	if not _stats.has(stat):
		var total := 1.0
		for id: String in owned:
			total *= Balance.MELHORIAS[id].get("efeitos", {}).get(stat, 1.0)
		_stats[stat] = total
	return _stats[stat]


func capacity() -> float:
	var best := Balance.MOCHILA
	for id: String in owned:
		best = maxf(best, Balance.MELHORIAS[id].get("mochila", 0.0))
	return best


func weight(what: Dictionary) -> float:
	var kg := 0.0
	for k: String in what:
		kg += what[k]
	return kg


func load_kg() -> float:
	return weight(bag)


func room() -> float:
	return maxf(capacity() - load_kg(), 0.0)


func is_full() -> bool:
	return room() < 0.5


func load_value() -> float:
	return value_of(bag, trinkets)


func value_of(dirt: Dictionary, junk: Dictionary) -> float:
	var v := 0.0
	for k: String in dirt:
		v += dirt[k] * Balance.MATERIAIS[k].preco
	for k: String in junk:
		v += junk[k] * trinket_price(k)
	return v * mult("preco")


func trinket_price(kind: String) -> float:
	return Balance.TRALHAS[kind].preco * mult("tralha")


func collect(got: Dictionary) -> void:
	for k: String in got:
		bag[k] = bag.get(k, 0.0) + got[k]
	changed.emit()


func add_trinket(kind: String) -> void:
	trinkets[kind] = trinkets.get(kind, 0) + 1
	changed.emit()


func lose(part: float) -> void:
	for k: String in bag:
		bag[k] *= 1.0 - part
	changed.emit()


func sell() -> bool:
	var value := load_value()
	if value <= 0.0:
		return false
	var kg := load_kg()
	sell_cargo(take_load())
	sold.emit(value, kg)
	return true


## Esvazia a mochila e devolve o que havia nela.
func take_load() -> Dictionary:
	var cargo := {"mochila": bag, "tralhas": trinkets}
	bag = {}
	trinkets = {}
	changed.emit()
	return cargo


func sell_cargo(cargo: Dictionary) -> void:
	money += value_of(cargo.mochila, cargo.tralhas)
	sold_kg += weight(cargo.mochila)
	changed.emit()


## "" se dá para comprar; senão, "tem", "requer" ou "caro".
func why_not(id: String) -> String:
	var m: Dictionary = Balance.MELHORIAS[id]
	if owned.has(id):
		return "tem"
	if m.has("requer") and not owned.has(m.requer):
		return "requer"
	return "caro" if money < m.custo else ""


## A melhoria mais barata ao alcance; "" quando acabou.
func next_offer() -> String:
	var best := ""
	for id: String in Balance.MELHORIAS:
		if why_not(id) in ["", "caro"] and (best == "" or Balance.MELHORIAS[id].custo < Balance.MELHORIAS[best].custo):
			best = id
	return best


func buy(id: String) -> bool:
	if why_not(id) != "":
		return false
	money -= Balance.MELHORIAS[id].custo
	owned[id] = true
	if Balance.FERRAMENTAS.has(id):
		tool = id
	bought.emit(id)
	refresh()
	save()
	return true


func pick_tool(id: String) -> void:
	if id != tool and (id == "colher" or owned.has(id)):
		tool = id
		changed.emit()


## Copia o estado e grava em outra thread, para não travar o jogo.
func save() -> void:
	if not world.is_valid():
		return
	wait_save()
	var data := {"versao": SAVE_VERSION, "dinheiro": money, "mochila": bag.duplicate(), "tralhas": trinkets.duplicate(), "melhorias": owned.keys(),
		"ferramenta": tool, "tremor": shake, "moeda": coin_step, "camada": layer, "vendido": sold_kg, "tempo": played, "descobertas": found.keys(), "ouvidas": heard.keys()}
	var now: Dictionary = world.call()
	# O que ainda está voando até o jogador já conta.
	for kind: String in now.voando:
		data.tralhas[kind] = data.tralhas.get(kind, 0) + 1
	now.erase("voando")
	data.mundo = now
	_saving = WorkerThreadPool.add_task(_write.bind(data, save_path))


func wait_save() -> void:
	if _saving >= 0:
		WorkerThreadPool.wait_for_task_completion(_saving)
		_saving = -1


static func _write(data: Dictionary, path: String) -> void:
	data.mundo.terreno = Terrain.pack(data.mundo.terreno)
	# Escreve ao lado e troca no fim: uma queda no meio não estraga o jogo salvo.
	var f := FileAccess.open_compressed(path + ".tmp", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		push_error("Não deu para salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_var(data)
	var error := f.get_error()
	f.close()
	if error != OK:   # disco cheio, por exemplo: fica o jogo salvo anterior
		push_error("Não deu para salvar: %s" % error_string(error))
		return
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)


## Restaura o jogador e devolve o estado do buraco; vazio se não há jogo salvo.
func load_save() -> Dictionary:
	wait_save()
	reset()
	for path: String in [save_path, save_path + ".bak"]:
		var data := _read(path)
		if data.is_empty():
			continue
		money = data.dinheiro
		for k: String in data.mochila:
			if Balance.MATERIAIS.has(k):
				bag[k] = data.mochila[k]
		for k: String in data.tralhas:
			if Balance.TRALHAS.has(k):
				trinkets[k] = data.tralhas[k]
		for id: String in data.melhorias:
			if Balance.MELHORIAS.has(id):
				owned[id] = true
		if data.ferramenta == "colher" or owned.has(data.ferramenta):
			tool = data.ferramenta
		shake = data.tremor
		coin_step = clampi(data.moeda, 0, Balance.MOEDA.size() - 1)
		layer = data.camada
		sold_kg = data.vendido
		played = data.tempo
		for i: int in data.get("descobertas", []):   # jogos salvos até a etapa 3 não têm
			found[i] = true
		for i: int in data.get("ouvidas", []):
			heard[i] = true
		refresh()
		return data.mundo
	return {}


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null or f.get_length() == 0:
		return {}
	var data: Variant = f.get_var()
	if data is Dictionary and data.get("versao") == SAVE_VERSION and data.has_all(["dinheiro", "mochila", "tralhas", "melhorias", "ferramenta", "tremor", "moeda", "camada", "vendido", "tempo", "mundo"]):
		return data
	return {}


func erase_save() -> void:
	wait_save()
	for path: String in [save_path, save_path + ".bak", save_path + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


## "1.234,50" nos valores pequenos, sem centavos a partir de mil.
func reais(v: float) -> String:
	if v >= 1000.0:
		return "R$ " + milhar(v)
	return "R$ " + ("%.2f" % v).replace(".", ",")


func milhar(v: float) -> String:
	var s := str(int(v))
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, ".")
	return s


func metros(v: float) -> String:
	return ("%.1f m" % v).replace(".", ",")
