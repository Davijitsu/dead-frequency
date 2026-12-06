extends Control
## Introdução da história (linhas surgindo com fade) e card do capítulo.
## Enter: primeiro completa o texto; depois avança. Escape volta para a seleção.

const CABECALHO := ["NOVEMBER 17, 1995", "SANTA BRASA, BRAZIL"]
const PARAGRAFOS := [
	"For seven years, the city kept its secrets.",
	"Tonight, a mysterious radio transmission\nwill bring the past back to life.",
	"Four names. One forgotten incident.",
	"And a signal that was never meant to be heard.",
]
const CAPITULO := "CHAPTER 01"
const TITULO_CAPITULO := "THE LAST BROADCAST"

## Segundos entre uma linha e a próxima.
@export var intervalo_linhas: float = 1.1
## Duração do fade de cada linha.
@export var fade_linha: float = 0.7
## Transmissão de rádio (baixa) que toca quando aparece a linha com "radio transmission".
@export var som_radio: AudioStream = preload("res://assets/audio/ambiente/radio_transmissao.wav")
@export var volume_radio_db: float = -18.0
const GATILHO_RADIO := "radio transmission"

var _radio: AudioStreamPlayer
var _linha_radio: CanvasItem

enum Fase { HISTORIA, CAPITULO }

var _fase := Fase.HISTORIA
var _linhas: Array[CanvasItem] = []
var _sequencia: Tween
var _texto_completo := false
var _prompt: Control
var _camada_historia: Control
var _camada_capitulo: Control
var _tempo := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := TextureRect.new()
	fundo.texture = load("res://assets/ui/story_background.png")
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	_camada_historia = Control.new()
	_camada_historia.set_anchors_preset(Control.PRESET_FULL_RECT)
	_camada_historia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_camada_historia)

	var y := 62.0
	for t in CABECALHO:
		var l := EstiloUI.label(t, EstiloUI.terminal(), 30, EstiloUI.LARANJA)
		EstiloUI.contorno(l, 4)
		l.position = Vector2(82, y)
		_adicionar_linha(l)
		y += 36.0
	var traco := TracoVermelho.new()
	traco.position = Vector2(80, 150)
	_adicionar_linha(traco)
	y = 180.0
	for p in PARAGRAFOS:
		var l := EstiloUI.label(p, EstiloUI.terminal(), 21, EstiloUI.CREME)
		EstiloUI.contorno(l, 4)
		l.position = Vector2(84, y)
		l.add_theme_constant_override(&"line_spacing", 4)
		if GATILHO_RADIO in p:
			_linha_radio = l
		_adicionar_linha(l)
		y += 72.0 if "\n" in p else 46.0

	_camada_capitulo = _montar_capitulo()
	_camada_capitulo.modulate.a = 0.0
	_camada_capitulo.visible = false
	add_child(_camada_capitulo)

	_prompt = _montar_prompt()
	add_child(_prompt)
	_prompt.modulate.a = 0.0

	add_child(LinhasDeVarredura.new())
	_radio = AudioStreamPlayer.new()
	_radio.stream = som_radio
	_radio.volume_db = -60.0
	add_child(_radio)
	Jogo.cena_saindo.connect(_ao_sair)
	_iniciar_texto()


func _adicionar_linha(item: CanvasItem) -> void:
	item.modulate.a = 0.0
	_camada_historia.add_child(item)
	_linhas.append(item)


func _iniciar_texto() -> void:
	_sequencia = create_tween()
	_sequencia.tween_interval(0.4)
	for item in _linhas:
		if item == _linha_radio:
			_sequencia.tween_callback(_tocar_radio)
		_sequencia.tween_property(item, "modulate:a", 1.0, fade_linha)
		_sequencia.tween_interval(intervalo_linhas - fade_linha * 0.5)
	_sequencia.tween_callback(_mostrar_prompt)


func _completar_texto() -> void:
	if _sequencia:
		_sequencia.kill()
	for item in _linhas:
		item.modulate.a = 1.0
	_tocar_radio()  # pulou o texto: a linha do rádio apareceu agora
	_mostrar_prompt()


func _mostrar_prompt() -> void:
	_texto_completo = true
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.3)


func _process(delta: float) -> void:
	_tempo += delta
	if _texto_completo:
		_prompt.modulate.a = 0.55 + 0.45 * absf(sin(_tempo * 2.6))


func _unhandled_input(evento: InputEvent) -> void:
	if Jogo.em_transicao or not evento.is_pressed() or evento.is_echo():
		return
	if evento.is_action(&"menu_confirmar"):
		_avancar()
	elif evento.is_action(&"menu_voltar"):
		Jogo.trocar_cena(Jogo.CENA_SELECAO)
	else:
		return
	get_viewport().set_input_as_handled()


