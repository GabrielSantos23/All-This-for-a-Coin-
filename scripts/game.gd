extends Node
## Estado do jogador: dinheiro, mochila, ferramentas e melhorias.

signal changed
signal bought(id: String)
signal sold(value: float, kg: float)

var money := 0.0
var bag := {}                # material -> kg
var trinkets := {}           # tralha -> quantidade
var owned := {}              # id da melhoria -> true
var tool := "colher"
var shake := true
var coin_step := 0
var sold_kg := 0.0


func _ready() -> void:
	get_tree().auto_accept_quit = false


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
	sold_kg = 0.0
	changed.emit()


## Para os sons e espera a thread de áudio soltá-los, senão o Godot acusa vazamento.
func quit() -> void:
	get_tree().paused = true
	Sfx.stop_all()
	for i in 3:
		await get_tree().process_frame
		OS.delay_msec(40)
	get_tree().quit()


func capacity() -> float:
	var best := Balance.MOCHILA
	for m: Dictionary in Balance.MELHORIAS:
		if owned.has(m.id):
			best = maxf(best, m.get("mochila", 0.0))
	return best


func load_kg() -> float:
	var kg := 0.0
	for k: String in bag:
		kg += bag[k]
	return kg


func room() -> float:
	return maxf(capacity() - load_kg(), 0.0)


func is_full() -> bool:
	return room() < 0.5


func load_value() -> float:
	var v := 0.0
	for k: String in bag:
		v += bag[k] * Balance.MATERIAIS[k].preco
	for k: String in trinkets:
		v += trinkets[k] * Balance.TRALHAS[k].preco
	return v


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
	money += value
	sold_kg += kg
	bag = {}
	trinkets = {}
	sold.emit(value, kg)
	changed.emit()
	return true


## Próxima compra da bancada; vazio quando acabou.
func next_offer() -> Dictionary:
	for m: Dictionary in Balance.MELHORIAS:
		if not owned.has(m.id):
			return m
	return {}


func buy() -> bool:
	var offer := next_offer()
	if offer.is_empty() or money < offer.custo:
		return false
	money -= offer.custo
	owned[offer.id] = true
	if Balance.FERRAMENTAS.has(offer.id):
		tool = offer.id
	bought.emit(offer.id)
	changed.emit()
	return true


func pick_tool(id: String) -> void:
	if id != tool and (id == "colher" or owned.has(id)):
		tool = id
		changed.emit()


func reais(v: float) -> String:
	return "R$ " + ("%.2f" % v).replace(".", ",")


func metros(v: float) -> String:
	return ("%.1f m" % v).replace(".", ",")
