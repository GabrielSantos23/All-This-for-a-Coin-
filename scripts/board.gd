class_name Board
extends Node3D
## Mural de encomendas do quintal: três papéis. E aceita, e depois entrega o que houver na mochila.
## Os pedidos ficam em Game.orders e chegam às visitas com o resto do que é de todos.

signal said(who: String, text: String)

var terrain: Terrain
var player: Player
var finds: Finds
var _notes: Array[Label3D] = []
var _spots: Array[Spot] = []
var _next := 0.0


func _ready() -> void:
	Models.put(self, "mural", Vector3.ZERO)
	Shape.solid(self, Vector3(3.2, 2.6, 0.3), Vector3(0, 1.3, 0))
	Station.plate(self, "ENCOMENDAS", Vector3(0, 2.44, 0.3), 0.0026)
	for i in 3:
		var l := Label3D.new()
		l.font = Ui.font(800)
		l.font_size = 64
		l.pixel_size = 0.00135
		l.width = 540.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.modulate = Ui.INK
		l.outline_size = 0
		l.shaded = false
		l.position = Vector3((i - 1) * 0.9, 1.4, 0.075)
		l.rotation.z = [0.04, -0.03, 0.05][i]
		add_child(l)
		_notes.append(l)
		var s := Spot.make(self, player, Vector3((i - 1) * 0.9, 1.4, 0.1), "", _press.bind(i))
		s.reach = 2.7
		_spots.append(s)
	Game.changed.connect(func() -> void:
		if player.position.distance_to(global_position) < 8.0:
			_refresh())
	_refresh()


func _process(delta: float) -> void:
	_next -= delta
	if _next > 0.0:
		return
	_next = 1.0
	if not Net.guest:
		for i in 3:
			var o: Dictionary = Game.orders[i]
			if not o.is_empty() and Game.played < o.ate:
				continue
			if o.get("aceita", false):
				if o.feito > 0:   # não entregou tudo: recebe só pelo que trouxe
					Game.earn(worth(o.item, o.feito))
				Net.shout("%s cansou de esperar e retirou a encomenda" % Texts.CLIENTES[o.quem].nome, 5.0)
			Game.orders[i] = offer()
			Game.changed.emit()
	if player.position.distance_to(global_position) < 8.0:
		_refresh()


## O que a banca pagaria por isto.
static func worth(item: String, n: float) -> float:
	return n * (Game.trinket_price(item) if Balance.TRALHAS.has(item) else Balance.MATERIAIS[item].preco) * Game.mult("preco")


## Um pedido novo, de algo que dá para buscar agora e que nenhum outro papel já pede.
func offer() -> Dictionary:
	var deep := maxf(terrain.deepest, 3.0)
	var things: Array = []
	for k: String in Balance.TRALHAS:
		if Texts.PEDIDOS.has(k) and Balance.TRALHAS[k].de < deep - 1.0 and finds.left(k) >= 8:
			things.append(k)
	var level: int = Balance.FERRAMENTAS.keys().filter(func(id: String) -> bool: return id == "colher" or Game.owned.has(id)).map(func(id: String) -> int: return Balance.FERRAMENTAS[id].nivel).max()
	for k: String in Balance.PEDIDOS_KG:
		if Balance.PEDIDOS_KG[k] < deep - 1.0 and Balance.MATERIAIS[k].nivel <= level:
			things.append(k)
	things = things.filter(func(k: String) -> bool: return Game.orders.all(func(o: Dictionary) -> bool: return o.get("item") != k))
	if things.is_empty():
		return {}
	var item: String = things.pick_random()
	var many := randi_range(2, 4) if Balance.TRALHAS.has(item) else int(snappedf(clampf(Game.capacity() * randf_range(0.05, 0.12), 100.0, 20000.0), 50.0))
	var pay := worth(item, many) * Balance.ENCOMENDA.vezes + Balance.record_value(deep) * Balance.ENCOMENDA.gorjeta
	return {"quem": randi() % Texts.CLIENTES.size(), "item": item, "qtd": many, "feito": 0, "paga": snappedf(pay, 5.0 if pay < 1000.0 else 100.0), "ate": Day.deadline(Game.played, Balance.ENCOMENDA.minimo)[0], "aceita": false}


