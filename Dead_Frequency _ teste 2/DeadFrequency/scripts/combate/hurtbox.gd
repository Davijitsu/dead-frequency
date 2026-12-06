class_name Hurtbox
extends Area2D
## Área que recebe golpes. O dono (personagem ou inimigo) escuta o sinal e aplica
## dano, reação, contra-ataque etc. — a Hurtbox só avisa.
## Defesa: se `defesa` (Callable(dados, hitbox) -> bool) devolver true, o golpe foi bloqueado:
## sai golpe_bloqueado em vez de golpe_recebido, e a Hitbox não conta como acerto.

signal golpe_recebido(dados: DadosAtaque, hitbox: Hitbox)
signal golpe_bloqueado(dados: DadosAtaque, hitbox: Hitbox)

## Nó dono. A profundidade (Y no chão) dele é usada pela Hitbox.
@export var dono: Node2D
## Desligue para invencibilidade (esquiva, levantar do chão...).
@export var vulneravel: bool = true
## Decide se o golpe é bloqueado (o dono define). Vazio = nunca bloqueia.
var defesa: Callable


func _ready() -> void:
	monitoring = false


## Devolve true se o golpe entrou (acerto confirmado).
func receber_golpe(dados: DadosAtaque, hitbox: Hitbox) -> bool:
	if not vulneravel:
		return false
	if defesa.is_valid() and defesa.call(dados, hitbox):
		golpe_bloqueado.emit(dados, hitbox)
		return false
	golpe_recebido.emit(dados, hitbox)
	return true
