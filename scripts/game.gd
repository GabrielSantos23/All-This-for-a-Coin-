extends Node
## Estado do jogador: dinheiro, mochila, ferramentas, melhorias e o jogo salvo.

signal changed
signal bought(id: String)
signal sold(value: float, kg: float)
@warning_ignore("unused_signal")   # emitido pela bancada
signal shop_opened
@warning_ignore("unused_signal")   # emitido pela banca
signal stall_opened

const MOST_KG := 20000000.0   # de um material numa carga recebida; mais que a maior mochila
const SAVE_VERSION := 2      # 2: o buraco passou de 120 para 200 m

var money := 0.0
var bag := {}                # material -> kg
var trinkets := {}           # tralha -> quantidade
var owned := {}              # id da melhoria -> true
var tool := "colher"
var ended := false           # a moeda passou pela porta gigante
var coin_step := 0
var layer := 0               # camada mais funda já visitada
var sold_kg := 0.0
var found := {}              # descoberta (0 a 5) -> true
var chests := {}             # baú -> já aberto
var cleared := {}            # objeto do buraco (Decor) -> já guardado
var record := 0.0            # última marca de profundidade premiada
var fuel := 0.0              # litros na mochila a jato
var fury := 0.0              # s de cavar em dobro, prêmio de baú
var items := {}              # da loja: id de Balance.USOS -> quantos
var title := true            # a próxima partida abre na tela inicial
var busy := false            # há um menu na frente: os controles esperam
var heard := {}              # fala do vizinho -> já dita
var played := 0.0            # segundos de jogo
var orders: Array = [{}, {}, {}]   # mural: {quem, item, qtd, feito, paga, ate, aceita}
var kept := {}               # tralha -> já tem uma na estante de casa
var legacy := {}             # bônus de Balance.HERANCA -> quantas vezes: um por buraco tapado
var dug_kg := 0.0            # cavado desde que o jogo abriu, para a corrida

## Ajustes de quem joga: ficam fora do jogo salvo e sobrevivem a "Começar de novo".
var volume := 0.8
var music := 0.5             # só o radinho
var tune := 0.5              # música de fundo
var tune_on := true
var tune_mine := false         # só as da pasta de quem joga
var mouse := 1.0             # multiplica a sensibilidade
var fov := 80.0
var shake := true
var nick := ""               # como os amigos veem você
var shirt := 0
var hat := 0
var pants := 0
var beard := 1
var glasses := 0
var video := Graphics.PADRAO.duplicate()
var config_path := "user://ajustes.cfg"

var save_path := "user://buraco.save"   # os testes trocam, para não tocar no jogo salvo
var world: Callable                     # devolve o estado do buraco para salvar

var _stats := {}
var _saving := -1


func _ready() -> void:
	get_tree().auto_accept_quit = false
	load_config()
	Graphics.apply.call_deferred(get_tree(), video)


func load_config() -> void:
	var c := ConfigFile.new()
	c.load(config_path)   # sem arquivo, valem os padrões
	volume = _between(c, "volume", 0.8, 0.0, 1.0)
	music = _between(c, "musica", 0.5, 0.0, 1.0)
	tune = _between(c, "fundo", 0.5, 0.0, 1.0)
	tune_on = c.get_value("ajustes", "fundo_ligado", true) == true
	tune_mine = c.get_value("ajustes", "so_minhas", false) == true
	mouse = _between(c, "mouse", 1.0, 0.2, 3.0)
	fov = _between(c, "fov", 80.0, 70.0, 100.0)
	shake = c.get_value("ajustes", "tremor", true) == true
	nick = clean_nick(str(c.get_value("ajustes", "nome", "")))
	shirt = int(_between(c, "camisa", 0, 0, Avatar.CORES.size() - 1))
	hat = int(_between(c, "chapeu", 0, 0, Avatar.CHAPEUS.size() - 1))
	pants = int(_between(c, "macacao", 0, 0, Avatar.MACACOES.size() - 1))
	beard = int(_between(c, "barba", {0: 1, 2: 2}.get(hat, 0), 0, Avatar.BARBAS.size() - 1))   # até a 1.4.0 a barba vinha no chapéu
	glasses = int(_between(c, "oculos", 0, 0, Avatar.OCULOS.size() - 1))
	var raw := {}
	for k: String in Graphics.PADRAO:
		if c.has_section_key("video", k):   # sem valor, clean() decide
			raw[k] = c.get_value("video", k)
	video = Graphics.clean(raw)
	AudioServer.set_bus_volume_linear(0, volume)
	if AudioServer.get_bus_index("Musica") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Musica")
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Musica"), music)


