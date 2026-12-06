extends Control
## Seleção de lutador. Esquerda/Direita navegam, Enter confirma (só personagem jogável), Escape volta.
## Ordem, stats e disponibilidade vêm de assets/ui/fighters.json.

const DADOS := "res://assets/ui/fighters.json"
## Lutadores com gameplay pronto nesta build. "demo": true no JSON sem estar aqui = TEMPORARILY UNAVAILABLE.
const JOGAVEIS := ["AKEMI SATO", "DAVI SILVA"]

const CARTA := Vector2(212, 318)
const CARTA_Y := 80.0
const CARTA_X0 := 32.0
const CARTA_ESPACO := 16.0

var _lutadores: Array = []
var _ordem_stats: Array = []
var _cartas: Array[CartaLutador] = []
var _indice := 0
var _info_nome: Label
var _info_idade: Label
var _info_stats: BarrasStats
var _aviso: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
	_lutadores = dados.fighters
	_ordem_stats = dados.stat_order

	var fundo := TextureRect.new()
	fundo.texture = load("res://assets/ui/select_background.png")
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	add_child(TituloSelecao.new())

	for i in _lutadores.size():
		var carta := CartaLutador.new()
		carta.configurar(_lutadores[i], _estado_de(_lutadores[i]))
		carta.position = Vector2(CARTA_X0 + i * (CARTA.x + CARTA_ESPACO), CARTA_Y)
		carta.size = CARTA
		add_child(carta)
		_cartas.append(carta)

	var painel := PainelInfo.new()
	painel.position = Vector2(32, 410)
	painel.size = Vector2(896, 116)
	add_child(painel)

	_info_nome = EstiloUI.label("", EstiloUI.titulo(), 38, EstiloUI.VERMELHO)
	EstiloUI.contorno(_info_nome, 6)
	_info_nome.position = Vector2(56, 420)
	add_child(_info_nome)
	_info_idade = EstiloUI.label("", EstiloUI.interface(), 17, EstiloUI.CREME)
	_info_idade.position = Vector2(60, 476)
	add_child(_info_idade)

	_info_stats = BarrasStats.new()
	_info_stats.position = Vector2(420, 418)
	_info_stats.size = Vector2(490, 104)
	add_child(_info_stats)

	_aviso = EstiloUI.label("", EstiloUI.interface(), 15, EstiloUI.AMBAR)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aviso.position = Vector2(260, 222)
	_aviso.size = Vector2(440, 34)
	var caixa_aviso := StyleBoxFlat.new()
	caixa_aviso.bg_color = Color(0.05, 0.02, 0.01, 0.92)
	caixa_aviso.border_color = EstiloUI.AMBAR
	caixa_aviso.set_border_width_all(2)
	_aviso.add_theme_stylebox_override(&"normal", caixa_aviso)
	_aviso.modulate.a = 0.0
	add_child(_aviso)

	_indice = maxi(0, _indice_jogavel())
	_selecionar(_indice)


## "jogavel", "temporario" (demo, mas sem gameplay ainda) ou "bloqueado" (fora da demo).
func _estado_de(l: Dictionary) -> String:
	if not l.get("demo", false):
		return "bloqueado"
	return "jogavel" if JOGAVEIS.has(l.name) else "temporario"


## Começa no último lutador escolhido; senão, no primeiro jogável.
func _indice_jogavel() -> int:
	for i in _lutadores.size():
		if _lutadores[i].name == Jogo.lutador_escolhido and _estado_de(_lutadores[i]) == "jogavel":
			return i
	for i in _lutadores.size():
		if _estado_de(_lutadores[i]) == "jogavel":
			return i
	return 0


func _unhandled_input(evento: InputEvent) -> void:
	if Jogo.em_transicao or not evento.is_pressed() or evento.is_echo():
		return
	if evento.is_action(&"ui_left") or evento.is_action(&"mover_esquerda"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_indice - 1, 0, _lutadores.size()))
	elif evento.is_action(&"ui_right") or evento.is_action(&"mover_direita"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_indice + 1, 0, _lutadores.size()))
	elif evento.is_action(&"menu_confirmar"):
		Jogo.tocar_menu_selecionar()
		_confirmar()
	elif evento.is_action(&"menu_voltar"):
		Jogo.trocar_cena(Jogo.CENA_MENU)
	else:
		return
	get_viewport().set_input_as_handled()