func _avancar() -> void:
	if not _texto_completo:
		_completar_texto()
		return
	match _fase:
		Fase.HISTORIA:
			_ir_para_capitulo()
		Fase.CAPITULO:
			Jogo.trocar_cena(Jogo.CENA_ACADEMIA, 0.6)


func _ir_para_capitulo() -> void:
	_fase = Fase.CAPITULO
	_texto_completo = false
	_prompt.modulate.a = 0.0
	_camada_capitulo.visible = true
	var t := create_tween()
	t.tween_property(_camada_historia, "modulate:a", 0.0, 0.5)
	t.tween_property(_camada_capitulo, "modulate:a", 1.0, 0.6)
	t.tween_interval(0.6)
	t.tween_callback(_mostrar_prompt)


func _montar_capitulo() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var escuro := ColorRect.new()
	escuro.color = Color(0.03, 0.01, 0.01, 0.82)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(escuro)

	var cap := EstiloUI.label(CAPITULO, EstiloUI.titulo(), 34, EstiloUI.LARANJA.lightened(0.25))
	EstiloUI.contorno(cap, 5)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.position = Vector2(0, 92)
	cap.size = Vector2(960, 44)
	c.add_child(cap)

	var tracos := TracosCapitulo.new()
	c.add_child(tracos)

	var titulo := EstiloUI.label(TITULO_CAPITULO, EstiloUI.titulo(), 76, EstiloUI.VERMELHO)
	EstiloUI.contorno(titulo, 8, Color(0.1, 0, 0, 0.9))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.position = Vector2(0, 160)
	titulo.size = Vector2(960, 100)
	c.add_child(titulo)

	var onda := OndaRadio.new()
	onda.position = Vector2(120, 300)
	onda.size = Vector2(720, 120)
	c.add_child(onda)
	return c


func _montar_prompt() -> Control:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override(&"separation", 8)
	for parte in [["PRESS", EstiloUI.CREME], ["ENTER", EstiloUI.VERDE], ["TO CONTINUE", EstiloUI.CREME]]:
		var l := EstiloUI.label(parte[0], EstiloUI.terminal(), 19, parte[1])
		EstiloUI.contorno(l, 4)
		caixa.add_child(l)
	caixa.position = Vector2(612, 468)
	return caixa


# ============================================================================ peças visuais

class TracoVermelho extends Control:
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 520, 4), EstiloUI.VERMELHO)
		for i in 26:
			draw_rect(Rect2(520 + i * 4, 1, 2, 2), Color(EstiloUI.VERMELHO, 1.0 - i / 26.0))


class TracosCapitulo extends Control:
	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for lado: int in [-1, 1]:
			var cx := 480.0 + lado * 110.0
			draw_line(Vector2(cx, 114), Vector2(cx + lado * 200, 114), EstiloUI.LARANJA, 3.0)


## Forma de onda de rádio animada.
class OndaRadio extends Control:
	var _t := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var meio := size.y * 0.5
		var n := 120
		for i in n:
			var x := i * size.x / n
			var u := float(i) / n
			var envelope := pow(sin(u * PI), 1.5)
			var ruido := absf(sin(i * 12.9898 + _t * 9.0) * cos(i * 4.1 + _t * 5.3))
			var pico := 1.0 if (i + int(_t * 20.0)) % 37 == 0 else 0.0
			var h := (4.0 + ruido * 34.0 + pico * 40.0) * envelope
			var cor := Color(EstiloUI.VERMELHO, 0.35 + 0.65 * envelope)
			draw_line(Vector2(x, meio - h), Vector2(x, meio + h), cor, 2.0)
		draw_line(Vector2(0, meio), Vector2(size.x, meio), Color(EstiloUI.VERMELHO, 0.4), 1.0)


## Linhas de varredura discretas (TV/CRT) por cima de tudo.
class LinhasDeVarredura extends Control:
	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for y in range(0, 540, 3):
			draw_line(Vector2(0, y), Vector2(960, y), Color(0, 0, 0, 0.16), 1.0)


## Liga a transmissão de rádio (uma vez), subindo devagar até o volume baixo.
func _tocar_radio() -> void:
	if _radio == null or _radio.stream == null or _radio.playing:
		return
	_radio.volume_db = -40.0
	_radio.play()
	_fade_radio(volume_radio_db, 1.0)


func _fade_radio(alvo_db: float, tempo: float, parar := false) -> void:
	if _radio == null or not _radio.playing:
		return
	var t := create_tween()
	t.tween_property(_radio, "volume_db", alvo_db, tempo)
	if parar:
		t.tween_callback(_radio.stop)


## Saindo da história: a transmissão some junto com o fade.
func _ao_sair(_caminho: String) -> void:
	_fade_radio(-60.0, 0.35, true)


func _exit_tree() -> void:
	if Jogo.cena_saindo.is_connected(_ao_sair):
		Jogo.cena_saindo.disconnect(_ao_sair)
