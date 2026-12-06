class_name RegrasCombate
extends Resource
## Números do combate (HP, parry, KI, score, combo, tempo). Valores iniciais do pacote
## de HUD (HUD/README.md) — ajustáveis após playtest, sem mexer no código.
## Crie um .tres com este script para ter regras diferentes por fase/modo.

@export_group("Máximos")
@export var hp_max: int = 100
@export var parry_max: int = 100
@export var ki_max: int = 100

@export_group("Dano recebido")
@export var dano_soco_fraco: int = 3
@export var dano_soco_forte: int = 6
@export var dano_chute_fraco: int = 4
@export var dano_chute_forte: int = 9
@export var dano_arremesso: int = 10
## HP devolvido por um alimento.
@export var cura_alimento: int = 25

@export_group("Parry")
## Janela do parry (s). Mecânica independente do medidor: o parry comum NÃO exige barra cheia.
@export_range(0.016, 0.5, 0.001, "suffix:s") var janela_parry: float = 0.1
@export var parry_perfeito_ganho: int = 20
@export var parry_perfeito_ki: int = 10
@export var parry_perfeito_score: int = 250
@export var defesa_comum_ganho: int = 5
@export var falha_parry_perda: int = 15
## Custo do contra-ataque especial (gasta a barra de parry).
@export var custo_contra_ataque: int = 50
## KI gasto pelo counter attack (parry perfeito: segura o braço/perna e devolve um golpe único).
## Sem esse KI, o parry perfeito continua valendo, mas sem o counter.
@export var ki_contra_ataque: int = 30
## KI gasto pela provocação (tecla Y). Sem KI, não provoca.
@export var ki_provocar: int = 15

@export_group("Ataque")
@export var ki_soco_fraco: int = 5
@export var ki_soco_forte: int = 8
@export var ki_chute_fraco: int = 10
@export var ki_chute_forte: int = 10
@export var score_por_acerto: int = 100
@export var ki_inimigo_derrotado: int = 15
@export var score_inimigo_derrotado: int = 500
@export var custo_especial: int = 50
@export var custo_supremo: int = 100
## Sem novo acerto por este tempo, o combo zera.
@export_range(0.1, 10.0, 0.05, "suffix:s") var combo_expira: float = 1.5

@export_group("Tempo")
## Contagem regressiva do modo arcade, por seção.
@export var tempo_arcade: int = 180
## Contagem regressiva da seção de chefe.
@export var tempo_chefe: int = 99
## Bônus ao concluir a seção: pontos × segundos inteiros restantes (uma vez).
@export var bonus_por_segundo: int = 10

@export_group("Alertas")
## HP igual ou abaixo disto (e acima de 0) é crítico.
@export var hp_critico: int = 25
## Segundos restantes iguais ou abaixo disto são tempo crítico.
@export var tempo_critico: int = 10
