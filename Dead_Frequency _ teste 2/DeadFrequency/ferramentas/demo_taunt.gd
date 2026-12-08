extends SceneTree
## Demonstração da provocação: abre direto na academia e, em loop, a Akemi e o Davi
## apertam Y e fazem as duas provocações (taunt_0 e taunt_1); o Andread fica com raiva.
## No jogo a provocação é sorteada; aqui cada uma aparece na sua vez. Só assistir.
## Uso: Godot.exe --path . -s res://ferramentas/demo_taunt.gd   (feche a janela para sair)

const ROTEIRO := [
	["AKEMI SATO", &"taunt_0", "AKEMI SATO — Y = provocação 1 (de cima)"],
	["AKEMI SATO", &"taunt_1", "AKEMI SATO — Y = provocação 2 (de baixo)"],
	["DAVI SILVA", &"taunt_0", "DAVI SILVA — Y = provocação 1 (de cima)"],
	["DAVI SILVA", &"taunt_1", "DAVI SILVA — Y = provocação 2 (de baixo)"],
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


func _cena(lutador: String, taunt: StringName, texto: String) -> void:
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
	a.position = Vector2(800, 450)
	a.velocidade = 0.0
	a.recarga_min = 99.0
	a.recarga_max = 99.0
	a._recarga = 99.0
	c._seguir_jogador()
	c._camera.reset_smoothing()
	_legenda.text = texto
	await _quadros(40)
	Input.action_press(&"provocar")
	await _quadros(2)
	Input.action_release(&"provocar")
	if j.sprite.animation != taunt:
		j._tocar(taunt, true)
	await _quadros(150)
	c.queue_free()
	await _quadros(1)
