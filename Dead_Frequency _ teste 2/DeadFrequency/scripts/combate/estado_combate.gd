class_name EstadoCombate
extends Node
## Estado único de gameplay da tentativa: HP, parry, KI, score, combo e tempo.
## Só guarda números e aplica as regras (RegrasCombate); não desenha nada.
## O HUD apenas OBSERVA os sinais daqui. Quem joga (lutador, inimigos, itens, fase)
## chama os métodos registrar_* / receber_* / gastar_* quando o evento acontece de fato.
##
## O relógio usa o delta da simulação (_physics_process): congela com a árvore pausada
## (menu de pausa), durante a troca de cena (Jogo.em_transicao) e com `tempo_parado`.

## Qualquer valor mudou (o HUD redesenha).
signal mudou
signal acerto_confirmado(pontos: int)
signal parry_perfeito_feito
signal dano_recebido(quantidade: int)
signal derrota
signal tempo_esgotado
signal bonus_concedido(pontos: int)

enum Modo {
	HISTORIA,       ## sem contagem regressiva
	ARCADE,         ## contagem regressiva por seção (chefe: tempo_chefe)
	SOBREVIVENCIA,  ## tempo crescente
	TREINAMENTO,    ## sem limite
}

@export var regras: RegrasCombate
@export var modo: Modo = Modo.TREINAMENTO
## Seção de chefe (arcade usa regras.tempo_chefe).
@export var secao_chefe: bool = false

var hp: int
var parry: int
var ki: int
var score: int
var combo: int
## Arcade: segundos restantes. Sobrevivência: segundos decorridos. Outros modos: 0.
var tempo: float
## Para o relógio (transições da fase, cutscenes…). A pausa da árvore já para sozinha.
var tempo_parado := false
## A tentativa acabou (HP 0 ou tempo esgotado): nada mais muda até reiniciar().
var encerrado := false
var bonus_ja_concedido := false

var _tempo_desde_acerto := 0.0


func _ready() -> void:
	if regras == null:
		regras = RegrasCombate.new()
	reiniciar()


## Começa uma tentativa nova com os valores iniciais.
func reiniciar() -> void:
	if regras == null:
		regras = RegrasCombate.new()
	hp = regras.hp_max
	parry = 0
	ki = 0
	score = 0
	combo = 0
	_tempo_desde_acerto = 0.0
	tempo_parado = false
	encerrado = false
	bonus_ja_concedido = false
	match modo:
		Modo.ARCADE:
			tempo = float(regras.tempo_chefe if secao_chefe else regras.tempo_arcade)
		_:
			tempo = 0.0
	mudou.emit()


func mudar_modo(novo: Modo, chefe: bool = false) -> void:
	modo = novo
	secao_chefe = chefe
	reiniciar()


## O modo tem relógio na tela?
func tem_relogio() -> bool:
	return modo == Modo.ARCADE or modo == Modo.SOBREVIVENCIA


# --------------------------------------------------------------------------- tempo

func _physics_process(delta: float) -> void:
	var jogo := get_node_or_null(^"/root/Jogo")
	if jogo and jogo.em_transicao:
		return
	avancar(delta)


## Avança o relógio e a expiração do combo. Chamado pela simulação (ou por testes).
func avancar(delta: float) -> void:
	if encerrado or delta <= 0.0:
		return
	if combo > 0:
		_tempo_desde_acerto += delta
		if _tempo_desde_acerto >= regras.combo_expira:
			combo = 0
			mudou.emit()
	if tempo_parado:
		return
	match modo:
		Modo.ARCADE:
			var antes := ceili(tempo)
			tempo = maxf(tempo - delta, 0.0)
			if tempo <= 0.0:
				encerrado = true
				combo = 0
				mudou.emit()
				tempo_esgotado.emit()
			elif ceili(tempo) != antes:
				mudou.emit()
		Modo.SOBREVIVENCIA:
			var antes := floori(tempo)
			tempo += delta
			if floori(tempo) != antes:
				mudou.emit()


## Seção concluída: concede (uma vez) o bônus de 10 × segundos inteiros restantes
## e congela o relógio. Devolve os pontos concedidos (0 se já concedido / sem contagem).
func concluir_secao() -> int:
	tempo_parado = true
	if encerrado or bonus_ja_concedido or modo != Modo.ARCADE:
		return 0
	bonus_ja_concedido = true
	var pontos := floori(tempo) * regras.bonus_por_segundo
	_somar_score(pontos)
	mudou.emit()
	bonus_concedido.emit(pontos)
	return pontos


# --------------------------------------------------------------------------- ataque

