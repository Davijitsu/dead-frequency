extends SceneTree
## Demonstração: a Akemi cai e levanta. Com bastante vida levanta com o salto (get_up_strong);
## com pouca vida levanta cansada (get_up_tired). Roda em loop.
## Uso: Godot.exe --path . -s res://ferramentas/demo_levantar_akemi.gd            (feche a janela para sair)
##      Godot.exe --path . -s res://ferramentas/demo_levantar_akemi.gd -- fotos   (uma volta, salva fotos
##      em CHARACTER/AKEMI SATO/hd/levantar_fotos/ e fecha)

## [ação, legenda, fração da vida]
const ROTEIRO := [
	["chute", "AKEMI — derrubada com a vida cheia: levanta com o salto", 1.0],
	["chute", "AKEMI — derrubada com pouca vida: levanta cansada", 0.3],
	["seguidos", "AKEMI — cai depois de muitos golpes seguidos (vida cheia)", 1.0],
	["seguidos", "AKEMI — cai depois de muitos golpes seguidos (pouca vida)", 0.35],
]

var _legenda: Label
var _fotos := false
var _pasta := ""


func _initialize() -> void:
	_fotos = "fotos" in OS.get_cmdline_user_args()
	if _fotos:
		_pasta = ProjectSettings.globalize_path("res://").path_join("../../CHARACTER/AKEMI SATO/hd/levantar_fotos").simplify_path()
		DirAccess.make_dir_recursive_absolute(_pasta)
	_rodar.call_deferred()


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


## Espera n quadros; no modo fotos, salva uma foto sempre que a animação/quadro da Akemi muda.
func _esperar(n: int, nome: String, j: Lutador) -> void:
	var visto := ""
	var k := 0
	for i in n:
		await process_frame
		if not _fotos or not is_instance_valid(j) or not (str(j.sprite.animation).begins_with("fall") or str(j.sprite.animation).begins_with("get_up") or str(j.sprite.animation).begins_with("hurt")):
			continue
		var agora := "%s_%d" % [j.sprite.animation, j.sprite.frame]
		if agora != visto:
			visto = agora
			var img := root.get_texture().get_image()
			img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_BILINEAR)
			img.save_png(_pasta.path_join("%s_%02d_%s.png" % [nome, k, agora]))
			k += 1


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
			await _cena(ROTEIRO[i][0], ROTEIRO[i][1], ROTEIRO[i][2], "%d_%s" % [i, ROTEIRO[i][0]])
		if _fotos:
			quit()
			return


func _cena(acao: String, texto: String, vida: float, nome: String) -> void:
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
	a.position = Vector2(680, 450)
	c.estado.hp = int(c.estado.regras.hp_max * vida)
	if _fotos:
		j.janela_golpes_seguidos = 30.0  # salvar fotos deixa o jogo lento; a janela é em tempo real
	c._seguir_jogador()
	c._camera.reset_smoothing()
	_legenda.text = texto
	await _quadros(30)
	match acao:
		"chute":
			j.ser_derrubada(a.ataque_chute, a)
		"seguidos":
			# Golpes em sequência até ela ir ao chão (golpes_para_cair).
			for k in j.golpes_para_cair + 3:
				if j.estado == Lutador.Estado.CAIDA:
					break
				a.position = Vector2(j.position.x + 120, j.position.y)  # chega perto (o empurrão a afasta)
				a._iniciar_golpe(a.ataque_jab if k % 2 == 0 else a.ataque_soco)
				await _esperar(22, nome + "_g%d" % k, j)
				a.estado = Inimigo.Estado.SEGUINDO
				a._recarga = 99.0
				if j.estado != Lutador.Estado.CAIDA:
					c.estado.hp = int(c.estado.regras.hp_max * vida)  # mantém a vida da cena
	await _esperar(300, nome, j)
	c.queue_free()
	await _quadros(1)
