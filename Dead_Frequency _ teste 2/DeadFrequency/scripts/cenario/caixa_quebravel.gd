class_name CaixaQuebravel
extends Plataforma
## Caixa de madeira: dá para subir nela pulando (é uma Plataforma) e quebrar com golpes.
## - Origem do nó = ponto do chão no meio da borda de baixo da frente (Y-sort).
## - Cada golpe treme a caixa e mostra uma rachadura maior; no último ela desmonta
##   (sequência de quebra), deixa de ser plataforma e de bloquear, e quem está em cima cai.
## - Os pedaços ficam no chão um tempo, piscam e somem.

signal quebrou

## Golpes até quebrar.
@export var golpes_para_quebrar: int = 3
## Quadros mostrados a cada golpe antes de quebrar (índices da sequência, 0 = inteira).
@export var quadros_dano: PackedInt32Array = PackedInt32Array([3, 4])
## Primeiro quadro da sequência de quebra (vai até o último).
@export var primeiro_quadro_quebra: int = 5
@export var fps_quebra: float = 14.0
## Segundos com os pedaços no chão antes de piscar; segundos piscando antes de sumir.
@export var tempo_destrocos: float = 2.5
@export var tempo_piscando: float = 1.0
@export var som_batida: AudioStream = preload("res://assets/audio/cenario/caixa_batendo.mp3")
@export var som_quebra: AudioStream = preload("res://assets/audio/cenario/caixa_quebrando.mp3")
## Item que sai de dentro quando quebra (ex.: coxinha). Vazio = caixa sem nada.
@export var item_dentro: PackedScene

const QUADROS := "res://assets/backgrounds/caixa/caixa_%02d.png"
const TOTAL_QUADROS := 12

@onready var sprite: Sprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox

var golpes := 0
var quebrada := false
var _texturas: Array[Texture2D] = []
var _x_base := 0.0
var _tween: Tween
var _som: AudioStreamPlayer


func _ready() -> void:
	super._ready()
	for i in TOTAL_QUADROS:
		_texturas.append(load(QUADROS % (i + 1)) as Texture2D)
	sprite.texture = _texturas[0]
	_x_base = sprite.position.x
	hurtbox.dono = self
	hurtbox.golpe_recebido.connect(_ao_receber_golpe)
	add_to_group(&"quebraveis")  # inimigo arremessado também bate (levar_golpe)
	_som = AudioStreamPlayer.new()
	add_child(_som)


func _ao_receber_golpe(_dados: DadosAtaque, hitbox: Hitbox) -> void:
	levar_golpe(hitbox.dono if hitbox else null)


## Um golpe na caixa (soco, chute ou um corpo arremessado em cima dela): racha mais
## um pouco; no último golpe que faltava, quebra.
func levar_golpe(de: Node2D) -> void:
	if quebrada:
		return
	golpes += 1
	if golpes >= golpes_para_quebrar:
		_quebrar()
		return
	var i := mini(golpes - 1, quadros_dano.size() - 1)
	if i >= 0:
		sprite.texture = _texturas[quadros_dano[i]]
	_tremer(3.0 * _lado_longe_de(de))
	_tocar_som(som_batida, randf_range(0.93, 1.07))


func _quebrar() -> void:
	quebrada = true
	quebrou.emit()
	remove_from_group(&"plataformas")  # quem está em cima cai (Lutador._atualizar_plataformas)
	($Colisao as CollisionPolygon2D).set_deferred(&"disabled", true)
	hurtbox.set_deferred(&"monitorable", false)
	var sombra := get_node_or_null(^"Sombra") as CanvasItem
	if sombra:
		sombra.visible = false
	z_index = -1  # pedaços no chão ficam embaixo de todo mundo
	_tocar_som(som_quebra, 1.0)
	_soltar_item()
	var t := create_tween()
	for q in range(primeiro_quadro_quebra, TOTAL_QUADROS):
		t.tween_callback(func() -> void: sprite.texture = _texturas[q])
		t.tween_interval(1.0 / fps_quebra)
	t.tween_interval(tempo_destrocos)
	var piscadas := int(tempo_piscando * 7.0)
	for k in piscadas:
		t.tween_callback(func() -> void: sprite.visible = not sprite.visible)
		t.tween_interval(tempo_piscando / piscadas)
	t.tween_callback(queue_free)


func _soltar_item() -> void:
	if item_dentro == null or get_parent() == null:
		return
	var item := item_dentro.instantiate() as Node2D
	item.position = position
	get_parent().add_child.call_deferred(item)


func _tremer(px: float) -> void:
	if _tween:
		_tween.kill()
	sprite.position.x = _x_base
	_tween = create_tween()
	_tween.tween_property(sprite, "position:x", _x_base + px, 0.04)
	_tween.tween_property(sprite, "position:x", _x_base - px * 0.5, 0.06)
	_tween.tween_property(sprite, "position:x", _x_base, 0.06)


func _lado_longe_de(quem: Node2D) -> float:
	if quem == null:
		return 1.0
	var lado := signf(global_position.x - quem.global_position.x)
	return lado if lado != 0.0 else 1.0


func _tocar_som(som: AudioStream, tom: float) -> void:
	if som == null:
		return
	_som.stream = som
	_som.pitch_scale = tom
	_som.play()