func _between(c: ConfigFile, key: String, normal: float, low: float, high: float) -> float:
	var v: Variant = c.get_value("ajustes", key, normal)
	return clampf(v, low, high) if (v is float or v is int) and is_finite(v) else normal


func save_config() -> void:
	var c := ConfigFile.new()
	for k: Array in [["volume", volume], ["musica", music], ["fundo", tune], ["fundo_ligado", tune_on], ["so_minhas", tune_mine], ["mouse", mouse], ["fov", fov], ["tremor", shake], ["nome", nick], ["camisa", shirt], ["chapeu", hat], ["macacao", pants], ["barba", beard], ["oculos", glasses]]:
		c.set_value("ajustes", k[0], k[1])
	for k: String in video:
		c.set_value("video", k, video[k])
	var error := c.save(config_path)
	if error != OK:
		push_error("Não deu para salvar os ajustes: %s" % error_string(error))


## Nome curto e sem quebra de linha: ele vai para a tela dos outros.
func clean_nick(raw: String) -> String:
	return raw.strip_edges().strip_escapes().left(14)


func _process(delta: float) -> void:
	played += delta
	fury = maxf(fury - delta, 0.0)


## Abre ou fecha um menu. Sozinho, o jogo para; com amigos ou sem `freeze`, só os seus controles param.
func halt(on: bool, freeze := true) -> void:
	busy = on
	get_tree().paused = on and freeze and not Net.on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED


func playing() -> bool:
	return not busy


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
	ended = false
	layer = 0
	sold_kg = 0.0
	found = {}
	chests = {}
	cleared = {}
	record = 0.0
	fuel = 0.0
	fury = 0.0
	items = {}
	heard = {}
	played = 0.0
	orders = [{}, {}, {}]
	kept = {}
	legacy = {}
	refresh()


## Chame depois de mexer em `owned` direto.
func refresh() -> void:
	_stats = {}
	changed.emit()


## Salva, para os sons e espera a thread de áudio soltá-los, senão o Godot acusa vazamento.
func quit() -> void:
	save()
	save_config()
	Feats.save_file()
	Net.close()
	wait_save()
	get_tree().paused = true
	Sfx.stop_all()
	for i in 3:
		await get_tree().process_frame
		OS.delay_msec(40)
	Updater.swap()
	get_tree().quit()


## Produto dos efeitos comprados sobre um atributo.
func mult(stat: String) -> float:
	if not _stats.has(stat):
		var total := 1.0
		for id: String in owned:
			total *= Balance.MELHORIAS[id].get("efeitos", {}).get(stat, 1.0)
		if legacy.has(stat):
			total *= pow(Balance.HERANCA[stat].vezes, legacy[stat])
		_stats[stat] = total
	return _stats[stat]


func capacity() -> float:
	return best("mochila", Balance.MOCHILA) * mult("mochila")


## Qual buraco é este: 1 na primeira vez, mais um a cada vez que se tapa.
func hole() -> int:
	return 1 + legacy.values().reduce(func(a: int, b: int) -> int: return a + b, 0)


## O maior valor de `field` entre as melhorias compradas.
func best(field: String, base: float) -> float:
	for id: String in owned:
		base = maxf(base, Balance.MELHORIAS[id].get(field, 0.0))
	return base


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


func tank() -> float:
	return best("tanque", Balance.JATO.tanque)


func collect(got: Dictionary) -> void:
	dug_kg += weight(got)
	Feats.add("kg", weight(got))
	if Net.on and Net.people.size() > 1:
		Feats.add("kg_turma", weight(got))
	for k: String in got:
		bag[k] = bag.get(k, 0.0) + got[k]
	changed.emit()


## Carga que já foi cavada volta para a mochila, sem contar de novo nas conquistas.
func pocket(cargo: Dictionary) -> void:
	for k: String in cargo.get("mochila", {}):
		bag[k] = bag.get(k, 0.0) + cargo.mochila[k]
	for k: String in cargo.get("tralhas", {}):
		trinkets[k] = trinkets.get(k, 0) + cargo.tralhas[k]
	changed.emit()


