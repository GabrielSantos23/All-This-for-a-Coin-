extends Node
## Vê no GitHub se saiu versão nova, baixa e troca o .exe quando o jogo fecha.
## A troca fica para o fim porque o jogo lê os próprios recursos de dentro do .exe.

signal changed

const FILE := "AllThisForACoin.exe"

var api := "https://api.github.com/repos/GabrielSantos23/buraco-sem-fundo/releases/latest" if OS.has_feature("template") else ""   # no editor não há .exe para trocar
var origin := "https://github.com/GabrielSantos23/buraco-sem-fundo/releases/download/"
var exe := OS.get_executable_path()
var state := ""       # "", nova, baixando, pronta, erro
var version := ""     # a que saiu
var megabytes := 0
var problem := ""
var patience := 30.0  # segundos sem receber nada até desistir

var _http := HTTPRequest.new()
var _url := ""
var _hash := ""
var _sum := ""        # a do arquivo baixado
var _size := 0
var _got := 0
var _quiet := 0.0     # há quanto tempo não chega nada
var _asked := false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_http.download_chunk_size = 512 * 1024   # por quadro. Com use_threads, cancelar uma conexão muda congela o jogo
	add_child(_http)


static func current() -> String:
	return ProjectSettings.get_setting("application/config/version")


static func newer(a: String, b: String) -> bool:
	var x := a.trim_prefix("v").split(".")
	var y := b.trim_prefix("v").split(".")
	for i in 3:
		var gap := int(x[i] if i < x.size() else "0") - int(y[i] if i < y.size() else "0")
		if gap != 0:
			return gap > 0
	return false


## Uma vez por sessão. Sem internet, o jogo segue calado.
func check() -> void:
	if api == "" or _asked:
		return
	_asked = true
	for rest: String in [".antigo", ".novo"]:   # sobras da última troca
		if FileAccess.file_exists(exe + rest):
			DirAccess.remove_absolute(exe + rest)
	_http.timeout = 15.0
	if _http.request(api, ["Accept: application/vnd.github+json", "User-Agent: AllThisForACoin"]) != OK:
		return
	var answer: Array = await _http.request_completed
	if answer[0] == HTTPRequest.RESULT_SUCCESS and answer[1] == 200:
		_read(JSON.parse_string((answer[3] as PackedByteArray).get_string_from_utf8()))


func _read(release: Variant) -> void:
	if not (release is Dictionary and release.get("tag_name") is String and release.get("assets") is Array):
		return
	if not newer(release.tag_name, current()):
		return
	for a: Variant in release.assets:
		if a is Dictionary and a.get("name") == FILE and str(a.get("browser_download_url")).begins_with(origin) and str(a.get("digest")).begins_with("sha256:"):
			version = (release.tag_name as String).trim_prefix("v")
			_url = a.browser_download_url
			_hash = (a.digest as String).trim_prefix("sha256:")
			_size = int(a.get("size", 0))
			megabytes = ceili(_size / 1e6)
			_turn("nova")


func download() -> void:
	if state not in ["nova", "erro"]:
		return
	var probe := FileAccess.open(exe + ".novo", FileAccess.WRITE)
	if probe == null:
		_fail("O jogo não pode gravar na pasta onde está. Mova-o para outra pasta e tente de novo.")
		return
	probe.close()
	_http.timeout = 0.0
	_http.download_file = exe + ".novo"
	_got = 0
	_quiet = 0.0
	if _http.request(_url, ["User-Agent: AllThisForACoin"]) != OK:
		_fail("Não deu para começar o download.")
		return
	_turn("baixando")
	var answer: Array = await _http.request_completed
	if answer[0] != HTTPRequest.RESULT_SUCCESS or answer[1] != 200:
		_fail("O download parou no meio. Confira a internet e o espaço no disco.")
		return
	var task := WorkerThreadPool.add_task(func() -> void: _sum = FileAccess.get_sha256(exe + ".novo"))
	while not WorkerThreadPool.is_task_completed(task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(task)
	if _sum != _hash:
		_fail("O arquivo chegou com defeito.")
		return
	_turn("pronta")


func percent() -> int:
	return clampi(int(100.0 * _got / _size), 0, 99) if _size > 0 else 0


func _process(delta: float) -> void:
	if state != "baixando":
		return
	var now := _http.get_downloaded_bytes()
	_quiet = 0.0 if now != _got else _quiet + delta
	if now != _got:
		var before := percent()
		_got = now
		if percent() != before:
			changed.emit()
	if _quiet > patience and _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		_http.cancel_request()   # não avisa quem espera
		_http.request_completed.emit(HTTPRequest.RESULT_TIMEOUT, 0, PackedStringArray(), PackedByteArray())


func restart() -> void:
	OS.set_restart_on_exit(true)
	Game.quit()


## Última coisa antes de fechar. O Windows deixa renomear um .exe aberto, mas não apagar.
func swap() -> bool:
	if state != "pronta":
		return false
	state = ""
	if FileAccess.file_exists(exe + ".antigo"):
		DirAccess.remove_absolute(exe + ".antigo")
	if DirAccess.rename_absolute(exe, exe + ".antigo") != OK:
		return false
	if DirAccess.rename_absolute(exe + ".novo", exe) != OK:
		DirAccess.rename_absolute(exe + ".antigo", exe)   # nunca fica sem jogo
		return false
	return true


func _fail(why: String) -> void:
	problem = why
	_http.download_file = ""
	if FileAccess.file_exists(exe + ".novo"):
		DirAccess.remove_absolute(exe + ".novo")
	_turn("erro")


func _turn(to: String) -> void:
	state = to
	changed.emit()
