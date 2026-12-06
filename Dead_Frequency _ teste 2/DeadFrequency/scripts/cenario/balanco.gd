extends Node2D
## Balanço leve de um objeto pendurado (ex.: saco de pancada).
## O nó fica no ponto onde a corrente prende no teto; o desenho fica pendurado abaixo dele.
## empurrar() soma um balanço extra que vai morrendo (reação a um golpe).

## Inclinação máxima para cada lado, em graus.
@export_range(0.0, 10.0, 0.1) var amplitude_graus: float = 1.2
## Tempo de uma ida e volta completa, em segundos.
@export_range(0.5, 10.0, 0.1) var periodo: float = 3.2
## Começa em um ponto diferente do ciclo (0..1), para vários sacos não balançarem juntos.
@export_range(0.0, 1.0, 0.01) var fase: float = 0.0

@export_group("Reação a golpes")
## Tempo de uma ida e volta do balanço causado por um golpe (pêndulo pesado = mais lento).
@export_range(0.3, 5.0, 0.05) var periodo_golpe: float = 1.4
## Em quantos segundos o balanço do golpe cai para ~37%.
@export_range(0.1, 5.0, 0.05) var amortecimento: float = 0.9

var _tempo := 0.0
var _empurrao_graus := 0.0   # amplitude atual do balanço extra (com sinal = lado)
var _tempo_empurrao := 0.0


func _ready() -> void:
	_tempo = fase * periodo


## Empurra o objeto: graus > 0 joga a parte de baixo para a direita, graus < 0 para a esquerda.
func empurrar(graus: float) -> void:
	# Soma ao que ainda resta do empurrão anterior, sem passar de 3x o novo.
	var restante := _empurrao_atual()
	_empurrao_graus = clampf(restante + graus, -absf(graus) * 3.0, absf(graus) * 3.0)
	_tempo_empurrao = 0.0


func _process(delta: float) -> void:
	_tempo += delta
	_tempo_empurrao += delta
	# Rotação positiva no Godot gira no sentido horário: a parte de baixo vai para a ESQUERDA.
	# Por isso o empurrão entra com sinal trocado.
	rotation = deg_to_rad(amplitude_graus * sin(TAU * _tempo / periodo) - _empurrao_atual())


func _empurrao_atual() -> float:
	if _empurrao_graus == 0.0:
		return 0.0
	# Começa em zero e sai para o lado do empurrão (seno), morrendo aos poucos.
	return _empurrao_graus * exp(-_tempo_empurrao / amortecimento) * sin(TAU * _tempo_empurrao / periodo_golpe)
