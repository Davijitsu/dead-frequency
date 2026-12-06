class_name MenuPausa
extends CanvasLayer
## Menu de pausa da fase. Enter abre: a fase congela e fica em tons de cinza.
## ↑/↓ navegam, Enter confirma, Esc volta ao jogo.
##   RESUME    → continua a fase
##   SAVE GAME → grava o progresso (Jogo.salvar_jogo) e mostra "GAME SAVED"
##   EXIT GAME → volta ao menu principal
##
## As três imagens (uma por opção selecionada) ficam em assets/ui/pausa/.

signal salvar_pedido

enum Opcao { RESUME, SAVE, EXIT }

const TEXTURAS := [
	preload("res://assets/ui/pausa/pause_resume.png"),
	preload("res://assets/ui/pausa/pause_save.png"),
	preload("res://assets/ui/pausa/pause_exit.png"),
]

const SHADER_CINZA := """
shader_type canvas_item;
uniform sampler2D tela : hint_screen_texture, filter_nearest;
uniform float brilho = 0.62;
void fragment() {
	vec3 c = texture(tela, SCREEN_UV).rgb;
	float cinza = dot(c, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(vec3(cinza * brilho), 1.0);
}
"""

var aberto := false
var _opcao := Opcao.RESUME
var _cinza: ColorRect
var _painel: TextureRect
var _aviso: Label
var _tween_aviso: Tween


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS

	_cinza = ColorRect.new()
	_cinza.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cinza.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER_CINZA
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_cinza.material = mat
	add_child(_cinza)

	_painel = TextureRect.new()
	_painel.texture = TEXTURAS[0]
	_painel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_painel.position = Vector2((960 - 482) / 2.0, (540 - 424) / 2.0)
	_painel.size = Vector2(482, 424)
	_painel.pivot_offset = _painel.size / 2.0
	add_child(_painel)

	_aviso = EstiloUI.label("GAME SAVED", EstiloUI.terminal(), 18, EstiloUI.VERDE)
	EstiloUI.contorno(_aviso, 4)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.position = Vector2(0, 492)
	_aviso.size = Vector2(960, 26)
	_aviso.modulate.a = 0.0
	add_child(_aviso)

	visible = false


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_pressed() or evento.is_echo() or Jogo.em_transicao:
		return
	if not aberto:
		if evento.is_action(&"menu_confirmar"):
			abrir()
			get_viewport().set_input_as_handled()
		return
	if evento.is_action(&"ui_up") or evento.is_action(&"mover_cima"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_opcao - 1, 0, 3))
	elif evento.is_action(&"ui_down") or evento.is_action(&"mover_baixo"):
		Jogo.tocar_menu_mudar()
		_selecionar(wrapi(_opcao + 1, 0, 3))
	elif evento.is_action(&"menu_confirmar"):
		Jogo.tocar_menu_selecionar()
		_confirmar()
	elif evento.is_action(&"menu_voltar"):
		fechar()
	get_viewport().set_input_as_handled()


func abrir() -> void:
	aberto = true
	visible = true
	get_tree().paused = true
	_selecionar(Opcao.RESUME)
	_painel.scale = Vector2(0.92, 0.92)
	_painel.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(_painel, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_painel, "modulate:a", 1.0, 0.1)


func fechar() -> void:
	aberto = false
	visible = false
	_aviso.modulate.a = 0.0
	get_tree().paused = false


func _selecionar(o: int) -> void:
	_opcao = o as Opcao
	_painel.texture = TEXTURAS[_opcao]


func _confirmar() -> void:
	match _opcao:
		Opcao.RESUME:
			fechar()
		Opcao.SAVE:
			salvar_pedido.emit()
		Opcao.EXIT:
			aberto = false
			Jogo.trocar_cena(Jogo.CENA_MENU)  # a cortina cobre a fase ainda pausada e cinza


## A fase chama depois de gravar: mostra o resultado embaixo do painel.
func mostrar_aviso(texto: String, ok: bool = true) -> void:
	_aviso.text = texto
	_aviso.add_theme_color_override(&"font_color", EstiloUI.VERDE if ok else EstiloUI.VERMELHO)
	if _tween_aviso:
		_tween_aviso.kill()
	_aviso.modulate.a = 1.0
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(1.4)
	_tween_aviso.tween_property(_aviso, "modulate:a", 0.0, 0.4)