func _selecionar(i: int) -> void:
	_indice = i
	for j in _cartas.size():
		_cartas[j].selecionada = j == i
	var l: Dictionary = _lutadores[i]
	_info_nome.text = l.name
	var linha := "AGE: %d" % int(l.age)
	if l.has("height_m"):
		linha += "   |   HT: %.2f m" % float(l.height_m)
	_info_idade.text = linha
	_info_stats.definir(_ordem_stats, l.stats)
	_aviso.modulate.a = 0.0


func _confirmar() -> void:
	var l: Dictionary = _lutadores[_indice]
	match _estado_de(l):
		"jogavel":
			Jogo.lutador_escolhido = l.name
			_cartas[_indice].confirmar()
			await get_tree().create_timer(0.35).timeout
			Jogo.trocar_cena(Jogo.CENA_HISTORIA)
		"temporario":
			_avisar("%s IS TEMPORARILY UNAVAILABLE" % l.name)
		_:
			_avisar("%s IS NOT AVAILABLE IN DEMO" % l.name)


func _avisar(texto: String) -> void:
	_aviso.text = texto
	_aviso.modulate.a = 1.0
	_cartas[_indice].tremer()
	var t := create_tween()
	t.tween_interval(1.2)
	t.tween_property(_aviso, "modulate:a", 0.0, 0.4)


# ============================================================================ peças visuais

## Título "CHOOSE YOUR FIGHTER" com traços vermelhos dos lados.
class TituloSelecao extends Control:
	func _ready() -> void:
		position = Vector2.ZERO
		size = Vector2(960, 80)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := EstiloUI.label("CHOOSE YOUR FIGHTER", EstiloUI.titulo(), 40, EstiloUI.CREME)
		EstiloUI.contorno(l, 7)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 14)
		l.size = Vector2(960, 50)
		add_child(l)

	func _draw() -> void:
		for lado: int in [-1, 1]:
			var cx := 480.0 + lado * 250.0
			var pts := PackedVector2Array([
				Vector2(cx, 36), Vector2(cx + lado * 190, 34), Vector2(cx + lado * 196, 40), Vector2(cx + lado * 6, 42)])
			draw_colored_polygon(pts, EstiloUI.VERMELHO)


## Carta com retrato, nome, estilo e selo de disponibilidade.
class CartaLutador extends Control:
	var selecionada := false:
		set(v):
			selecionada = v
			queue_redraw()
			if _retrato:
				var alvo := 1.0 if v else 0.82
				if _estado == "bloqueado":
					alvo *= 0.55
				_retrato.modulate = Color(alvo, alvo, alvo)
	var _estado := "jogavel"
	var _retrato: TextureRect
	var _pulso := 0.0

	func configurar(l: Dictionary, estado: String) -> void:
		_estado = estado
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		_retrato = TextureRect.new()
		_retrato.texture = load("res://assets/ui/" + l.portrait)
		_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_retrato.position = Vector2(6, 6)
		_retrato.size = Vector2(200, 226)
		_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if estado == "bloqueado":
			_retrato.self_modulate = Color(0.75, 0.75, 0.75)
		add_child(_retrato)

		var faixa := ColorRect.new()
		faixa.color = Color(0.06, 0.03, 0.025, 0.92)
		faixa.position = Vector2(6, 226)
		faixa.size = Vector2(200, 86)
		add_child(faixa)

		var cor_nome := EstiloUI.CREME if estado != "bloqueado" else EstiloUI.CINZA
		var nome := EstiloUI.label(l.name, EstiloUI.titulo(), 21, cor_nome)
		EstiloUI.contorno(nome, 4)
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.position = Vector2(0, 228)
		nome.size = Vector2(212, 28)
		add_child(nome)

		var estilo := EstiloUI.label(l.style, EstiloUI.interface(), 13, EstiloUI.CREME_ESCURO)
		estilo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		estilo.position = Vector2(0, 257)
		estilo.size = Vector2(212, 18)
		add_child(estilo)

		var textos := {"jogavel": "PLAYABLE IN DEMO", "temporario": "TEMPORARILY UNAVAILABLE", "bloqueado": "NOT AVAILABLE IN DEMO"}
		var cores := {"jogavel": EstiloUI.VERDE, "temporario": EstiloUI.AMBAR, "bloqueado": Color("e0584a")}
		var selo := EstiloUI.label(textos[estado], EstiloUI.interface(), 10 if estado == "temporario" else 11, cores[estado])
		selo.clip_text = true
		selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		selo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		selo.position = Vector2(20, 282)
		selo.size = Vector2(172, 22)
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = Color(0, 0, 0, 0.6)
		caixa.border_color = cores[estado]
		caixa.set_border_width_all(1)
		selo.add_theme_stylebox_override(&"normal", caixa)
		add_child(selo)

		if estado == "bloqueado":
			var cadeado := Cadeado.new()
			cadeado.position = Vector2(106, 150)
			add_child(cadeado)

	func _process(delta: float) -> void:
		if selecionada:
			_pulso += delta
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.05, 0.03, 0.02, 0.9))
		# Moldura
		if selecionada:
			var brilho := 0.6 + 0.4 * sin(_pulso * 5.0)
			var verde := EstiloUI.VERDE
			verde.a = 0.35 * brilho
			draw_rect(r.grow(-1), verde, false, 7.0)
			draw_rect(r.grow(-3), EstiloUI.VERDE, false, 3.0)
		else:
			draw_rect(r.grow(-2), EstiloUI.MOLDURA, false, 3.0)
		draw_rect(r.grow(-6), Color(0, 0, 0, 0.8), false, 1.0)

	func tremer() -> void:
		var x := position.x
		var t := create_tween()
		for d in [6.0, -6.0, 4.0, -4.0, 0.0]:
			t.tween_property(self, "position:x", x + d, 0.035)

	func confirmar() -> void:
		var t := create_tween()
		t.tween_property(self, "modulate", Color(1.6, 1.6, 1.6), 0.08)
		t.tween_property(self, "modulate", Color.WHITE, 0.2)