func add_trinket(kind: String) -> void:
	Feats.add("tralha")
	if Balance.TRALHAS[kind].has("litros"):   # galão: vai direto para o tanque
		fuel = minf(fuel + Balance.TRALHAS[kind].litros, tank())
		changed.emit()
		return
	trinkets[kind] = trinkets.get(kind, 0) + 1
	changed.emit()


func lose(part: float) -> void:
	for k: String in bag:
		bag[k] *= 1.0 - part
	changed.emit()


func sell() -> bool:
	var value := sale_value()
	if value <= 0.0:
		return false
	Feats.add("venda", value)
	var cargo := take_sale()
	sell_cargo(cargo)
	sold.emit(value, weight(cargo.mochila))
	return true


## Esvazia a mochila e devolve o que havia nela.
func take_load() -> Dictionary:
	var cargo := {"mochila": bag, "tralhas": trinkets}
	bag = {}
	trinkets = {}
	changed.emit()
	return cargo


## Como take_load, mas ficam com você o que uma encomenda aceita ainda pede e o que passar de `most` kg.
func take_sale(most := INF) -> Dictionary:
	var parts := _sort_load(most)
	bag = parts[1].mochila
	trinkets = parts[1].tralhas
	changed.emit()
	return parts[0]


func sale_value(most := INF) -> float:
	var cargo: Dictionary = _sort_load(most)[0]
	return value_of(cargo.mochila, cargo.tralhas)


## [o que se vende, até `most` kg; o que fica com você].
func _sort_load(most := INF) -> Array:
	var sale := {"mochila": bag.duplicate(), "tralhas": trinkets.duplicate()}
	var stay := {"mochila": {}, "tralhas": {}}
	for o: Dictionary in orders:
		if not o.get("aceita", false):
			continue
		var part := "tralhas" if Balance.TRALHAS.has(o.item) else "mochila"
		var n: float = minf(sale[part].get(o.item, 0), o.qtd - o.feito)
		if n <= 0.0:
			continue
		sale[part][o.item] -= n
		if sale[part][o.item] <= 0.0:
			sale[part].erase(o.item)
		stay[part][o.item] = stay[part].get(o.item, 0) + (int(n) if part == "tralhas" else n)
	var part := most / maxf(weight(sale.mochila), 0.01)
	if part < 1.0:   # um pouco de cada material
		for k: String in sale.mochila:
			stay.mochila[k] = stay.mochila.get(k, 0.0) + sale.mochila[k] * (1.0 - part)
			sale.mochila[k] *= part
	return [sale, stay]


## Tira da mochila até `most` disto e devolve quanto saiu.
func hand_over(item: String, most: int) -> int:
	var from := trinkets if Balance.TRALHAS.has(item) else bag
	var n := mini(int(from.get(item, 0)), most)
	if n > 0:
		from[item] -= n
		if from[item] <= 0:
			from.erase(item)
		changed.emit()
	return n


## Entra (ou sai) dinheiro. Na sala de um amigo, o caixa é dele.
func earn(value: float) -> void:
	if Net.guest:
		Net.earn.rpc_id(1, value)
	money = maxf(money + value, 0.0)
	changed.emit()


## `part` é quanto sobra do preço depois do frete.
func sell_cargo(cargo: Dictionary, part := 1.0) -> void:
	if Net.guest:
		Net.sell.rpc_id(1, cargo)
		return
	money += value_of(cargo.mochila, cargo.tralhas) * part
	sold_kg += weight(cargo.mochila)
	changed.emit()


## "" se dá para comprar; senão, "tem", "requer" ou "caro".
func why_not(id: String) -> String:
	var m: Dictionary = Balance.MELHORIAS[id]
	if owned.has(id):
		return "tem"
	if m.has("requer") and not owned.has(m.requer):
		return "requer"
	return "caro" if money < price(id) else ""


## Quanto a sala encarece as melhorias: 0,5 com duas pessoas, 2 com cinco.
func surcharge() -> float:
	return Balance.POR_PESSOA * maxi(Net.people.size() - 1, 0)


## Preço de agora. Os enfeites da banca não mudam.
func price(id: String) -> float:
	var info: Dictionary = Balance.MELHORIAS[id]
	return info.custo * (1.0 if Balance.is_decor(id) else 1.0 + surcharge())


func surcharge_text() -> String:
	return "%d pessoas na sala: melhorias %d%% mais caras" % [Net.people.size(), roundi(surcharge() * 100.0)] if surcharge() > 0.0 else ""


