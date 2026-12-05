class_name Hurtbox
extends Area2D
## Área que recebe golpes. O dono (personagem ou inimigo) escuta o sinal e aplica
## dano, reação, contra-ataque etc. — a Hurtbox só avisa.

signal golpe_recebido(dados: DadosAtaque, hitbox: Hitbox)

## Nó dono. A profundidade (Y no chão) dele é usada pela Hitbox.
@export var dono: Node2D
## Desligue para invencibilidade (esquiva, levantar do chão...).
@export var vulneravel: bool = true


func _ready() -> void:
	monitoring = false


func receber_golpe(dados: DadosAtaque, hitbox: Hitbox) -> void:
	if vulneravel:
		golpe_recebido.emit(dados, hitbox)
