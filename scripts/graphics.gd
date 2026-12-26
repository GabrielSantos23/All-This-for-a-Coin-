class_name Graphics
## Aplica os ajustes de vídeo guardados em Game.video.

const PADRAO := {"janela": false, "vsync": true, "limite": 0, "escala": 1.0, "sombras": 2, "efeitos": 2, "contorno": true, "suave": true, "particulas": true, "mato": true}
## Cada qualidade muda só o que pesa; tela, vsync e limite são gosto de cada um.
const QUALIDADE := {
	"Baixa": {"escala": 0.7, "sombras": 0, "efeitos": 0, "contorno": true, "suave": false, "particulas": false, "mato": false},
	"Média": {"escala": 0.85, "sombras": 1, "efeitos": 1, "contorno": true, "suave": true, "particulas": true, "mato": true},
	"Alta": {"escala": 1.0, "sombras": 2, "efeitos": 2, "contorno": true, "suave": true, "particulas": true, "mato": true},
}
const LIMITES := [0, 60, 120, 144]


## Nome da qualidade que bate com os ajustes atuais.
static func quality(video: Dictionary) -> String:
	for n: String in QUALIDADE:
		if QUALIDADE[n].keys().all(func(k: String) -> bool: return QUALIDADE[n][k] == video[k]):
			return n
	return "Do seu jeito"


## Confere tipo e faixa do que veio do arquivo.
static func clean(raw: Dictionary) -> Dictionary:
	var v := PADRAO.duplicate()
	for k: String in v:
		if typeof(raw.get(k)) == typeof(v[k]):
			v[k] = raw[k]
	v.escala = clampf(v.escala, 0.5, 1.0) if is_finite(v.escala) else 1.0
	v.sombras = clampi(v.sombras, 0, 2)
	v.efeitos = clampi(v.efeitos if raw.get("efeitos") is int else v.sombras, 0, 2)   # ajuste salvo antes dos efeitos: segue as sombras
	if v.limite not in LIMITES:
		v.limite = 0
	return v


static func apply(tree: SceneTree, video: Dictionary) -> void:
	var root := tree.root
	root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	root.scaling_3d_scale = video.escala
	root.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if video.suave else Viewport.SCREEN_SPACE_AA_DISABLED
	Engine.max_fps = video.limite
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if video.vsync else DisplayServer.VSYNC_DISABLED)
		var mode := Window.MODE_WINDOWED if video.janela else Window.MODE_FULLSCREEN
		if root.mode != mode:
			root.mode = mode
			if video.janela:
				root.size = Vector2i(1280, 720)
				root.move_to_center()
	RenderingServer.directional_shadow_atlas_set_size(2048 if video.sombras == 2 else 1024, true)
	for l: Light3D in tree.get_nodes_in_group("sombra"):
		l.shadow_enabled = video.sombras > 0
	for we: WorldEnvironment in tree.get_nodes_in_group("ambiente"):
		we.environment.ssao_enabled = video.efeitos > 0
		we.environment.glow_enabled = video.efeitos > 0
		we.environment.volumetric_fog_enabled = video.efeitos > 1
	for g: String in ["contorno", "mato"]:
		for n: Node3D in tree.get_nodes_in_group(g):
			n.visible = video[g]
