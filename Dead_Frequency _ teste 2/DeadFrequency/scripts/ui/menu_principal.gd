extends Control
## Menu principal. Cima/Baixo navegam; Enter só ativa START GAME nesta demo.

const OPCOES := ["START GAME", "OPTIONS", "CREDITS", "EXIT GAME"]
const X_OPCOES := 92.0
const Y_PRIMEIRA := 262.0
const ESPACO := 44.0

var _indice := 0
var _labels: Array[Label] = []
var _seta: Control
var _aviso: Label
var _tempo := 0.0
## Caixa "ARE YOU SURE?" do EXIT GAME (null quando fechada).
var _caixa_saida: Control
var _sim_nao: Array[Label] = []
var _sim := false  # NO vem marcado, para não fechar o jogo sem querer
var _seta_saida: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := TextureRect.new()
	fundo.texture = load("res://assets/ui/menu_background.png")
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	# Escurece de leve a área do menu para o texto respirar.
	var sombra := ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.35)
	sombra.position = Vector2(56, 236)
	sombra.size = Vector2(300, ESPACO * OPCOES.size() + 30)
	add_child(sombra)

	for i in OPCOES.size():
		var l := EstiloUI.label(OPCOES[i], EstiloUI.titulo(), 30)
		EstiloUI.contorno(l, 6)
		l.position = Vector2(X_OPCOES, Y_PRIMEIRA + i * ESPACO - 20)
		add_child(l)
		_labels.append(l)

	_seta = SetaMenu.new()
	add_child(_seta)

	_aviso = EstiloUI.label("", EstiloUI.interface(), 14, EstiloUI.AMBAR)
	EstiloUI.contorno(_aviso, 4)
	_aviso.position = Vector2(X_OPCOES, Y_PRIMEIRA + OPCOES.size() * ESPACO - 6)
	_aviso.modulate.a = 0.0
	add_child(_aviso)

	var dica := EstiloUI.label("↑ ↓  SELECT      ENTER  CONFIRM", EstiloUI.interface(), 13, EstiloUI.CREME_ESCURO)
	EstiloUI.contorno(dica, 4)
	dica.position = Vector2(60, 506)
	add_child(dica)

	var versao := EstiloUI.label("DEMO BUILD", EstiloUI.interface(), 12, EstiloUI.CINZA)
	versao.position = Vector2(860, 512)
	add_child(versao)

	_selecionar(0, false)


func _process(delta: float) -> void:
	_tempo += delta
	# Seta "respira" para a frente.
	var alvo := _labels[_indice]
	_seta.position = Vector2(X_OPCOES - 30 + sin(_tempo * 6.0) * 3.0, alvo.position.y + 21)


func _unhandled_input(evento: InputEvent) -> void:
	if Jogo.em_transicao or not evento.is_pressed() or evento.is_echo():
		return
	if _caixa_saida:
		_input_saida(evento)
		return
	if evento.is_action(&"ui_up") or evento.is_action(&"mover_cima"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_indice - 1, 0, OPCOES.size()))
	elif evento.is_action(&"ui_down") or evento.is_action(&"mover_baixo"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_indice + 1, 0, OPCOES.size()))
	elif evento.is_action(&"menu_confirmar"):
		Jogo.tocar_menu_selecionar()
		_confirmar()
	else:
		return
	get_viewport().set_input_as_handled()


func _selecionar(i: int, animar: bool = true) -> void:
	_indice = i
	for j in _labels.size():
		var l := _labels[j]
		var ativo := j == _indice
		l.add_theme_color_override(&"font_color", EstiloUI.CREME if ativo else EstiloUI.CREME_ESCURO)
		var x := X_OPCOES + (10.0 if ativo else 0.0)
		if animar:
			create_tween().tween_property(l, "position:x", x, 0.08)
		else:
			l.position.x = x
	_aviso.modulate.a = 0.0


func _confirmar() -> void:
	if _indice == 0:
		Jogo.trocar_cena(Jogo.CENA_SELECAO)
		return
	if OPCOES[_indice] == "EXIT GAME":
		_abrir_saida()
		return
	# Demais opções ainda não existem na demo: avisa sem sair da tela.
	_aviso.text = "NOT AVAILABLE IN DEMO"
	_aviso.position.y = _labels[_indice].position.y + 34
	_aviso.modulate.a = 1.0
	var l := _labels[_indice]
	var t := create_tween()
	t.tween_property(l, "position:x", l.position.x + 6, 0.04)
	t.tween_property(l, "position:x", l.position.x - 6, 0.06)
	t.tween_property(l, "position:x", l.position.x, 0.04)
	t.tween_interval(1.0)
	t.tween_property(_aviso, "modulate:a", 0.0, 0.4)