class Cadeado extends Control:
	func _draw() -> void:
		draw_rect(Rect2(-26, -26, 52, 52), Color(0, 0, 0, 0.55))
		draw_arc(Vector2(0, -6), 9, PI, TAU, 16, EstiloUI.CREME, 4.0)
		draw_rect(Rect2(-13, -6, 26, 20), EstiloUI.CREME)
		draw_rect(Rect2(-2, 0, 4, 8), Color(0.1, 0.05, 0.04))


## Painel de baixo (fundo + moldura).
class PainelInfo extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, EstiloUI.PAINEL)
		draw_rect(r.grow(-2), EstiloUI.MOLDURA, false, 3.0)
		draw_rect(r.grow(-6), Color(0, 0, 0, 0.8), false, 1.0)
		# Pincelada vermelha atrás do nome
		draw_colored_polygon(PackedVector2Array([Vector2(14, 14), Vector2(350, 10), Vector2(340, 62), Vector2(10, 66)]),
			Color(EstiloUI.VERMELHO_ESCURO, 0.55))
		draw_line(Vector2(372, 14), Vector2(372, size.y - 14), Color(EstiloUI.MOLDURA, 0.8), 2.0)


## Barras segmentadas dos atributos (0–10).
class BarrasStats extends Control:
	const LINHA := 20.0
	var _nomes: Array = []
	var _valores: Array = []
	var _mostrado: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func definir(nomes: Array, valores: Array) -> void:
		_nomes = nomes
		_valores = valores
		if _mostrado.size() != valores.size():
			_mostrado = []
			for v in valores:
				_mostrado.append(0.0)
		for i in valores.size():
			create_tween().tween_method(_animar.bind(i), float(_mostrado[i]), float(valores[i]), 0.25)

	func _animar(x: float, i: int) -> void:
		_mostrado[i] = x
		queue_redraw()

	func _draw() -> void:
		var fonte := EstiloUI.interface()
		for i in _nomes.size():
			var y := i * LINHA
			draw_string(fonte, Vector2(0, y + 15), _nomes[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, EstiloUI.CREME)
			var v: float = _mostrado[i] if i < _mostrado.size() else 0.0
			for s in 10:
				var r := Rect2(120 + s * 25, y + 4, 22, 12)
				draw_rect(r, Color(0.15, 0.1, 0.08))
				var preench := clampf(v - s, 0.0, 1.0)
				if preench > 0.0:
					draw_rect(Rect2(r.position, Vector2(r.size.x * preench, r.size.y)), EstiloUI.AMBAR)
					draw_rect(Rect2(r.position, Vector2(r.size.x * preench, 3)), Color(1, 0.85, 0.5, 0.8))
			draw_string(fonte, Vector2(380, y + 15), "%d/10" % int(_valores[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, EstiloUI.CREME)