func spent() -> float:
	var total := 0.0
	for id: String in owned:
		total += Balance.MELHORIAS[id].custo
	return total


## Leva um item da banca. "" se deu certo; senão, "caro" ou "cheio".
func buy_item(id: String) -> String:
	var info: Dictionary = Balance.USOS[id]
	if items.get(id, 0) >= info.leva:
		return "cheio"
	if money < info.custo:
		return "caro"
	items[id] = items.get(id, 0) + 1
	earn(-info.custo)
	return ""


func use_item(id: String) -> bool:
	if items.get(id, 0) <= 0:
		return false
	items[id] -= 1
	changed.emit()
	return true


## A melhoria mais barata ao alcance; "" quando acabou.
func next_offer() -> String:
	var best := ""
	for id: String in Balance.MELHORIAS:
		if not Balance.is_decor(id) and why_not(id) in ["", "caro"] and (best == "" or Balance.MELHORIAS[id].custo < Balance.MELHORIAS[best].custo):
			best = id
	return best


func buy(id: String) -> bool:
	if why_not(id) != "":
		return false
	if Net.guest:   # quem confirma é o dono da sala
		Net.buy.rpc_id(1, id)
		return true
	money -= price(id)
	grant(id, true)
	if Net.on:
		Net.bought.rpc(id, 1)
	save()
	return true


## Passa a ter a melhoria. A ferramenta só pula para a mão de quem comprou.
func grant(id: String, mine: bool) -> void:
	owned[id] = true
	if mine and Balance.FERRAMENTAS.has(id):
		tool = id
	if id in ["jato", "tanque"]:
		fuel = tank()
	if Balance.MELHORIAS[id].ramo == "casa":
		Feats.reach("casa", owned.keys().filter(func(o: String) -> bool: return Balance.MELHORIAS[o].ramo == "casa").size())
	bought.emit(id)
	refresh()


## Tapa o buraco. Ficam os enfeites, a casa, as descobertas e as lembranças; o resto vira um bônus para sempre. Quem chama reabre a cena.
func refill(bonus: String) -> void:
	var stay := owned.keys().filter(Balance.is_decor)
	var old := [found, kept, legacy]
	old[2][bonus] = old[2].get(bonus, 0) + 1
	reset()
	found = old[0]
	kept = old[1]
	legacy = old[2]
	for id: String in stay:
		owned[id] = true
	refresh()
	world = func() -> Dictionary: return {}   # sem mundo, o próximo nasce intacto
	save()
	wait_save()
	world = Callable()
	Feats.add("tapado")


## O que todos na sala dividem.
func shared() -> Dictionary:
	return {"dinheiro": money, "melhorias": owned.keys(), "moeda": coin_step, "terminou": ended, "camada": layer, "vendido": sold_kg, "descobertas": found.keys(), "baus": chests.keys(), "guardados": cleared.keys(), "recorde": record, "tempo": played, "encomendas": orders, "lembrancas": kept.keys(), "heranca": legacy}


func take_shared(d: Dictionary) -> void:
	money = d.dinheiro
	for id: String in d.melhorias:
		if Balance.MELHORIAS.has(id):
			owned[id] = true
	coin_step = clampi(d.moeda, coin_step, Balance.MOEDA.size() - 1)   # nunca volta atrás
	layer = clampi(d.camada, layer, Balance.CAMADAS.size() - 1)
	sold_kg = d.vendido
	record = d.recorde
	played = d.get("tempo", played)   # a mesma hora do dia para todos; salas até a 1.1.3 não mandam
	_take_extras(d)
	for i: int in d.descobertas:
		if i >= 0 and i < Texts.ACHADOS.size():
			found[i] = true
	for i: int in d.baus:
		chests[i] = true
	for i: int in d.guardados:
		cleared[i] = true
	refresh()


## O que chegou na 1.5.0: jogos salvos antes dela não têm. Só entra o que existe.
func _take_extras(d: Dictionary) -> void:
	var list: Array = d.get("encomendas", [])
	for i in mini(list.size(), orders.size()):
		var o: Dictionary = list[i]
		orders[i] = o if o.has_all(["quem", "item", "qtd", "feito", "paga", "ate", "aceita"]) and Texts.PEDIDOS.has(o.item) and o.quem in range(Texts.CLIENTES.size()) else {}
	for k: String in d.get("lembrancas", []):
		if Balance.TRALHAS.has(k):
			kept[k] = true
	var given: Dictionary = d.get("heranca", {})
	for k: String in given:
		if Balance.HERANCA.has(k):
			legacy[k] = clampi(given[k], 0, 99)


