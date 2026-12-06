extends Node
## Autoload "Jogo": estado global simples e troca de cena com fade.
## Use Jogo.trocar_cena("res://...") em vez de get_tree().change_scene_to_file().

signal cena_trocada(caminho: String)
## Começou a troca para `caminho` (a trilha sonora já começa a mudar durante o fade).
signal cena_saindo(caminho: String)

const CENA_MENU := "res://scenes/ui/menu_principal.tscn"
const CENA_SELECAO := "res://scenes/ui/selecao_personagem.tscn"
const CENA_HISTORIA := "res://scenes/ui/historia.tscn"
const CENA_ACADEMIA := "res://scenes/main/academia.tscn"

## Nome do lutador escolhido na seleção (ex.: "AKEMI SATO").
var lutador_escolhido: String = ""
## Verdadeiro durante o fade; as telas ignoram comandos enquanto isso.
var em_transicao := false

var _cortina: ColorRect

## Sons dos menus. Tocam aqui (autoload) para não cortarem na troca de cena nem na pausa.
@export var som_menu_mudar: AudioStream = preload("res://assets/audio/ui/menu_mudar.mp3")
@export var som_menu_selecionar: AudioStream = preload("res://assets/audio/ui/menu_selecionar.mp3")
var _som_menu: AudioStreamPlayer


## Trocou de opção num menu.
func tocar_menu_mudar() -> void:
	_tocar_menu(som_menu_mudar)


## Confirmou uma opção num menu.
func tocar_menu_selecionar() -> void:
	_tocar_menu(som_menu_selecionar)


func _tocar_menu(som: AudioStream) -> void:
	if som == null or _som_menu == null:
		return
	_som_menu.stream = som
	_som_menu.play()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_som_menu = AudioStreamPlayer.new()
	_som_menu.name = "SomMenu"
	add_child(_som_menu)
	var camada := CanvasLayer.new()
	camada.layer = 100
	add_child(camada)
	_cortina = ColorRect.new()
	_cortina.color = Color.BLACK
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.modulate.a = 0.0
	camada.add_child(_cortina)


## Arquivo do jogo salvo (no Windows: %APPDATA%/Godot/app_userdata/<projeto>/savegame.json).
const ARQUIVO_SAVE := "user://savegame.json"


## Grava o progresso. `dados` vem da fase (lutador, posição…); a data é acrescentada aqui.
func salvar_jogo(dados: Dictionary) -> bool:
	dados["salvo_em"] = Time.get_datetime_string_from_system()
	var f := FileAccess.open(ARQUIVO_SAVE, FileAccess.WRITE)
	if f == null:
		push_warning("Não foi possível salvar: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(dados, "\t"))
	return true


## Lê o jogo salvo ({} se não houver).
func carregar_jogo() -> Dictionary:
	if not FileAccess.file_exists(ARQUIVO_SAVE):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO_SAVE))
	return d if d is Dictionary else {}


func trocar_cena(caminho: String, duracao: float = 0.35) -> void:
	if em_transicao:
		return
	em_transicao = true
	cena_saindo.emit(caminho)
	_cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_cortina, "modulate:a", 1.0, duracao)
	await t.finished
	get_tree().change_scene_to_file(caminho)
	get_tree().paused = false  # saindo do menu de pausa, a cena nova começa rodando
	await get_tree().process_frame
	await get_tree().process_frame
	cena_trocada.emit(caminho)
	var t2 := create_tween()
	t2.tween_property(_cortina, "modulate:a", 0.0, duracao)
	await t2.finished
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	em_transicao = false
