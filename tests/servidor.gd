extends Node
## GitHub de mentira para testar o atualizador: caminho -> bytes. Vazio = aceita e não responde.

var files := {}
var _tcp := TCPServer.new()
var _open: Array[StreamPeerTCP] = []
var _heard := {}


func start() -> int:
	process_mode = PROCESS_MODE_ALWAYS
	_tcp.listen(0, "127.0.0.1")
	return _tcp.get_local_port()


func _process(_delta: float) -> void:
	while _tcp.is_connection_available():
		_open.append(_tcp.take_connection())
	for c in _open.duplicate():
		c.poll()
		if c.get_status() == StreamPeerTCP.STATUS_CONNECTED and c.get_available_bytes() > 0:
			_heard[c] = _heard.get(c, "") + c.get_utf8_string(c.get_available_bytes())
		if not (_heard.get(c, "") as String).contains("\r\n\r\n"):
			continue
		var path: String = _heard[c].get_slice(" ", 1)
		_heard.erase(c)
		if files.get(path, "x") is String and files.get(path) == "":
			continue   # fica calado, com a conexão aberta
		var body: PackedByteArray = files.get(path, PackedByteArray())
		c.put_data(("HTTP/1.1 %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % ["200 OK" if files.has(path) else "404 Not Found", body.size()]).to_utf8_buffer())
		c.put_data(body)
		_open.erase(c)