## Entra no buraco de um amigo: mochila e tanque vazios, melhorias dele.
func visit(d: Dictionary) -> void:
	world = Callable()
	reset()
	take_shared(d)
	ended = d.terminou
	for id: String in Balance.FERRAMENTAS:
		if id == "colher" or owned.has(id):
			tool = id
	fuel = tank() if owned.has("jato") else 0.0
	refresh()


## Aceita só material e tralha que existem, em quantidades possíveis.
func clean_cargo(raw: Dictionary) -> Dictionary:
	var safe := {"mochila": {}, "tralhas": {}}
	for part: Array in [["mochila", Balance.MATERIAIS, MOST_KG], ["tralhas", Balance.TRALHAS, 100.0]]:
		var given: Variant = raw.get(part[0])
		if not given is Dictionary:
			continue
		for k: Variant in given:
			var v: Variant = given[k]
			if part[1].has(k) and (v is float or v is int) and is_finite(v):
				v = clampf(v, 0.0, part[2])
				safe[part[0]][k] = int(v) if part[0] == "tralhas" else v
	return safe


func pick_tool(id: String) -> void:
	if id != tool and (id == "colher" or owned.has(id)):
		tool = id
		changed.emit()


## Copia o estado e grava em outra thread, para não travar o jogo.
func save() -> void:
	if not world.is_valid():
		return
	wait_save()
	_saving = WorkerThreadPool.add_task(_write.bind(snapshot(), save_path))


## Tudo que é preciso para abrir este buraco de novo, aqui ou na casa de um amigo.
func snapshot() -> Dictionary:
	var data := {"versao": SAVE_VERSION, "dinheiro": money, "mochila": bag.duplicate(), "tralhas": trinkets.duplicate(), "melhorias": owned.keys(),
		"ferramenta": tool, "moeda": coin_step, "terminou": ended, "camada": layer, "vendido": sold_kg, "tempo": played, "descobertas": found.keys(), "ouvidas": heard.keys(), "baus": chests.keys(), "guardados": cleared.keys(), "recorde": record, "gasolina": fuel, "itens": items.duplicate(), "encomendas": orders.duplicate(true), "lembrancas": kept.keys(), "heranca": legacy.duplicate()}
	var now: Dictionary = world.call()
	if now.is_empty():   # acabou de tapar o buraco
		data.mundo = {}
		return data
	# O que ainda está voando até o jogador já conta.
	for kind: String in now.voando:
		data.tralhas[kind] = data.tralhas.get(kind, 0) + 1
	now.erase("voando")
	data.mundo = now
	return data


func wait_save() -> void:
	if _saving >= 0:
		WorkerThreadPool.wait_for_task_completion(_saving)
		_saving = -1


static func _write(data: Dictionary, path: String) -> void:
	if not data.mundo.is_empty():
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
		coin_step = clampi(data.moeda, 0, Balance.MOEDA.size() - 1)
		ended = data.get("terminou", false)   # jogos salvos até a etapa 4 não têm
		layer = data.camada
		sold_kg = data.vendido
		played = data.tempo
		for i: int in data.get("descobertas", []):   # jogos salvos até a etapa 3 não têm
			found[i] = true
		for i: int in data.get("ouvidas", []):
			heard[i] = true
		for i: int in data.get("baus", []):
			chests[i] = true
		for i: int in data.get("guardados", []):   # jogos salvos até a 1.0.0 não têm
			cleared[i] = true
		record = data.get("recorde", 0.0)
		_take_extras(data)
		fuel = clampf(data.get("gasolina", 0.0), 0.0, tank())
		var had: Dictionary = data.get("itens", {})   # jogos salvos antes da loja não têm
		for id: String in had:
			if Balance.USOS.has(id):
				items[id] = clampi(had[id], 0, Balance.USOS[id].leva)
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
	if data is Dictionary and data.get("versao") == SAVE_VERSION and data.has_all(["dinheiro", "mochila", "tralhas", "melhorias", "ferramenta", "moeda", "camada", "vendido", "tempo", "mundo"]):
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
