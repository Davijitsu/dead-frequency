class_name BonecoTreino
extends StaticBody2D
## Boneco de treino de madeira (fixo no chão).
## - Origem do nó = ponto do chão no centro da base (Y-sort): quem está mais ao fundo
##   passa por trás, quem está mais à frente passa na frente.
## - A colisão (Colisao) é só a pegada da base no chão.
## - A Hurtbox (camada hurtbox_inimigo) recebe socos e chutes: o boneco treme um pouco
##   para longe de quem bateu e pisca. Esbarrar correndo também faz tremer de leve.

## Pixels de tremida por ponto de dano do golpe.
@export var tremida_por_dano: float = 0.35
@export var tremida_minima: float = 2.0
@export var tremida_maxima: float = 5.0
## Duração da tremida (s).
@export var duracao: float = 0.28
## Tremida ao esbarrar correndo (px). Andando não treme.
@export var tremida_esbarrao: float = 1.5
@export var intervalo_esbarrao: float = 0.8

@onready var sprite: Sprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox

var _x_base := 0.0
var _tween: Tween
var _espera_esbarrao := 0.0


func _ready() -> void:
	_x_base = sprite.position.x
	hurtbox.dono = self
	hurtbox.golpe_recebido.connect(_ao_receber_golpe)


func _physics_process(delta: float) -> void:
	_espera_esbarrao = maxf(_espera_esbarrao - delta, 0.0)


func _ao_receber_golpe(dados: DadosAtaque, hitbox: Hitbox) -> void:
	var px := clampf(dados.dano * tremida_por_dano, tremida_minima, tremida_maxima)
	_tremer(px * _lado_longe_de(hitbox.dono if hitbox else null))
	sprite.modulate = Color(1.6, 1.4, 1.2)
	var t := create_tween()
	t.tween_interval(0.05)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.12)


## Chamado pelo Lutador quando tromba no boneco.
func esbarrar(quem: Node2D, velocidade: Vector2, correndo: bool) -> void:
	if not correndo or _espera_esbarrao > 0.0 or absf(velocidade.x) < 20.0:
		return
	if signf(velocidade.x) != _lado_longe_de(quem):
		return
	_espera_esbarrao = intervalo_esbarrao
	_tremer(tremida_esbarrao * _lado_longe_de(quem))


## Vai para o lado do golpe e volta balançando, cada vez menos.
func _tremer(px: float) -> void:
	if _tween:
		_tween.kill()
	sprite.position.x = _x_base
	_tween = create_tween()
	var passo := duracao / 4.0
	_tween.tween_property(sprite, "position:x", _x_base + px, passo * 0.6)
	_tween.tween_property(sprite, "position:x", _x_base - px * 0.5, passo)
	_tween.tween_property(sprite, "position:x", _x_base + px * 0.25, passo)
	_tween.tween_property(sprite, "position:x", _x_base, passo)


func _lado_longe_de(quem: Node2D) -> float:
	if quem == null:
		return 1.0
	var lado := signf(global_position.x - quem.global_position.x)
	return lado if lado != 0.0 else 1.0