## EXIT GAME: pergunta "ARE YOU SURE?" com YES / NO antes de fechar o jogo.
func _abrir_saida() -> void:
	_caixa_saida = Control.new()
	_caixa_saida.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_caixa_saida)
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0.55)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_caixa_saida.add_child(escuro)
	var tam := Vector2(360, 150)
	var pos := (Vector2(960, 540) - tam) / 2.0
	var moldura := ColorRect.new()
	moldura.color = EstiloUI.MOLDURA
	moldura.position = pos - Vector2(3, 3)
	moldura.size = tam + Vector2(6, 6)
	_caixa_saida.add_child(moldura)
	var painel := ColorRect.new()
	painel.color = Color(0.07, 0.04, 0.035, 0.97)
	painel.position = pos
	painel.size = tam
	_caixa_saida.add_child(painel)
	var pergunta := EstiloUI.label("ARE YOU SURE?", EstiloUI.titulo(), 30)
	EstiloUI.contorno(pergunta, 6)
	pergunta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pergunta.position = pos + Vector2(0, 22)
	pergunta.size.x = tam.x
	_caixa_saida.add_child(pergunta)
	_sim_nao.clear()
	for i in 2:
		var l := EstiloUI.label(["YES", "NO"][i], EstiloUI.titulo(), 28)
		EstiloUI.contorno(l, 6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size.x = 120
		l.position = pos + Vector2(tam.x / 2.0 - 140 + i * 160, 86)
		_caixa_saida.add_child(l)
		_sim_nao.append(l)
	_seta_saida = SetaMenu.new()
	_caixa_saida.add_child(_seta_saida)
	_sim = false
	_marcar_sim_nao()
	_seta.visible = false
	_caixa_saida.modulate.a = 0.0
	create_tween().tween_property(_caixa_saida, "modulate:a", 1.0, 0.1)


func _input_saida(evento: InputEvent) -> void:
	if evento.is_action(&"ui_left") or evento.is_action(&"mover_esquerda") \
			or evento.is_action(&"ui_right") or evento.is_action(&"mover_direita") \
			or evento.is_action(&"ui_up") or evento.is_action(&"mover_cima") \
			or evento.is_action(&"ui_down") or evento.is_action(&"mover_baixo"):
		Jogo.tocar_menu_mudar()
		_sim = not _sim
		_marcar_sim_nao()
	elif evento.is_action(&"menu_confirmar"):
		Jogo.tocar_menu_selecionar()
		if _sim:
			get_tree().quit()
		else:
			_fechar_saida()
	elif evento.is_action(&"menu_voltar") or evento.is_action(&"ui_cancel"):
		Jogo.tocar_menu_mudar()
		_fechar_saida()
	else:
		return
	get_viewport().set_input_as_handled()


func _marcar_sim_nao() -> void:
	for i in _sim_nao.size():
		var ativo := (i == 0) == _sim
		_sim_nao[i].add_theme_color_override(&"font_color", EstiloUI.CREME if ativo else EstiloUI.CINZA)
		_sim_nao[i].scale = Vector2.ONE * (1.12 if ativo else 1.0)
		_sim_nao[i].pivot_offset = _sim_nao[i].size / 2.0
		if ativo:
			var l := _sim_nao[i]
			_seta_saida.position = l.position + Vector2(l.size.x / 2.0 - 52, l.size.y / 2.0)


func _fechar_saida() -> void:
	_caixa_saida.queue_free()
	_caixa_saida = null
	_seta.visible = true


## Seta verde desenhada por código (não depende de fonte com o caractere ▶).
class SetaMenu extends Control:
	func _draw() -> void:
		var p := PackedVector2Array([Vector2(0, -10), Vector2(16, 0), Vector2(0, 10)])
		draw_colored_polygon(p, Color(0, 0, 0, 0.7))
		draw_colored_polygon(PackedVector2Array([Vector2(1, -8), Vector2(13, 0), Vector2(1, 8)]), EstiloUI.VERDE)
