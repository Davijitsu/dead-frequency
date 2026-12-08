extends SceneTree
## Demonstração do Davi HD na academia (jogador = Davi, Andread parado como alvo). Roda em loop.
## Uso: Godot.exe --path . -s res://ferramentas/demo_davi.gd            (feche a janela para sair)
##      Godot.exe --path . -s res://ferramentas/demo_davi.gd -- fotos   (uma volta, salva fotos
##      em CHARACTER/DAVI SILVA/hd/jogo/ e fecha)

const ROTEIRO := [
	["parado", "DAVI — guarda de Muay Thai"],
	["anda", "DAVI — anda"],
	["corre", "DAVI — corre"],
	["jab", "DAVI — jab"],
	["direto", "DAVI — jab + direto"],
	["chute", "DAVI — chute"],
	["chute_2", "DAVI — chute + chute da outra perna"],
	["pulo", "DAVI — pulo"],
	["soco_voador", "DAVI — soco voador"],
	["chute_voador", "DAVI — chute voador"],
	["defesa", "DAVI — defende soco e chute (segura I)"],
	["counter_soco", "DAVI — counter de soco (parry + J)"],
	["counter_chute", "DAVI — counter de chute (parry + K)"],
	["leva_golpe", "DAVI — leva golpe"],
	["agarra", "DAVI — agarra e arremessa"],
	["cai", "DAVI — cai e levanta"],
	["provoca", "DAVI — provocação"],
]

var _legenda: Label
var _fotos := false
var _pasta := ""


func _initialize() -> void:
	_fotos = "fotos" in OS.get_cmdline_user_args()
	if _fotos:
		_pasta = ProjectSettings.globalize_path("res://").path_join("../../CHARACTER/DAVI SILVA/hd/jogo").simplify_path()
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
	root.get_node(^"Jogo").lutador_escolhido = "DAVI SILVA"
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
	a.position = Vector2(1100 if acao in ["parado", "anda", "corre", "pulo", "cai", "provoca"] else 680, 450)
	c.estado.ki = 100
	c._seguir_jogador()
	c._camera.reset_smoothing()
	_legenda.text = texto
	await _quadros(20)
	var duracao := 150
	match acao:
		"anda":
			Input.action_press(&"mover_direita")
			await _esperar(70, nome, 8)
			Input.action_release(&"mover_direita")
			duracao = 20
		"corre":
			await _apertar(&"mover_direita")
			Input.action_press(&"mover_direita")
			await _esperar(60, nome, 8)
			Input.action_release(&"mover_direita")
			duracao = 30
		"jab": await _apertar(&"soco")
		"direto":
			await _apertar(&"soco")
			await _quadros(14)
			await _apertar(&"soco")
		"chute": await _apertar(&"chute")
		"chute_2":
			await _apertar(&"chute")
			await _quadros(40)
			await _apertar(&"chute")
		"pulo": await _apertar(&"pular")
		"soco_voador", "chute_voador":
			await _apertar(&"pular")
			await _quadros(12)
			await _apertar(&"soco" if acao == "soco_voador" else &"chute")
		"defesa":
			a.position = Vector2(650, 450)
			Input.action_press(&"bloquear")
			await _quadros(10)
			a._iniciar_golpe(a.ataque_soco)
			await _esperar(70, nome + "_soco", 6)
			a._iniciar_golpe(a.ataque_chute)
			await _esperar(70, nome + "_chute", 6)
			Input.action_release(&"bloquear")
			duracao = 30
		"counter_soco", "counter_chute":
			c.estado.regras.janela_parry = 5.0
			a.position = Vector2(650, 450)
			Input.action_press(&"bloquear")
			await _quadros(10)
			a._iniciar_golpe(a.ataque_soco if acao == "counter_soco" else a.ataque_chute)
			await _esperar(30, nome + "_a", 6)
			await _apertar(&"soco" if acao == "counter_soco" else &"chute")
			Input.action_release(&"bloquear")
			duracao = 140
		"leva_golpe":
			a.position = Vector2(650, 450)
			a._iniciar_golpe(a.ataque_soco)
		"agarra":
			a.position = Vector2(630, 450)
			a.vida = 10  # inteiro ele não se deixa agarrar
			await _apertar(&"agarrar")
			await _esperar(40, nome + "_a", 6)
			await _apertar(&"soco")
		"cai":
			j.ser_derrubada(a.ataque_chute, a)
			duracao = 260
		"provoca": await _apertar(&"provocar")
	await _esperar(duracao, nome, 8 if duracao < 200 else 16)
	c.queue_free()
	await _quadros(1)


func _apertar(acao: StringName) -> void:
	Input.action_press(acao)
	await _quadros(2)
	Input.action_release(acao)
