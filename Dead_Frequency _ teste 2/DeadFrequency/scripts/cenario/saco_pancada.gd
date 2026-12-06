class_name SacoPancada
extends StaticBody2D
## Saco de pancada pendurado no piso.
## - A origem do nó fica 6 px atrás do ponto do chão embaixo do saco (Y-sort): quem está
##   ao lado do saco, batendo nele, é desenhado na frente. Fora isso,
##   quem está mais ao fundo passa por trás e quem está mais à frente passa na frente.
## - A colisão (Colisao) é só uma faixa no chão, como os pés das personagens.
## - A Hurtbox (camada hurtbox_inimigo) recebe socos e chutes: o saco balança para longe de quem bateu.
## - Esbarrar andando balança um pouco; esbarrar correndo balança mais (Lutador chama esbarrar()).

## Graus de balanço por ponto de dano do golpe.
@export var graus_por_dano: float = 0.35
## Limites do balanço de um golpe (graus).
@export var graus_minimo: float = 2.0
@export var graus_maximo: float = 6.0

@export_group("Esbarrão")
## Graus de balanço quando alguém esbarra andando / correndo.
@export var graus_andando: float = 1.0
@export var graus_correndo: float = 3.5
## Tempo mínimo entre dois esbarrões (encostado no saco não fica empurrando todo quadro).
@export var intervalo_esbarrao: float = 0.8

@onready var balanco: Node2D = $Balanco
@onready var hurtbox: Hurtbox = $Hurtbox

var _espera_esbarrao := 0.0


func _ready() -> void:
	hurtbox.dono = self
	hurtbox.golpe_recebido.connect(_ao_receber_golpe)


func _physics_process(delta: float) -> void:
	_espera_esbarrao = maxf(_espera_esbarrao - delta, 0.0)


func _ao_receber_golpe(dados: DadosAtaque, hitbox: Hitbox) -> void:
	var graus := clampf(dados.dano * graus_por_dano, graus_minimo, graus_maximo)
	balanco.empurrar(graus * _lado_longe_de(hitbox.dono))


## Alguém trombou no saco com esta velocidade (antes da colisão).
func esbarrar(quem: Node2D, velocidade: Vector2, correndo: bool) -> void:
	if _espera_esbarrao > 0.0 or absf(velocidade.x) < 20.0:
		return
	# Só conta se estava indo NA DIREÇÃO do saco.
	if signf(velocidade.x) != _lado_longe_de(quem):
		return
	_espera_esbarrao = intervalo_esbarrao
	balanco.empurrar((graus_correndo if correndo else graus_andando) * _lado_longe_de(quem))


## +1 se o saco deve ir para a direita (quem empurra está à esquerda), -1 ao contrário.
func _lado_longe_de(quem: Node2D) -> float:
	if quem == null:
		return 1.0
	var lado := signf(global_position.x - quem.global_position.x)
	return lado if lado != 0.0 else 1.0
