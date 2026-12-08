extends SceneTree
## Demonstração do Andread na academia: anda, jab, soco, chute, chute frontal, pulo, chute
## voador, soco no ar, defesa, leva soco e chute, agarra e nocaute. Roda em loop.
## Uso: Godot.exe --path . -s res://ferramentas/demo_andread.gd            (feche a janela para sair)
##      Godot.exe --path . -s res://ferramentas/demo_andread.gd -- fotos   (uma volta, salva fotos
##      em CHARACTER/THUG ANDREAD/hd/jogo/ e fecha)

const ROTEIRO := [
	["anda", "ANDREAD — anda até a Akemi"],
	["jab", "ANDREAD — jab"],
	["soco", "ANDREAD — soco"],
	["chute", "ANDREAD — chute"],
	["chute_frontal", "ANDREAD — chute frontal"],
	["pulo", "ANDREAD — pulo"],
	["chute_aereo", "ANDREAD — chute voador"],
	["soco_aereo", "ANDREAD — soco no ar"],
	["defesa", "ANDREAD — defende o soco da Akemi"],
	["leva_soco", "ANDREAD — leva soco no rosto"],
	["leva_chute", "ANDREAD — leva chute no corpo"],
	["agarra", "ANDREAD — agarra"],
	["cai", "ANDREAD — nocaute (cai, pisca e some)"],
]

var _legenda: Label
var _fotos := false
var _pasta := ""


func _initialize() -> void:
	_fotos = "fotos" in OS.get_cmdline_user_args()
	if _fotos:
		_pasta = ProjectSettings.globalize_path("res://").path_join("../../CHARACTER/THUG ANDREAD/hd/jogo").simplify_path()
		DirAccess.make_dir_recursive_absolute(_pasta)
	_rodar.call_deferred()


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


## Espera n quadros tirando uma foto a cada `cada` quadros (no modo fotos).
func _esperar(n: int, nome: String, cada := 10) -> void:
	for i in n:
		await process_frame
		if _fotos and i % cada == cada - 1 and i / cada < 8:
			var img := root.get_texture().get_image()
			img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_BILINEAR)
			img.save_png(_pasta.path_join("%s_%d.png" % [nome, i / cada]))


func _rodar() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 100
	root.add_child(camada)
	_legenda = Label.new()
	_legenda.add_theme_font_size_override(&"font_size", 22)
	_legenda.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_legenda.add_theme_constant_override(&"outline_size", 8)
	_legenda.position = Vector2(20, 500)
	camada.add_child(_legenda)
	while true:
		for i in ROTEIRO.size():
			await _cena(ROTEIRO[i][0], ROTEIRO[i][1], "%02d_%s" % [i, ROTEIRO[i][0]])
		if _fotos:
			quit()
			return


func _cena(acao: String, texto: String, nome: String) -> void:
	root.get_node(^"Jogo").lutador_escolhido = "AKEMI SATO"
	var c: Node = (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
	c.chegam_andread_ii_e_iii = false
	root.add_child(c)
	await _quadros(2)
	var j: Lutador = c.jogador()
	var a: Inimigo = c.andread
	j.position = Vector2(560, 450)
	j.olhando_esquerda = false
	for p in [&"chance_bloqueio", &"chance_agarrar", &"chance_agarrar_bloqueando", &"chance_punir",
			&"chance_recuar", &"chance_anti_aereo", &"chance_variar", &"chance_bloqueio_repetitivo"]:
		a.set(p, 0.0)
	a.distancia_pulo_min = 99999.0
	a.busca_comida = false
	a.recarga_min = 99.0
	a.recarga_max = 99.0
	a._recarga = 99.0
	a.position = Vector2(1000 if acao == "anda" else (860 if acao in ["pulo", "chute_aereo", "soco_aereo"] else 740), 450)
	c._seguir_jogador()
	c._camera.reset_smoothing()
	_legenda.text = texto
	await _quadros(20)
	match acao:
		"jab": a._iniciar_golpe(a.ataque_jab)
		"soco": a._iniciar_golpe(a.ataque_soco)
		"chute": a._iniciar_golpe(a.ataque_chute)
		"chute_frontal": a._iniciar_golpe(a.ataque_chute_frontal)
		"pulo": a._pular(null)
		"chute_aereo": a._pular(a.ataque_chute_aereo)
		"soco_aereo": a._pular(a.ataque_soco_aereo)
		"agarra": a._iniciar_agarrao()
		"cai": a._cair(1.0)
		"defesa":
			a.chance_bloqueio = 1.0
			await _apertar(&"soco")
		"leva_soco": await _apertar(&"soco")
		"leva_chute": await _apertar(&"chute")
	await _esperar(150 if acao != "cai" else 260, nome, 8 if acao != "cai" else 16)
	c.queue_free()
	await _quadros(1)


func _apertar(acao: StringName) -> void:
	Input.action_press(acao)
	await _quadros(2)
	Input.action_release(acao)