## "3 trilobitas", "1.200 kg de carvão".
static func what(item: String, n: int) -> String:
	if not Balance.TRALHAS.has(item):
		return "%s kg de %s" % [Game.milhar(n), item]
	var words: PackedStringArray = (Balance.TRALHAS[item].nome as String).to_lower().split(" ")
	if n != 1:
		words[0] += "s"
	return "%d %s" % [n, " ".join(words)]


func _until(o: Dictionary) -> String:
	return "até %s\n%d min" % [Day.deadline(o.ate - 1.0, 0.0)[1], maxi(ceili((o.ate - Game.played) / 60.0), 1)]


func _refresh() -> void:
	for i in 3:
		var o: Dictionary = Game.orders[i]
		if o.is_empty():
			_notes[i].text = "Nada por enquanto"
			_spots[i].on = false
			continue
		_spots[i].on = true
		var who: String = Texts.CLIENTES[o.quem].nome
		var need := what(o.item, o.qtd - o.feito)
		_notes[i].text = "%s\n%s\n%s\n%s" % [who, ("Falta " if o.aceita and o.feito > 0 else "") + need, Game.reais(o.paga), _until(o)]
		if not o.aceita:
			_spots[i].ok = true
			_spots[i].text = "Aceitar: %s para %s, por %s" % [need, who, Game.reais(o.paga)]
		else:
			var have := int((Game.trinkets if Balance.TRALHAS.has(o.item) else Game.bag).get(o.item, 0))
			_spots[i].ok = have > 0
			_spots[i].text = "Entregar %s para %s" % [what(o.item, mini(have, o.qtd - o.feito)), who] if have > 0 else "Traga %s. Fica %s" % [need, _where(o.item)]


## Dica de onde procurar.
func _where(item: String) -> String:
	if Balance.TRALHAS.has(item):
		return "entre %d e %d m" % [ceili(Balance.TRALHAS[item].de), int(Balance.TRALHAS[item].ate)]
	return "de %d m para baixo" % Balance.PEDIDOS_KG[item]


func _press(i: int) -> void:
	var o: Dictionary = Game.orders[i]
	if o.is_empty():
		return
	var n := 0
	if o.aceita:
		n = Game.hand_over(o.item, o.qtd - o.feito)
		if n <= 0:
			return
	Sfx.play("item" if n > 0 else "clique", 0.5)
	if Net.guest:
		Net.order.rpc_id(1, i, o.item, n)
	else:
		take(i, o.item, n)


## Só o dono: aceita (n = 0) ou recebe parte do pedido. `item` confere que o papel ainda é o mesmo.
func take(i: int, item: String, n: int) -> void:
	if i < 0 or i >= 3 or not Texts.PEDIDOS.has(item):
		return
	if Game.orders[i].get("item") != item or n > Game.orders[i].qtd - Game.orders[i].feito:   # o papel mudou no caminho: nada se perde
		Game.earn(worth(item, clampi(n, 0, int(Game.MOST_KG))))
		return
	var o: Dictionary = Game.orders[i]
	if not o.aceita:
		o.aceita = true
		Net.tell_all(Texts.CLIENTES[o.quem].nome, Texts.PEDIDOS[o.item])
	o.feito = mini(o.feito + maxi(n, 0), o.qtd)
	if o.feito >= o.qtd:
		Game.orders[i] = {}
		_next = 6.0   # o papel fica vazio um instante
		Game.earn(o.paga)
		if Net.on:
			Net.order_done.rpc(o.quem, o.paga)
		done(o.quem, o.paga)
		Game.save()
	Game.changed.emit()


func done(who: int, pay: float) -> void:
	Feats.add("encomenda")
	Sfx.play("venda", 0.5)
	said.emit("%s pagou %s" % [Texts.CLIENTES[who].nome, Game.reais(pay)], Texts.CLIENTES[who].obrigado)


## O que o placar do canto mostra.
func status() -> String:
	var lines := PackedStringArray()
	for o: Dictionary in Game.orders:
		if o.get("aceita", false):
			var part := Balance.TRALHAS.has(o.item)
			var have := int((Game.trinkets if part else Game.bag).get(o.item, 0))
			var min_left := maxi(ceili((o.ate - Game.played) / 60.0), 1)
			lines.append("%s: leve ao mural, %d min" % [what(o.item, o.qtd - o.feito), min_left] if have >= o.qtd - o.feito else "Encomenda: %s, %d min" % [what(o.item, o.qtd - o.feito - have), min_left])
	return "\n".join(lines)
