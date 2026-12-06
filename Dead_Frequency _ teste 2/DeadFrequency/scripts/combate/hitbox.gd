class_name Hitbox
extends Area2D
## Área que causa dano. Fica desligada e só é ligada nos quadros ativos de um golpe.
## Acerta cada Hurtbox no máximo uma vez por golpe e respeita a profundidade (2.5D).

signal acertou(hurtbox: Hurtbox, dados: DadosAtaque)
## O alvo defendeu (ou estava invulnerável): não conta como acerto.
signal bloqueado(hurtbox: Hurtbox, dados: DadosAtaque)

## Nó dono (a personagem). Usado para não acertar a si mesmo e para ler a profundidade.
@export var dono: Node2D

var dados: DadosAtaque
var _ja_acertados: Array[Hurtbox] = []
@onready var _forma: CollisionShape2D = $Forma


func _ready() -> void:
	monitorable = false
	area_entered.connect(_ao_entrar)
	desligar()


## Começa um golpe novo (zera quem já foi acertado).
func iniciar_golpe(novos_dados: DadosAtaque) -> void:
	dados = novos_dados
	_ja_acertados.clear()
	var r := dados.area
	(_forma.shape as RectangleShape2D).size = r.size
	_forma.position = r.get_center()


func ligar() -> void:
	if dados == null:
		return
	_forma.set_deferred(&"disabled", false)
	monitoring = true
	# Quem já está dentro da área quando liga também conta.
	for a in get_overlapping_areas():
		_ao_entrar(a)


func desligar() -> void:
	_forma.set_deferred(&"disabled", true)
	monitoring = false


func esta_ligada() -> bool:
	return monitoring


func _ao_entrar(area: Area2D) -> void:
	var alvo := area as Hurtbox
	if alvo == null or dados == null or alvo.dono == dono or _ja_acertados.has(alvo):
		return
	if dono and alvo.dono and absf(alvo.dono.global_position.y - dono.global_position.y) > dados.alcance_profundidade:
		return  # mesma altura na tela, mas em outra faixa de profundidade
	_ja_acertados.append(alvo)
	if alvo.receber_golpe(dados, self):
		acertou.emit(alvo, dados)
	else:
		bloqueado.emit(alvo, dados)
