extends SceneTree
## Demonstração completa para assistir: em loop, Akemi e Davi fazem counter de soco,
## counter de chute e as duas provocações contra o Andread, direto na academia.
## Uso: Godot.exe --path . -s res://ferramentas/demo_tudo.gd   (feche a janela para sair)

const ROTEIRO := [
	["AKEMI SATO", &"soco", "AKEMI — parry perfeito + O = counter de soco"],
	["AKEMI SATO", &"chute", "AKEMI — parry perfeito + P = counter de chute"],
	["AKEMI SATO", &"taunt_0", "AKEMI — Y = provocação 1"],
	["AKEMI SATO", &"taunt_1", "AKEMI — Y = provocação 2"],
	["DAVI SILVA", &"soco", "DAVI — parry perfeito + O = counter de soco"],
	["DAVI SILVA", &"chute", "DAVI — parry perfeito + P = counter de chute"],
	["DAVI SILVA", &"taunt_0", "DAVI — Y = provocação 1"],
	["DAVI SILVA", &"taunt_1", "DAVI — Y = provocação 2"],
]

var _legenda: Label


func _initialize() -> void:
	_rodar.call_deferred()


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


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
		for passo: Array in ROTEIRO:
			await _cena(passo[0], passo[1], passo[2])


func _cena(lutador: String, acao: StringName, texto: String) -> void:
	root.get_node(^"Jogo").lutador_escolhido = lutador
	var c: Node = (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
	c.chegam_andread_ii_e_iii = false
	root.add_child(c)
	await _quadros(2)
	var j: Lutador = c.jogador()
	var a: Inimigo = c.andread
	c.estado.ki = 80
	j.position = Vector2(560, 450)
	j.olhando_esquerda = false
	for p in [&"chance_bloqueio", &"chance_agarrar", &"chance_agarrar_bloqueando", &"chance_punir",
			&"chance_recuar", &"chance_anti_aereo", &"chance_variar", &"chance_bloqueio_repetitivo"]:
		a.set(p, 0.0)
	a.distancia_pulo_min = 99999.0
	a.busca_comida = false
	_legenda.text = texto
	if String(acao).begins_with("taunt"):
		a.position = Vector2(800, 450)
		a.velocidade = 0.0
		a.recarga_min = 99.0
		a.recarga_max = 99.0
		a._recarga = 99.0
		c._seguir_jogador()
		c._camera.reset_smoothing()
		await _quadros(40)
		Input.action_press(&"provocar")
		await _quadros(2)
		Input.action_release(&"provocar")
		if j.sprite.animation != acao:
			j._tocar(acao, true)
		await _quadros(150)
	else:
		a.position = Vector2(760, 450)
		a.recarga_min = 0.6
		a.recarga_max = 0.7
		a._recarga = 0.6
		c._seguir_jogador()
		c._camera.reset_smoothing()
		c.estado.regras.janela_parry = 0.6  # folgada na demo: sempre sai o parry perfeito
		var segurou := false
		for f in 360:
			await physics_frame
			if not segurou and a.estado == Inimigo.Estado.ATACANDO:
				segurou = true
				Input.action_press(&"bloquear")
			if j.estado == Lutador.Estado.CONTRA_SEGURA:
				Input.action_release(&"bloquear")
				await _quadros(4)
				Input.action_press(acao)
				await _quadros(2)
				Input.action_release(acao)
				break
		Input.action_release(&"bloquear")
		await _quadros(110)
	c.queue_free()
	await _quadros(1)
