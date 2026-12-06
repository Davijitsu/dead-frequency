class_name DadosAtaque
extends Resource
## Descrição de um golpe. Um arquivo .tres por golpe (resources/ataques/).
## A personagem lê estes dados; hitbox, dano, hitstop, som e combos vêm daqui,
## então novos golpes não exigem mudar o código da máquina de estados.

## Nome legível (debug / interface).
@export var nome: String = ""
## Animação do SpriteFrames tocada por este golpe.
@export var animacao: StringName = &""
## Quadros (índices da animação) em que a hitbox fica ativa.
@export var quadros_ativos: PackedInt32Array = PackedInt32Array()
## Área da hitbox em pixels, relativa aos pés, com a personagem olhando para a DIREITA
## (tamanho 1.0; a perspectiva e o espelhamento são aplicados por código).
@export var area: Rect2 = Rect2(20, -150, 60, 40)
## Diferença máxima de profundidade (Y no chão) para o golpe acertar alguém — essencial em 2.5D.
@export var alcance_profundidade: float = 18.0

## Tipo do golpe para as regras do HUD (KI ganho ao acertar, dano quando o alvo é o jogador).
enum Categoria { SOCO_FRACO, SOCO_FORTE, CHUTE_FRACO, CHUTE_FORTE, ARREMESSO }
@export var categoria: Categoria = Categoria.SOCO_FRACO

@export_group("Efeito no alvo")
@export var dano: int = 10
## Empurrão aplicado ao alvo (x para frente, y = altura para lançar no ar).
@export var knockback: Vector2 = Vector2(60, 0)
## Congelamento da imagem ao acertar, em segundos.
@export_range(0.0, 0.3, 0.005, "suffix:s") var hitstop: float = 0.06

@export_group("Fluxo")
## A partir deste quadro o golpe pode ser cancelado no próximo (combos). -1 = nunca.
@export var cancelar_a_partir_do_quadro: int = -1
## Golpe aéreo (só pode ser usado no ar).
@export var aereo: bool = false

@export_group("Som")
@export var som_golpe: AudioStream
@export var som_acerto: AudioStream
