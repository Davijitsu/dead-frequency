extends Node
## Autoload "Jogo": estado global simples e troca de cena com fade.
## Use Jogo.trocar_cena("res://...") em vez de get_tree().change_scene_to_file().

signal cena_trocada(caminho: String)

const CENA_MENU := "res://scenes/ui/menu_principal.tscn"
const CENA_SELECAO := "res://scenes/ui/selecao_personagem.tscn"
const CENA_HISTORIA := "res://scenes/ui/historia.tscn"
const CENA_ACADEMIA := "res://scenes/main/academia.tscn"

## Nome do lutador escolhido na seleção (ex.: "AKEMI SATO").
var lutador_escolhido: String = ""
## Verdadeiro durante o fade; as telas ignoram comandos enquanto isso.
var em_transicao := false

var _cortina: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var camada := CanvasLayer.new()
	camada.layer = 100
	add_child(camada)
	_cortina = ColorRect.new()
	_cortina.color = Color.BLACK
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.modulate.a = 0.0
	camada.add_child(_cortina)


func trocar_cena(caminho: String, duracao: float = 0.35) -> void:
	if em_transicao:
		return
	em_transicao = true
	_cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_cortina, "modulate:a", 1.0, duracao)
	await t.finished
	get_tree().change_scene_to_file(caminho)
	await get_tree().process_frame
	await get_tree().process_frame
	cena_trocada.emit(caminho)
	var t2 := create_tween()
	t2.tween_property(_cortina, "modulate:a", 0.0, duracao)
	await t2.finished
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	em_transicao = false