## Golpe do jogador CONFIRMADO no alvo (nunca chame para golpe no ar/sem contato).
## Cada golpe chega aqui uma vez por alvo (a Hitbox já ignora repetições).
func registrar_acerto(categoria: DadosAtaque.Categoria) -> void:
	if encerrado:
		return
	_somar_ki(_ki_do_golpe(categoria))
	_somar_score(regras.score_por_acerto)
	combo += 1
	_tempo_desde_acerto = 0.0
	mudou.emit()
	acerto_confirmado.emit(regras.score_por_acerto)


func registrar_inimigo_derrotado() -> void:
	if encerrado:
		return
	_somar_ki(regras.ki_inimigo_derrotado)
	_somar_score(regras.score_inimigo_derrotado)
	mudou.emit()


## Gasta KI se houver saldo. Devolve false (sem gastar nada) se não houver.
func gastar_ki(custo: int) -> bool:
	if encerrado or custo < 0 or ki < custo:
		return false
	ki -= custo
	mudou.emit()
	return true


func usar_especial() -> bool:
	return gastar_ki(regras.custo_especial)


func usar_supremo() -> bool:
	return gastar_ki(regras.custo_supremo)


func _ki_do_golpe(categoria: DadosAtaque.Categoria) -> int:
	match categoria:
		DadosAtaque.Categoria.SOCO_FRACO: return regras.ki_soco_fraco
		DadosAtaque.Categoria.SOCO_FORTE: return regras.ki_soco_forte
		DadosAtaque.Categoria.CHUTE_FRACO: return regras.ki_chute_fraco
		DadosAtaque.Categoria.CHUTE_FORTE: return regras.ki_chute_forte
	return 0


# --------------------------------------------------------------------------- parry
# A janela de parry (regras.janela_parry) é decidida pela mecânica de defesa, não aqui;
# estes métodos só recebem o resultado. O parry comum nunca depende da barra.

func registrar_parry_perfeito() -> void:
	if encerrado:
		return
	_somar_parry(regras.parry_perfeito_ganho)
	_somar_ki(regras.parry_perfeito_ki)
	_somar_score(regras.parry_perfeito_score)
	mudou.emit()
	parry_perfeito_feito.emit()


func registrar_defesa_comum() -> void:
	if encerrado:
		return
	_somar_parry(regras.defesa_comum_ganho)
	mudou.emit()


func registrar_falha_parry() -> void:
	if encerrado:
		return
	_somar_parry(-regras.falha_parry_perda)
	mudou.emit()


## Gasta a barra de parry no contra-ataque especial. Devolve false sem saldo.
## Os pontos do contra-ataque só entram se ele acertar (registrar_acerto).
func gastar_contra_ataque() -> bool:
	if encerrado or parry < regras.custo_contra_ataque:
		return false
	parry -= regras.custo_contra_ataque
	mudou.emit()
	return true


# --------------------------------------------------------------------------- dano / cura

## O jogador levou um golpe desta categoria (dano das regras, não do DadosAtaque).
## `fator`: DEFENSE do lutador (menor que 1 = mais resistente).
func receber_golpe(categoria: DadosAtaque.Categoria, fator: float = 1.0) -> void:
	receber_dano(maxi(1, roundi(_dano_da_categoria(categoria) * fator)))


func receber_dano(quantidade: int) -> void:
	if encerrado or quantidade <= 0:
		return
	hp = clampi(hp - quantidade, 0, regras.hp_max)
	combo = 0  # receber dano quebra o combo
	mudou.emit()
	dano_recebido.emit(quantidade)
	if hp == 0:
		encerrado = true
		derrota.emit()


func curar(quantidade: int) -> void:
	if encerrado or quantidade <= 0:
		return
	hp = clampi(hp + quantidade, 0, regras.hp_max)
	mudou.emit()


func comer_alimento() -> void:
	curar(regras.cura_alimento)


func _dano_da_categoria(categoria: DadosAtaque.Categoria) -> int:
	match categoria:
		DadosAtaque.Categoria.SOCO_FRACO: return regras.dano_soco_fraco
		DadosAtaque.Categoria.SOCO_FORTE: return regras.dano_soco_forte
		DadosAtaque.Categoria.CHUTE_FRACO: return regras.dano_chute_fraco
		DadosAtaque.Categoria.CHUTE_FORTE: return regras.dano_chute_forte
		DadosAtaque.Categoria.ARREMESSO: return regras.dano_arremesso
	return 0


# --------------------------------------------------------------------------- auxiliares

func _somar_ki(q: int) -> void:
	ki = clampi(ki + q, 0, regras.ki_max)


func _somar_parry(q: int) -> void:
	parry = clampi(parry + q, 0, regras.parry_max)


## Score nunca diminui.
func _somar_score(q: int) -> void:
	if q > 0:
		score += q


func hp_critico() -> bool:
	return hp > 0 and hp <= regras.hp_critico


func tempo_critico() -> bool:
	return modo == Modo.ARCADE and not encerrado and ceili(tempo) <= regras.tempo_critico


func ki_maximo() -> bool:
	return ki >= regras.ki_max
