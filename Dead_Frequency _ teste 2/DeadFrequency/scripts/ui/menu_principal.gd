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


## Seta verde desenhada por código (não depende de fonte com o caractere ▶).
class SetaMenu extends Control:
	func _draw() -> void:
		var p := PackedVector2Array([Vector2(0, -10), Vector2(16, 0), Vector2(0, 10)])
		draw_colored_polygon(p, Color(0, 0, 0, 0.7))
		draw_colored_polygon(PackedVector2Array([Vector2(1, -8), Vector2(13, 0), Vector2(1, 8)]), EstiloUI.VERDE)
