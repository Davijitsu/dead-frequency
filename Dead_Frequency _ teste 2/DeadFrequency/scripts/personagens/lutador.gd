class_name Lutador
extends CharacterBody2D
## Lutador jogável (Akemi Sato, Davi Silva…) — movimento 2.5D, pulo, golpes no chão e no ar.
## Cada personagem é uma cena própria (scenes/personagens/) com este script, o seu SpriteFrames
## e os seus DadosAtaque. Golpe sem DadosAtaque (null) simplesmente não existe para aquele lutador.
##
## Soco alternado: se `ataque_soco_2` existir, apertar soco de novo (ou segurar) alterna
## soco 1 / soco 2 (ex.: jab de esquerda e direto de direita do Davi).
## Chute alternado: o mesmo com `ataque_chute_2` (ex.: chute de direita e de esquerda da Akemi).
##
## Coordenadas:
##  - position (do nó)  = ponto da personagem NO PISO. Colisão, Y-sort e perspectiva usam este ponto.
##  - altura            = altura do pulo acima do piso (px). Só o desenho e as caixas de combate sobem;
##                        a sombra e a colisão dos pés ficam no chão.
##  - piso              = altura do chão embaixo dos pés: 0 no piso, >0 em cima de uma plataforma
##                        (ex.: banco; nós do grupo "plataformas", ver scripts/cenario/plataforma.gd).
##                        Parado em cima dela, altura == piso; ao sair pela borda, cai.
##
## Máquina de estados: cada estado tem _entrar_<estado>() (opcional) e _estado_<estado>(delta).
## Troque de estado sempre por _mudar_estado().

signal estado_mudou(anterior: Estado, novo: Estado)
signal ataque_iniciado(dados: DadosAtaque)
signal golpe_acertou(hurtbox: Hurtbox, dados: DadosAtaque)
signal aterrissou
## Defendeu um golpe; `tempo_na_guarda` = segundos desde que levantou a guarda (parry perfeito).
signal golpe_bloqueado(dados: DadosAtaque, tempo_na_guarda: float)
## Levou um golpe (sem defender).
signal atingido(dados: DadosAtaque)
## Comeu um alimento (ItemComida); `cura` = HP a devolver.
signal comeu(cura: int)
## Counter attack começou (parry perfeito com KI): segurou o braço/perna de `alvo`.
signal contra_ataque_iniciado(alvo: Node2D)
## Provocou (tecla Y); `irritados` = quantos inimigos caíram na provocação.
signal provocou(irritados: int)

enum Estado { IDLE, WALK, COMBAT_IDLE, JUMP, PUNCH, KICK, FLYING_PUNCH, FLYING_KICK, LANDING, BLOCK, HURT, GRAB, GRAB_HOLD, GRAB_END, THROW, AGARRADA, CAIDA, LEVANTANDO,
	CONTRA_SEGURA, CONTRA_GOLPE, PROVOCANDO }

const ANIM_BLOCK := &"block"          # levanta a guarda e segura no último quadro
const ANIM_BLOCK_END := &"block_end"  # abaixa a guarda
const ACAO_BLOQUEAR := &"bloquear"
const ANIM_GRAB := &"grab"            # estica os braços para agarrar
const ANIM_GRAB_HOLD := &"grab_hold"  # segurando o oponente
const ANIM_GRAB_END := &"grab_end"    # errou / soltou: volta à guarda
const ANIM_THROW := &"throw"          # arremesso (soco enquanto segura)
const ANIM_HURT_HEAD := &"hurt_head"    # apanhou no rosto (soco)
const ANIM_HURT_BODY := &"hurt_body"    # apanhou no corpo (chute)
const ANIM_FALL := &"fall"              # vai ao chão e fica deitada
const ANIM_GET_UP_STRONG := &"get_up_strong"  # levanta com muita energia (salto)
const ANIM_GET_UP_TIRED := &"get_up_tired"    # levanta cansada, devagar
const ACAO_AGARRAR := &"agarrar"
const ACAO_PROVOCAR := &"provocar"
const ANIM_TAUNT := &"taunt"            # provocação: sorteia taunt_0, taunt_1… (sem nenhuma: idle + "COME ON!")
const ANIM_COUNTER_HOLD := &"counter_hold"  # percebe o golpe e segura o braço/perna

const ANIM_IDLE := &"idle"
const ANIM_COMBAT_IDLE := &"combat_idle"
const ANIM_WALK := &"walk"
const ANIM_RUN := &"run"
const ANIM_JUMP := &"jump"
const ANIM_LANDING := &"landing"

const ACAO_PULAR := &"pular"
const ACAO_SOCO := &"soco"
const ACAO_CHUTE := &"chute"

@export_group("Movimento")
## Velocidade de caminhada, em px/s (no tamanho 1.0).
@export_range(10.0, 600.0, 1.0, "suffix:px/s") var velocidade_movimento: float = 190.0
## Velocidade da corrida (toque duplo para os lados), em px/s.
@export_range(10.0, 900.0, 1.0, "suffix:px/s") var velocidade_corrida: float = 340.0
## Tempo máximo entre os dois toques para começar a correr.
@export_range(0.1, 0.6, 0.01, "suffix:s") var janela_toque_duplo: float = 0.28
## Fator da velocidade vertical (profundidade). Beat 'em ups costumam usar menos que 1.
@export_range(0.1, 1.0, 0.05) var fator_profundidade: float = 0.7
## Quão rápido ela atinge a velocidade (maior = mais seco).
@export_range(1.0, 60.0, 0.5) var aceleracao: float = 18.0
## Quão rápido ela freia ao começar um golpe no chão.
@export_range(1.0, 80.0, 0.5) var frenagem_golpe: float = 30.0

@export_group("Pulo")
## Altura máxima do pulo, em px (tamanho 1.0).
@export_range(20.0, 400.0, 1.0, "suffix:px") var altura_pulo: float = 120.0
## Tempo total no ar (subida + descida).
@export_range(0.2, 1.5, 0.01, "suffix:s") var tempo_no_ar: float = 0.62
## Agachamento antes de sair do chão (antecipação).
@export_range(0.0, 0.2, 0.005, "suffix:s") var agachamento_pulo: float = 0.05
## Controle horizontal no ar (0 = trajetória fixa, 1 = igual ao chão).
@export_range(0.0, 1.0, 0.05) var controle_aereo: float = 0.45

@export_group("Combate")
@export var ataque_soco: DadosAtaque
@export var ataque_chute: DadosAtaque
## Segundo soco da sequência. Vazio = o soco é sempre o mesmo.
@export var ataque_soco_2: DadosAtaque
## Tempo, depois de um soco acabar, em que o próximo ainda alterna (senão recomeça no soco 1).
@export_range(0.0, 2.0, 0.05, "suffix:s") var janela_alternar_soco: float = 0.45
## Segurar o botão de soco repete os socos alternados (só quando existe ataque_soco_2).
@export var segurar_repete_soco: bool = true
## Segundo chute da sequência (ex.: chute de esquerda). Vazio = o chute é sempre o mesmo.
## Apertar chute de novo logo depois alterna chute 1 / chute 2 (mesma janela do soco).
@export var ataque_chute_2: DadosAtaque
@export var ataque_soco_voador: DadosAtaque
@export var ataque_chute_voador: DadosAtaque
## Soco no chão: com um oponente caído na frente, o soco vira este (golpe para baixo).
@export var ataque_soco_chao: DadosAtaque
## Alcance do soco no chão: à frente (px no tamanho 1.0) e diferença de profundidade.
@export var alcance_soco_chao: float = 210.0
@export var profundidade_soco_chao: float = 30.0
## Distância (px no tamanho 1.0) em que ela para para socar quem está caído.
@export var distancia_soco_chao: float = 130.0
## Pulo e soco para baixo no caído: alterna com o soco no chão.
@export var ataque_soco_chao_pulando: DadosAtaque
## Chute alto: com um oponente pulando/atacando pelo ar na frente, o chute vira este.
@export var ataque_chute_anti_aereo: DadosAtaque
@export var alcance_anti_aereo: float = 220.0
@export var profundidade_anti_aereo: float = 40.0
var _alvo_no_chao: Node2D
var _alvo_no_ar: Node2D
var _soco_chao_pulando_vez := false

@export_group("Agarrar")
## Agarrar (tecla U) e, segurando, soco = arremesso. Só quem tem a animação "grab".
@export var ataque_arremesso: DadosAtaque
## Alcance para agarrar: distância à frente (px no tamanho 1.0) e diferença de profundidade.
@export var alcance_agarrar: float = 95.0
@export var profundidade_agarrar: float = 16.0
## Distância em que o oponente fica seguro, à frente (px no tamanho 1.0).
@export var distancia_segurado: float = 62.0
## Segundos segurando sem arremessar até o oponente escapar.
@export var tempo_max_segurando: float = 1.6
## Quadro do arremesso em que o oponente bate no chão.
@export var quadro_impacto_arremesso: int = 5
var _agarrado: Node2D

@export_group("Apanhando")
## Agarrão do inimigo nela/nele: chance de pegar = base + por_dano × (vida perdida, 0..1)
## + por_golpe × golpes seguidos recebidos. Sobe menos que a do inimigo.
@export_range(0.0, 1.0, 0.05) var chance_ser_agarrado_base: float = 0.5
@export_range(0.0, 2.0, 0.05) var chance_ser_agarrado_por_dano: float = 0.4
@export_range(0.0, 1.0, 0.01) var chance_ser_agarrado_por_golpe: float = 0.08
## Pancada seguida: com tantos golpes sem respiro (menos de janela_golpes_seguidos entre
## um e outro) vai ao chão e levanta depois.
@export var golpes_para_cair: int = 3
@export var janela_golpes_seguidos: float = 1.4
var _golpes_seguidos := 0
var _ms_ultimo_dano := -100000

@export_group("Counter e provocação")
## Golpe do counter de soco (tecla de soco enquanto segura). Vazio = soco mais forte com dano de counter.
@export var ataque_contra_soco: DadosAtaque
## Golpe do counter de chute (tecla de chute enquanto segura). Vazio = chute com dano de counter.
@export var ataque_contra_chute: DadosAtaque
## Dano do counter provisório (quando não há DadosAtaque próprio).
@export var dano_contra_ataque: int = 24
## Segundos mínimos segurando o braço/perna antes do golpe (a pegada aparece).
@export_range(0.05, 1.0, 0.01, "suffix:s") var tempo_segurando_contra: float = 0.1
## Segundos para escolher soco ou chute. Sem escolha: soco se segurou o braço, chute se a perna.
@export_range(0.2, 2.0, 0.05, "suffix:s") var tempo_escolha_contra: float = 0.45
## Duração da provocação sem animação de taunt (com animação, dura o que ela dura).
## Vulnerável enquanto provoca.
@export_range(0.3, 2.0, 0.05, "suffix:s") var tempo_provocacao: float = 0.9
## A fase liga ao KI: chamado ao provocar; devolve false (sem KI) e a provocação não sai.
var pagar_provocacao: Callable
var _contra_alvo: Node2D
var _contra_dados: DadosAtaque
var _contra_acertou := false
var _contra_pela_perna := false
## Golpe escolhido durante a pegada: &"soco", &"chute" ou vazio (ainda não escolheu).
var _contra_escolha: StringName = &""
## Quem deu o último golpe defendido (para o counter saber quem segurar).
var ultimo_atacante_bloqueado: Node2D
var _provocou := false
## Comando apertado um pouco antes da hora é guardado por este tempo (input buffer).
@export_range(0.0, 0.4, 0.01, "suffix:s") var buffer_entrada: float = 0.12
## Golpe e Espaço "juntos": se o pulo vier até este tempo depois do golpe, vira golpe aéreo.
@export_range(0.0, 0.15, 0.005, "suffix:s") var janela_simultaneo: float = 0.07
## Segundos sem atacar (no chão) para sair do modo de combate.
@export_range(0.5, 30.0, 0.5, "suffix:s") var tempo_sair_combate: float = 5.0

@export_group("Perspectiva")
@export var usar_perspectiva: bool = true
## Y dos pés no ponto mais ao fundo do piso.
@export var y_fundo: float = 318.0
## Y dos pés no ponto mais à frente do piso.
@export var y_frente: float = 536.0
@export_range(0.3, 2.0, 0.01) var escala_fundo: float = 0.60
@export_range(0.3, 2.0, 0.01) var escala_frente: float = 1.08
## A velocidade também encolhe no fundo (passos menores de longe).
@export var velocidade_acompanha_escala: bool = true

@export_group("Animação")
@export_range(0.1, 4.0, 0.05) var velocidade_anim_idle: float = 1.0
## Ajuste fino do walk/run (1 = sincronizado com os pés).
@export_range(0.1, 4.0, 0.05) var velocidade_anim_walk: float = 1.0
## Multiplicador das animações de golpe e pulo.
@export_range(0.1, 4.0, 0.05) var velocidade_anim_golpes: float = 1.0
## Distância percorrida em uma volta da animação walk, no tamanho 1.0 (o quanto o pé de apoio anda no desenho).
@export_range(40.0, 400.0, 1.0, "suffix:px") var passada_ciclo: float = 140.0
## Distância de um ciclo da corrida, no tamanho 1.0.
@export_range(40.0, 600.0, 1.0, "suffix:px") var passada_ciclo_corrida: float = 300.0
## Ligado se o desenho original olha para a direita.
@export var sprite_olha_para_direita: bool = true

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sombra: Node2D = $Sombra
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox

## Sons do golpe (DadosAtaque.som_golpe ao começar, som_acerto ao acertar).
var _som_golpe: AudioStreamPlayer
var _som_acerto: AudioStreamPlayer

var estado: Estado = Estado.IDLE
var altura := 0.0           # acima do piso, em px
var piso := 0.0             # altura do chão embaixo dos pés (0 = piso, >0 = em cima de plataforma)
var _decolou := false       # neste pulo já saiu do chão (o impulso só acontece uma vez)
var vel_altura := 0.0       # px/s, positivo = subindo
var em_combate := false
var correndo := false
var olhando_esquerda := false

var _escala_atual := 1.0
var _tempo_no_estado := 0.0
var _tempo_sem_atacar := 0.0
var _anim_terminou := false
var _ataque_atual: DadosAtaque
var _ataque_aereo_usado := false
var _hitstop := 0.0
var _buffer := {}            # ação -> segundos restantes
var _tempo_ultimo_golpe_chao := -1.0
var _ultimo_toque_dir := 0
var _ultimo_toque_tempo := -10.0
var _hurtbox_base_y := 0.0
var _proximo_e_soco_2 := false  # alternância do soco
var _tempo_pos_soco := 99.0     # segundos desde o fim do último soco
var _proximo_e_chute_2 := false # alternância do chute
var _tempo_pos_chute := 99.0    # segundos desde o fim do último chute
var _baixando_guarda := false   # BLOCK: soltou o botão, tocando block_end
var _ultima_defesa := {}         # tipo ("soco"/"chute") → índice da última defesa usada
var _guarda_lida: DadosAtaque    # BLOCK: golpe do oponente para o qual a guarda já foi ajustada

## Guarda dinâmica: para cada tipo de golpe que vem, as poses "guarda_*" que servem
## (sorteia entre elas, sem repetir a anterior). Sem essas animações, fica no "block".
const GUARDAS := {
	"soco_alta": [&"guarda_soco_alta", &"guarda_soto_uke"],
	"soco_media": [&"guarda_soco_media", &"guarda_uchi_uke"],
	"soco_baixa": [&"guarda_soco_baixa", &"guarda_gedan"],
	"soco_forte": [&"guarda_soco_cruzada", &"guarda_uchi_uke", &"guarda_soco_media"],
	"chute_alta": [&"guarda_chute_alta", &"guarda_ushiro_geri"],
	"chute_media": [&"guarda_chute_media", &"guarda_mae_geri"],
	"chute_forte": [&"guarda_chute_lateral", &"guarda_yoko_geri", &"guarda_chute_alta"],
	"chute_baixa": [&"guarda_chute_baixa", &"guarda_kakato_geri"],
	"aereo_soco": [&"guarda_jodan", &"guarda_soco_cruzada"],
	"aereo_chute": [&"guarda_jodan", &"guarda_ushiro_geri"],
}
## Até onde (px no tamanho 1.0) ela enxerga o golpe vindo para ajeitar a guarda.
const ALCANCE_LER_GOLPE := 330.0
var _atordoado := 0.0           # HURT: segundos até voltar a se mexer

@export_group("Defesa")
## Segundos sem controle depois de levar um golpe.
@export_range(0.05, 1.0, 0.01, "suffix:s") var tempo_atordoado: float = 0.35

@export_group("Queda")
## Deitada no chão (s) antes de levantar.
@export var tempo_deitada: float = 0.6
## Empurrão para trás ao cair (px/s no tamanho 1.0).
@export var empurrao_queda: float = 170.0
## Com mais energia (fração da vida) que isto, levanta com o salto; com menos, levanta cansada.
@export_range(0.0, 1.0, 0.05) var energia_levantar_forte: float = 0.5

## Fração da vida (0..1) — a fase atualiza a partir do HUD.
var energia := 1.0
## Perdeu (vida 0): cai e não levanta mais.
var derrotada := false
var _quem_segura: Node2D
var _anim_dano: StringName = ANIM_HURT_HEAD
var _tempo_deitada := 0.0

@export_group("Ficha")
## Nome do lutador na tabela da seleção (assets/ui/fighters.json). Os 5 stats viram números
## de jogo, comparados com a Akemi (referência: o jogo foi ajustado com ela):
##  POWER → dano dos golpes; SPEED → velocidade de andar e correr; DEFENSE → dano recebido;
##  GRAPPLING → dano do arremesso e alcance do agarrão; TECHNIQUE → janela do parry perfeito.
## Vazio = não usa a tabela (valores do Inspector).
@export var ficha: String = ""
const TABELA_LUTADORES := "res://assets/ui/fighters.json"
## Stats da Akemi e os valores de jogo dela (velocidades e alcance do agarrão).
const FICHA_REFERENCIA := [7, 8, 9, 5, 10]
const VELOCIDADE_REFERENCIA := 228.0
const CORRIDA_REFERENCIA := 408.0
const ALCANCE_AGARRAR_REFERENCIA := 95.0
## Multiplicadores vindos da ficha (1.0 = como a Akemi).
var fator_dano := 1.0
var fator_defesa := 1.0
var fator_agarrao := 1.0
var fator_tecnica := 1.0
var stats: Array = []
## Empurrão ao levar golpe / ao defender (multiplica o knockback do golpe).
@export var fator_empurrao_recebido: float = 2.0
@export var fator_empurrao_defesa: float = 0.8

@export_group("Voz")
## Gritos ao golpear (kiai). Tocam só às vezes (sorteio + tempo mínimo) e nunca o mesmo
## duas vezes seguidas, para não ficar repetitivo. Vazio = calado.
@export var vozes_golpe: Array[AudioStream] = []
@export_range(0.0, 1.0, 0.05) var chance_voz_golpe: float = 0.35
## Segundos mínimos entre dois gritos.
@export var intervalo_voz_golpe: float = 1.6
## Depois de tantos golpes calada, o próximo grito é garantido (se o intervalo já passou).
@export var golpes_ate_voz_garantida: int = 5
## Variação aleatória do tom (+/-).
@export var variacao_tom_voz: float = 0.06
## Grito ao perder (toca uma vez, com eco).
@export var voz_derrota: AudioStream
const BUS_ECO := &"VozEco"
var _som_voz: AudioStreamPlayer
var _ultima_voz_ms := -100000
var _golpes_sem_voz := 0
var _ultima_voz := -1


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	sprite.animation_finished.connect(func() -> void: _anim_terminou = true)
	hitbox.dono = self
	hurtbox.dono = self
	hitbox.acertou.connect(_ao_acertar)
	hitbox.bloqueado.connect(func(_alvo: Hurtbox, _d: DadosAtaque) -> void: aplicar_hitstop(0.04))
	hurtbox.defesa = _defende
	hurtbox.golpe_recebido.connect(_ao_ser_atingido)
	_som_golpe = AudioStreamPlayer.new()
	_som_golpe.name = "SomGolpe"
	add_child(_som_golpe)
	_som_acerto = AudioStreamPlayer.new()
	_som_acerto.name = "SomAcerto"
	add_child(_som_acerto)
	_som_voz = AudioStreamPlayer.new()
	_som_voz.name = "SomVoz"
	add_child(_som_voz)
	_aplicar_ficha()
	_hurtbox_base_y = hurtbox.position.y
	_atualizar_perspectiva()
	_mudar_estado(Estado.IDLE)


func _physics_process(delta: float) -> void:
	if _hitstop > 0.0:
		_hitstop -= delta
		# Golpe apertado durante o congelamento fica guardado (ex.: escolher o golpe do counter).
		for acao in [ACAO_SOCO, ACAO_CHUTE]:
			if Input.is_action_just_pressed(acao):
				_buffer[acao] = buffer_entrada
		sprite.speed_scale = 0.0
		if _hitstop <= 0.0:
			_restaurar_velocidade_anim()
		return

	_ler_comandos(delta)
	_tempo_no_estado += delta
	_tempo_pos_soco = 0.0 if estado == Estado.PUNCH else _tempo_pos_soco + delta
	_tempo_pos_chute = 0.0 if estado == Estado.KICK else _tempo_pos_chute + delta

	match estado:
		Estado.IDLE, Estado.WALK, Estado.COMBAT_IDLE:
			_estado_chao(delta)
		Estado.PUNCH, Estado.KICK:
			_estado_golpe_chao(delta)
		Estado.JUMP:
			_estado_pulo(delta)
		Estado.FLYING_PUNCH, Estado.FLYING_KICK:
			_estado_golpe_aereo(delta)
		Estado.LANDING:
			_estado_aterrissagem(delta)
		Estado.BLOCK:
			_estado_bloqueio(delta)
		Estado.HURT:
			_estado_atingido(delta)
		Estado.GRAB:
			_estado_agarrar(delta)
		Estado.GRAB_HOLD:
			_estado_segurando(delta)
		Estado.GRAB_END:
			_estado_fim_agarrar(delta)
		Estado.THROW:
			_estado_arremesso(delta)
		Estado.AGARRADA:
			velocity = Vector2.ZERO
		Estado.CAIDA:
			_estado_caida(delta)
		Estado.LEVANTANDO:
			_estado_levantando(delta)
		Estado.CONTRA_SEGURA:
			_estado_contra_segura(delta)
		Estado.CONTRA_GOLPE:
			_estado_contra_golpe(delta)
		Estado.PROVOCANDO:
			_estado_provocando(delta)

	var vel_antes := velocity
	var pos_antes := global_position
	move_and_slide()
	_avisar_esbarroes(vel_antes)
	_atualizar_plataformas(pos_antes)
	_atualizar_modo_combate(delta)
	_atualizar_perspectiva()
	_atualizar_caixas_combate()


# --------------------------------------------------------------------------- comandos

func _direcao() -> Vector2:
	return Input.get_vector(&"mover_esquerda", &"mover_direita", &"mover_cima", &"mover_baixo")


func _ler_comandos(delta: float) -> void:
	for acao in _buffer.keys():
		_buffer[acao] -= delta
		if _buffer[acao] <= 0.0:
			_buffer.erase(acao)
	for acao in [ACAO_PULAR, ACAO_SOCO, ACAO_CHUTE, ACAO_AGARRAR, ACAO_PROVOCAR]:
		if Input.is_action_just_pressed(acao):
			_buffer[acao] = buffer_entrada
	# Durante um soco alternável, o próximo soco fica guardado até o quadro de emenda.
	if estado == Estado.PUNCH and ataque_soco_2 and Input.is_action_just_pressed(ACAO_SOCO):
		_buffer[ACAO_SOCO] = maxf(buffer_entrada, 0.35)
	if estado == Estado.KICK and ataque_chute_2 and Input.is_action_just_pressed(ACAO_CHUTE):
		_buffer[ACAO_CHUTE] = maxf(buffer_entrada, 0.35)
	_verificar_corrida()


func _tem(acao: StringName) -> bool:
	return _buffer.has(acao)


func _consumir(acao: StringName) -> void:
	_buffer.erase(acao)


## Toque duplo para a esquerda/direita liga a corrida enquanto segurar o mesmo lado.
func _verificar_corrida() -> void:
	var toque := 0
	if Input.is_action_just_pressed(&"mover_esquerda"):
		toque = -1
	elif Input.is_action_just_pressed(&"mover_direita"):
		toque = 1
	if toque != 0:
		var agora := Time.get_ticks_msec() / 1000.0
		if toque == _ultimo_toque_dir and agora - _ultimo_toque_tempo <= janela_toque_duplo:
			correndo = true
		_ultimo_toque_dir = toque
		_ultimo_toque_tempo = agora
	if correndo:
		var lado := signf(_direcao().x)
		if lado == 0.0 or int(lado) != _ultimo_toque_dir:
			correndo = false


# --------------------------------------------------------------------------- estados

func _mudar_estado(novo: Estado) -> void:
	var anterior := estado
	# Saiu do agarrão sem arremessar (apanhou, etc.): o oponente fica livre.
	if _agarrado and novo != Estado.GRAB_HOLD and novo != Estado.THROW:
		_soltar_agarrado()
	# Saiu de agarrada / caída / levantando: volta a colidir com quem a derrubou.
	var no_chao := [Estado.AGARRADA, Estado.CAIDA, Estado.LEVANTANDO]
	if _quem_segura and not novo in no_chao:
		_colidir_com(_quem_segura, true)
		_quem_segura = null
	# Saiu do counter antes do golpe (apanhou de outro, etc.): solta quem segurava.
	if _contra_alvo and novo != Estado.CONTRA_SEGURA and novo != Estado.CONTRA_GOLPE:
		_soltar_contra()
	# Durante o counter (cena curta) ninguém interrompe.
	hurtbox.vulneravel = not novo in no_chao and not novo in [Estado.CONTRA_SEGURA, Estado.CONTRA_GOLPE]
	estado = novo
	_tempo_no_estado = 0.0
	hitbox.desligar()
	match novo:
		Estado.IDLE:
			_tocar(ANIM_IDLE)
		Estado.COMBAT_IDLE:
			_tocar(ANIM_COMBAT_IDLE)
		Estado.WALK:
			_tocar(ANIM_RUN if correndo else ANIM_WALK)
		Estado.JUMP:
			_entrar_pulo()
		Estado.PUNCH:
			_alvo_no_chao = _procurar_caido()
			_iniciar_ataque(_escolher_soco_chao() if _alvo_no_chao else _escolher_soco())
		Estado.KICK:
			_alvo_no_ar = _procurar_no_ar()
			_iniciar_ataque(ataque_chute_anti_aereo if _alvo_no_ar else _escolher_chute())
		Estado.FLYING_PUNCH:
			_iniciar_ataque(ataque_soco_voador)
		Estado.FLYING_KICK:
			_iniciar_ataque(ataque_chute_voador)
		Estado.LANDING:
			_tocar(ANIM_LANDING)
		Estado.BLOCK:
			_baixando_guarda = false
			_guarda_lida = null
			em_combate = true
			_tocar(ANIM_BLOCK, true)
		Estado.HURT:
			em_combate = true
			_tocar(_anim_dano if sprite.sprite_frames.has_animation(_anim_dano) else ANIM_COMBAT_IDLE, true)
		Estado.AGARRADA:
			em_combate = true
			if sprite.sprite_frames.has_animation(ANIM_HURT_BODY):
				_tocar(ANIM_HURT_BODY, true)
				sprite.frame = 1
				sprite.pause()
		Estado.CAIDA:
			_tempo_deitada = 0.0
			if sprite.sprite_frames.has_animation(ANIM_FALL):
				_tocar(ANIM_FALL, true)
			else:
				_anim_terminou = true
		Estado.LEVANTANDO:
			var anim := ANIM_GET_UP_STRONG if energia > energia_levantar_forte else ANIM_GET_UP_TIRED
			if sprite.sprite_frames.has_animation(anim):
				_tocar(anim, true)
			else:
				_anim_terminou = true
		Estado.GRAB:
			em_combate = true
			_tocar(ANIM_GRAB, true)
		Estado.GRAB_HOLD:
			_tocar(ANIM_GRAB_HOLD, true)
		Estado.GRAB_END:
			_tocar(ANIM_GRAB_END, true)
		Estado.THROW:
			_tocar(ANIM_THROW, true)
			if ataque_arremesso:
				_tocar_som(_som_golpe, ataque_arremesso.som_golpe)
			_talvez_gritar()
		Estado.CONTRA_SEGURA:
			em_combate = true
			velocity = Vector2.ZERO
			for anim in [ANIM_COUNTER_HOLD, ANIM_GRAB_HOLD, ANIM_COMBAT_IDLE]:
				if sprite.sprite_frames.has_animation(anim):
					_tocar(anim, true)
					break
		Estado.CONTRA_GOLPE:
			_contra_acertou = false
			_ataque_atual = _contra_dados
			_tempo_sem_atacar = 0.0
			_tocar(_contra_dados.animacao, true)
			_tocar_som(_som_golpe, _contra_dados.som_golpe)
			_gritar_agora()
		Estado.PROVOCANDO:
			em_combate = true
			_provocou = false
			_tocar(_sortear_taunt(), true)
	if anterior != novo:
		estado_mudou.emit(anterior, novo)


## IDLE / WALK / COMBAT_IDLE: andar, correr, iniciar pulo ou golpe.
func _estado_chao(delta: float) -> void:
	if _tentar_acao_no_chao():
		return
	var dir := _direcao()
	_mover_no_chao(dir, delta)
	_virar_para(dir.x)
	var andando := dir != Vector2.ZERO and get_real_velocity().length() > 5.0
	if andando:
		if estado != Estado.WALK:
			_mudar_estado(Estado.WALK)
		_tocar(ANIM_RUN if correndo else ANIM_WALK)
		_sincronizar_passos()
	else:
		var parado := Estado.COMBAT_IDLE if em_combate else Estado.IDLE
		if estado != parado:
			_mudar_estado(parado)


## Pulo ou golpe a partir do chão. Devolve true se trocou de estado.
func _tentar_acao_no_chao() -> bool:
	if Input.is_action_pressed(ACAO_BLOQUEAR) and pode_bloquear():
		_mudar_estado(Estado.BLOCK)
		return true
	if _tem(ACAO_AGARRAR) and pode_agarrar():
		_consumir(ACAO_AGARRAR)
		_mudar_estado(Estado.GRAB)
		return true
	if _tem(ACAO_PROVOCAR):
		_consumir(ACAO_PROVOCAR)
		if not pagar_provocacao.is_valid() or pagar_provocacao.call():
			_mudar_estado(Estado.PROVOCANDO)
			return true
		_mostrar_texto("NO KI", Color(0.6, 0.75, 1.0))
	if _tem(ACAO_PULAR):
		_consumir(ACAO_PULAR)
		_mudar_estado(Estado.JUMP)  # soco/chute no buffer viram golpe aéreo
		return true
	if _tem(ACAO_SOCO) and _pegar_comida():
		_consumir(ACAO_SOCO)
		return false
	if _tem(ACAO_SOCO) and ataque_soco:
		_consumir(ACAO_SOCO)
		_tempo_ultimo_golpe_chao = 0.0
		_mudar_estado(Estado.PUNCH)
		return true
	if _tem(ACAO_CHUTE) and ataque_chute:
		_consumir(ACAO_CHUTE)
		_tempo_ultimo_golpe_chao = 0.0
		_mudar_estado(Estado.KICK)
		return true
	return false


## PUNCH / KICK: parada, direção travada, termina na guarda ou caminhando.
func _estado_golpe_chao(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	_atualizar_hitbox_por_quadro()
	_checar_soco_no_chao()
	_checar_anti_aereo()

	# Golpe + Espaço quase juntos: vira golpe aéreo.
	if _tem(ACAO_PULAR) and _tempo_no_estado <= janela_simultaneo:
		_consumir(ACAO_PULAR)
		_buffer[ACAO_SOCO if estado == Estado.PUNCH else ACAO_CHUTE] = buffer_entrada
		_mudar_estado(Estado.JUMP)
		return

	var pode_cancelar := _ataque_atual and _ataque_atual.cancelar_a_partir_do_quadro >= 0 \
		and sprite.frame >= _ataque_atual.cancelar_a_partir_do_quadro
	# Segurando soco: emenda o próximo soco da alternância.
	if (_anim_terminou or pode_cancelar) and estado == Estado.PUNCH and ataque_soco_2 \
			and segurar_repete_soco and Input.is_action_pressed(ACAO_SOCO) and not _tem(ACAO_CHUTE):
		_buffer[ACAO_SOCO] = buffer_entrada
	if _anim_terminou or pode_cancelar:
		if _tentar_acao_no_chao():
			return
	if _anim_terminou:
		_voltar_ao_chao()


func _entrar_pulo() -> void:
	_ataque_aereo_usado = false
	_decolou = false
	altura = piso
	vel_altura = 0.0
	sprite.play(ANIM_JUMP)
	sprite.pause()
	sprite.frame = 0
	_restaurar_velocidade_anim()


## JUMP: agachamento curto, depois balística. O quadro do desenho segue a velocidade vertical.
func _estado_pulo(delta: float) -> void:
	if _tempo_no_estado < agachamento_pulo and not _decolou:
		velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta)) if not correndo else velocity
		return
	if not _decolou:
		_decolou = true
		vel_altura = _velocidade_decolagem()
		altura = piso + 0.01
		piso = 0.0  # no ar; o chão de pouso é decidido em _fisica_vertical
	_controle_no_ar(delta)
	if _fisica_vertical(delta):
		return
	sprite.frame = _quadro_do_pulo()
	if not _ataque_aereo_usado:
		if _tem(ACAO_SOCO) and ataque_soco_voador:
			_consumir(ACAO_SOCO)
			_ataque_aereo_usado = true
			_mudar_estado(Estado.FLYING_PUNCH)
		elif _tem(ACAO_CHUTE) and ataque_chute_voador:
			_consumir(ACAO_CHUTE)
			_ataque_aereo_usado = true
			_mudar_estado(Estado.FLYING_KICK)


## FLYING_PUNCH / FLYING_KICK: a física do pulo continua; ao acabar, segura o último quadro até o chão.
func _estado_golpe_aereo(delta: float) -> void:
	_controle_no_ar(delta)
	_atualizar_hitbox_por_quadro()
	_fisica_vertical(delta)


## LANDING: amortece; pode ser cancelada por um comando depois do primeiro quadro.
func _estado_aterrissagem(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if sprite.frame >= 1 or _anim_terminou:
		if _tentar_acao_no_chao():
			return
	if _anim_terminou:
		_voltar_ao_chao()


func _voltar_ao_chao() -> void:
	var dir := _direcao()
	if dir != Vector2.ZERO:
		_virar_para(dir.x)
		_mudar_estado(Estado.WALK)
	else:
		_mudar_estado(Estado.COMBAT_IDLE if em_combate else Estado.IDLE)


# --------------------------------------------------------------------------- movimento

func _velocidade_base() -> float:
	var base := velocidade_corrida if correndo else velocidade_movimento
	return base * (_escala_atual if velocidade_acompanha_escala else 1.0)


func _mover_no_chao(dir: Vector2, delta: float) -> void:
	var alvo := Vector2(dir.x, dir.y * fator_profundidade) * _velocidade_base()
	velocity = velocity.lerp(alvo, 1.0 - exp(-aceleracao * delta))
	if dir == Vector2.ZERO and velocity.length() < 2.0:
		velocity = Vector2.ZERO


func _controle_no_ar(delta: float) -> void:
	var dir := _direcao()
	var alvo := Vector2(dir.x, dir.y * fator_profundidade) * _velocidade_base()
	# Sem comando, mantém o embalo; com comando, ajusta aos poucos.
	if dir != Vector2.ZERO:
		velocity = velocity.lerp(alvo, 1.0 - exp(-aceleracao * controle_aereo * delta))


func _velocidade_decolagem() -> float:
	return 4.0 * altura_pulo / tempo_no_ar


func _gravidade() -> float:
	return 8.0 * altura_pulo / (tempo_no_ar * tempo_no_ar)


## Integra a altura. Devolve true se aterrissou neste quadro (e já trocou para LANDING).
func _fisica_vertical(delta: float) -> bool:
	# Integração exata da parábola (a altura máxima bate com altura_pulo em qualquer FPS).
	var g := _gravidade()
	var antes := altura
	altura += (vel_altura - 0.5 * g * delta) * delta
	vel_altura -= g * delta
	# Chão embaixo: o piso, ou o topo de uma plataforma se veio de cima dele.
	var chao := _altura_do_chao(antes)
	if altura <= chao and vel_altura < 0.0:
		altura = chao
		piso = chao
		vel_altura = 0.0
		correndo = false
		aterrissou.emit()
		_mudar_estado(Estado.LANDING)
		return true
	return false


# --------------------------------------------------------------------------- plataformas e esbarrões

## Altura do chão no ponto atual. Uma plataforma só conta se estava acima do topo dela
## (`altura_antes`): quem pula de lado contra o banco bate nele e cai no piso.
func _altura_do_chao(altura_antes: float) -> float:
	var chao := 0.0
	for p in get_tree().get_nodes_in_group(&"plataformas"):
		if altura_antes >= p.altura_topo - 1.0 and p.contem(global_position):
			chao = maxf(chao, p.altura_topo)
	return chao


## Acima do topo de uma plataforma, a colisão dela no chão deixa de bloquear (dá para andar
## em cima). Parado em cima, se os pés saem da área, cai.
## Ajuda no pouso: descendo por cima da plataforma, não sai da área dela até pousar
## (o topo do banco é estreito e o embalo do pulo passaria direto).
func _atualizar_plataformas(pos_antes: Vector2) -> void:
	var no_ar := estado in [Estado.JUMP, Estado.FLYING_PUNCH, Estado.FLYING_KICK]
	if no_ar and vel_altura < 0.0:
		for p in get_tree().get_nodes_in_group(&"plataformas"):
			if altura >= p.altura_topo - 1.0 and p.contem(pos_antes) and not p.contem(global_position):
				global_position = pos_antes
				velocity = Vector2.ZERO
	var em_cima := false
	for p in get_tree().get_nodes_in_group(&"plataformas"):
		if altura >= p.altura_topo - 1.0:
			add_collision_exception_with(p)
			em_cima = true
		else:
			remove_collision_exception_with(p)
	# Em cima (ou pulando acima) de uma plataforma: desenha na frente dela.
	z_index = 1 if em_cima else 0
	var no_chao := estado in [Estado.IDLE, Estado.WALK, Estado.COMBAT_IDLE, Estado.PUNCH, Estado.KICK, Estado.LANDING]
	if piso > 0.0 and no_chao and _altura_do_chao(altura) < piso:
		_cair()


## Saiu pela borda de uma plataforma: começa a cair dali (sem impulso para cima).
func _cair() -> void:
	var h := altura
	piso = 0.0
	_mudar_estado(Estado.JUMP)
	_decolou = true
	altura = h
	vel_altura = 0.0


## Avisa quem foi tocado neste movimento (ex.: o saco de pancada balança).
func _avisar_esbarroes(vel: Vector2) -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i).get_collider()
		if c and c.has_method(&"esbarrar"):
			c.esbarrar(self, vel, correndo)


## Quadros 1..5 do sheet de pulo conforme a fase do voo (subida -> topo -> descida).
func _quadro_do_pulo() -> int:
	var v0 := _velocidade_decolagem()
	var t := clampf(vel_altura / v0, -1.0, 1.0)  # 1 = decolando, 0 = topo, -1 = chegando
	if t > 0.55: return 1
	if t > 0.15: return 2
	if t > -0.15: return 3
	if t > -0.55: return 4
	return 5


func _virar_para(x: float) -> void:
	if not is_zero_approx(x):
		olhando_esquerda = x < 0.0
		sprite.flip_h = olhando_esquerda == sprite_olha_para_direita


# --------------------------------------------------------------------------- combate

func _iniciar_ataque(dados: DadosAtaque) -> void:
	_ataque_atual = dados
	em_combate = true
	_tempo_sem_atacar = 0.0
	hitbox.iniciar_golpe(dados)
	_tocar(dados.animacao, true)
	_tocar_som(_som_golpe, dados.som_golpe)
	ataque_iniciado.emit(dados)
	_talvez_gritar()


## Oponente caído (que pode levar o soco no chão) à frente e no alcance; null se não há.
func _procurar_caido() -> Node2D:
	if ataque_soco_chao == null:
		return null
	return _procurar_na_frente(&"pode_levar_golpe_no_chao", alcance_soco_chao, profundidade_soco_chao)


## Oponente pulando/atacando pelo ar à frente e no alcance do chute alto; null se não há.
func _procurar_no_ar() -> Node2D:
	if ataque_chute_anti_aereo == null or not sprite.sprite_frames.has_animation(ataque_chute_anti_aereo.animacao):
		return null
	return _procurar_na_frente(&"esta_pulando", alcance_anti_aereo, profundidade_anti_aereo)


## O inimigo mais perto à frente (até `alcance` px no tamanho 1.0) em que `teste()` é verdade.
func _procurar_na_frente(teste: StringName, alcance: float, profundidade: float) -> Node2D:
	var melhor: Node2D = null
	var melhor_dist := INF
	var frente := -1.0 if olhando_esquerda else 1.0
	for n in get_tree().get_nodes_in_group(&"inimigos"):
		var alvo := n as Node2D
		if alvo == null or not alvo.has_method(teste) or not alvo.call(teste):
			continue
		var dx := (alvo.global_position.x - global_position.x) * frente
		var dy := absf(alvo.global_position.y - global_position.y)
		if dx < -20.0 or dx > alcance * _escala_atual or dy > profundidade:
			continue
		if absf(dx) < melhor_dist:
			melhor_dist = absf(dx)
			melhor = alvo
	return melhor


## Soco no chão ou pulo e soco para baixo: alterna a cada vez (se houver os quadros do pulo).
func _escolher_soco_chao() -> DadosAtaque:
	if ataque_soco_chao_pulando == null or not sprite.sprite_frames.has_animation(ataque_soco_chao_pulando.animacao):
		return ataque_soco_chao
	_soco_chao_pulando_vez = not _soco_chao_pulando_vez
	return ataque_soco_chao_pulando if _soco_chao_pulando_vez else ataque_soco_chao


func _quadro_de_impacto(d: DadosAtaque) -> int:
	return d.quadros_ativos[0] if not d.quadros_ativos.is_empty() else 1


func _confirmar_acerto_direto(alvo: Node2D, d: DadosAtaque) -> void:
	aplicar_hitstop(d.hitstop)
	_som_golpe.stop()
	_tocar_som(_som_acerto, d.som_acerto)
	golpe_acertou.emit(alvo.get_node_or_null(^"Hurtbox") as Hurtbox, d)


## No quadro de impacto do soco no chão, acerta quem está caído (a hurtbox dele está
## desligada no chão, então o acerto é direto).
func _checar_soco_no_chao() -> void:
	var d := _ataque_atual
	if _alvo_no_chao == null or d == null or (d != ataque_soco_chao and d != ataque_soco_chao_pulando):
		return
	if sprite.frame < _quadro_de_impacto(d):
		# Dá um passo até ficar na distância do soco (o corpo deitado fica além dos pés).
		if is_instance_valid(_alvo_no_chao):
			var frente := -1.0 if olhando_esquerda else 1.0
			var destino := _alvo_no_chao.global_position.x - frente * distancia_soco_chao * _escala_atual
			velocity.x = clampf((destino - global_position.x) * 12.0, -500.0, 500.0)
		return
	var alvo := _alvo_no_chao
	_alvo_no_chao = null
	if is_instance_valid(alvo) and alvo.levar_golpe_no_chao(d, self):
		_confirmar_acerto_direto(alvo, d)


## No quadro de impacto do chute alto, acerta quem ainda está no ar (lá a hurtbox dele
## não pega golpes do chão, então o acerto é direto). Se ele já pousou, vale a hitbox normal.
func _checar_anti_aereo() -> void:
	if _alvo_no_ar == null or _ataque_atual != ataque_chute_anti_aereo:
		return
	var d := ataque_chute_anti_aereo
	if sprite.frame < _quadro_de_impacto(d):
		return
	var ultimo: int = d.quadros_ativos[d.quadros_ativos.size() - 1] if not d.quadros_ativos.is_empty() else 1
	if sprite.frame > ultimo or not is_instance_valid(_alvo_no_ar):
		_alvo_no_ar = null
		return
	if _alvo_no_ar.levar_golpe_no_ar(d, self):
		var alvo := _alvo_no_ar
		_alvo_no_ar = null
		_confirmar_acerto_direto(alvo, d)


## Soco 1 ou soco 2: alterna enquanto os socos vierem em sequência.
func _escolher_soco() -> DadosAtaque:
	if ataque_soco_2 == null:
		return ataque_soco
	var usar_2 := _proximo_e_soco_2 and _tempo_pos_soco <= janela_alternar_soco
	_proximo_e_soco_2 = not usar_2
	return ataque_soco_2 if usar_2 else ataque_soco


## Chute 1 ou chute 2: alterna enquanto os chutes vierem em sequência.
func _escolher_chute() -> DadosAtaque:
	if ataque_chute_2 == null:
		return ataque_chute
	var usar_2 := _proximo_e_chute_2 and _tempo_pos_chute <= janela_alternar_soco
	_proximo_e_chute_2 = not usar_2
	return ataque_chute_2 if usar_2 else ataque_chute


func _atualizar_hitbox_por_quadro() -> void:
	if _ataque_atual == null:
		return
	var ativo := _ataque_atual.quadros_ativos.has(sprite.frame) and not _anim_terminou
	if ativo and not hitbox.esta_ligada():
		hitbox.ligar()
	elif not ativo and hitbox.esta_ligada():
		hitbox.desligar()


func _ao_acertar(alvo: Hurtbox, dados: DadosAtaque) -> void:
	aplicar_hitstop(dados.hitstop)
	if dados.som_acerto:
		_som_golpe.stop()  # o som de impacto já inclui o golpe; não sobrepor o "vento"
		_tocar_som(_som_acerto, dados.som_acerto)
	golpe_acertou.emit(alvo, dados)


# --------------------------------------------------------------------------- defesa

## Só quem tem a animação de bloqueio (por enquanto a Akemi) defende.
func pode_bloquear() -> bool:
	return sprite.sprite_frames.has_animation(ANIM_BLOCK)


## BLOCK: parada com a guarda alta enquanto segurar o botão; soltou, abaixa e volta.
func _estado_bloqueio(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if not _baixando_guarda and not Input.is_action_pressed(ACAO_BLOQUEAR):
		_baixando_guarda = true
		if sprite.sprite_frames.has_animation(ANIM_BLOCK_END):
			_tocar(ANIM_BLOCK_END, true)
		else:
			_anim_terminou = true
	if _baixando_guarda and _anim_terminou:
		_mudar_estado(Estado.COMBAT_IDLE)
		return
	# Guarda dinâmica: com a guarda já alta, lê o golpe que vem e ajeita a pose antes do impacto.
	if not _baixando_guarda and (sprite.animation != ANIM_BLOCK or _anim_terminou):
		var vem := _golpe_vindo()
		if vem != _guarda_lida:
			_guarda_lida = vem
			if vem:
				_assumir_guarda(vem)


## Golpe que o oponente mais perto à frente está dando agora (null se nenhum).
func _golpe_vindo() -> DadosAtaque:
	var melhor: DadosAtaque = null
	var melhor_dist := INF
	var frente := -1.0 if olhando_esquerda else 1.0
	for n in get_tree().get_nodes_in_group(&"inimigos"):
		var alvo := n as Node2D
		if alvo == null or not alvo.has_method(&"ataque_em_curso"):
			continue
		var d: DadosAtaque = alvo.ataque_em_curso()
		if d == null:
			continue
		var dx := (alvo.global_position.x - global_position.x) * frente
		if dx < -20.0 or dx > ALCANCE_LER_GOLPE * _escala_atual or absf(alvo.global_position.y - global_position.y) > 60.0:
			continue
		if dx < melhor_dist:
			melhor_dist = dx
			melhor = d
	return melhor


## Que guarda serve para o golpe: soco/chute, alto/médio/baixo (pela altura da área dele),
## forte ou vindo do alto (aéreo). "" para o que não se defende com pose (arremesso).
func _tipo_de_guarda(d: DadosAtaque) -> String:
	if d.categoria == DadosAtaque.Categoria.ARREMESSO:
		return ""
	var chute := d.categoria in [DadosAtaque.Categoria.CHUTE_FRACO, DadosAtaque.Categoria.CHUTE_FORTE]
	if d.aereo:
		return "aereo_chute" if chute else "aereo_soco"
	var y := d.area.get_center().y
	var zona := "alta" if y < -140.0 else ("baixa" if y > -80.0 else "media")
	if zona == "media" and d.categoria == DadosAtaque.Categoria.CHUTE_FORTE:
		return "chute_forte"
	if zona != "baixa" and d.categoria == DadosAtaque.Categoria.SOCO_FORTE:
		return "soco_forte"
	return ("chute_" if chute else "soco_") + zona


## Troca para uma das poses de guarda do tipo do golpe. false se não há pose para ele.
func _assumir_guarda(d: DadosAtaque) -> bool:
	var tipo := _tipo_de_guarda(d)
	if tipo == "":
		return false
	var opcoes: Array[StringName] = []
	for a: StringName in GUARDAS[tipo]:
		if sprite.sprite_frames.has_animation(a):
			opcoes.append(a)
	if opcoes.is_empty():
		return false
	var anterior: int = _ultima_defesa.get(tipo, -1)
	var n := randi() % opcoes.size()
	if opcoes.size() > 1 and n == anterior:
		n = (n + 1 + randi() % (opcoes.size() - 1)) % opcoes.size()
	_ultima_defesa[tipo] = n
	_tocar(opcoes[n], true)
	return true


## Hurtbox pergunta: este golpe foi defendido? Só de frente e com a guarda alta.
func _defende(dados: DadosAtaque, hb: Hitbox) -> bool:
	if estado != Estado.BLOCK or _baixando_guarda:
		return false
	var atacante: Node2D = hb.dono if hb else null
	if atacante:
		var lado := signf(atacante.global_position.x - global_position.x)
		if lado != 0.0 and (lado < 0.0) != olhando_esquerda:
			return false  # golpe pelas costas
		velocity = Vector2(-lado * dados.knockback.x * fator_empurrao_defesa * _escala_atual, 0.0)
	aplicar_hitstop(0.05)
	ultimo_atacante_bloqueado = atacante
	golpe_bloqueado.emit(dados, _tempo_no_estado)
	if estado == Estado.BLOCK:  # quem ouve o sinal pode ter começado um counter
		_reagir_defesa(dados)
	return true


## Defesa que muda com o golpe: animações "block_soco_N" / "block_chute_N" (se existirem).
## Alterna entre as do mesmo tipo, sem repetir a anterior, para a defesa ficar fluida.
## Cada uma termina de novo na guarda alta.
func _reagir_defesa(dados: DadosAtaque) -> void:
	# Guarda dinâmica: se a pose ainda não é a deste golpe (não deu para ler antes), ajeita agora.
	if dados and dados == _guarda_lida and str(sprite.animation).begins_with("guarda_"):
		return
	if dados and _assumir_guarda(dados):
		_guarda_lida = dados
		return
	var tipo := "chute" if dados and dados.categoria in [DadosAtaque.Categoria.CHUTE_FRACO, DadosAtaque.Categoria.CHUTE_FORTE] else "soco"
	var opcoes: Array[StringName] = []
	var i := 0
	while sprite.sprite_frames.has_animation(StringName("block_%s_%d" % [tipo, i])):
		opcoes.append(StringName("block_%s_%d" % [tipo, i]))
		i += 1
	if opcoes.is_empty():
		return
	var anterior: int = _ultima_defesa.get(tipo, -1)
	var n := randi() % opcoes.size()
	if opcoes.size() > 1 and n == anterior:
		n = (n + 1 + randi() % (opcoes.size() - 1)) % opcoes.size()
	_ultima_defesa[tipo] = n
	_tocar(opcoes[n], true)


## Levou o golpe: interrompe o que fazia, pisca vermelho, é empurrado e fica atordoado.
func _ao_ser_atingido(dados: DadosAtaque, hb: Hitbox) -> void:
	if estado in [Estado.AGARRADA, Estado.CAIDA, Estado.LEVANTANDO]:
		return  # dano da derrubada: o estado já foi tratado em ser_derrubada()
	aplicar_hitstop(dados.hitstop)
	sprite.modulate = Color(1.8, 0.55, 0.55)
	var t := create_tween()
	t.tween_interval(0.08)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	atingido.emit(dados)
	if altura > piso:
		return  # no ar: só o efeito visual
	var lado := -1.0 if olhando_esquerda else 1.0
	if hb and hb.dono:
		lado = signf(global_position.x - hb.dono.global_position.x)
		_virar_para(-lado)
	velocity = Vector2(lado * dados.knockback.x * fator_empurrao_recebido * _escala_atual, 0.0)
	# Golpe aéreo forte (chute no ar do Andread) derruba.
	if dados.aereo and dados.categoria == DadosAtaque.Categoria.CHUTE_FORTE and sprite.sprite_frames.has_animation(ANIM_FALL):
		_derrubar(lado)
		return
	# Apanhou demais sem respiro: vai ao chão.
	if _contar_golpe_seguido() >= golpes_para_cair and sprite.sprite_frames.has_animation(ANIM_FALL):
		_golpes_seguidos = 0
		_derrubar(lado)
		return
	var chute := dados.categoria == DadosAtaque.Categoria.CHUTE_FRACO or dados.categoria == DadosAtaque.Categoria.CHUTE_FORTE
	_anim_dano = ANIM_HURT_BODY if chute else ANIM_HURT_HEAD
	_atordoado = tempo_atordoado
	_mudar_estado(Estado.HURT)


func _estado_atingido(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * delta))
	_atordoado -= delta
	if _atordoado <= 0.0:
		_mudar_estado(Estado.COMBAT_IDLE)


func _tocar_som(player: AudioStreamPlayer, som: AudioStream) -> void:
	if som == null or player == null:
		return
	player.stream = som
	player.play()


## Congela a personagem por alguns instantes (impacto). Inimigos chamarão o deles.
func aplicar_hitstop(segundos: float) -> void:
	_hitstop = maxf(_hitstop, segundos)


func _atualizar_modo_combate(delta: float) -> void:
	var atacando := estado in [Estado.PUNCH, Estado.KICK, Estado.FLYING_PUNCH, Estado.FLYING_KICK]
	if not em_combate or atacando or altura > piso:
		_tempo_sem_atacar = 0.0
		return
	_tempo_sem_atacar += delta
	if _tempo_sem_atacar >= tempo_sair_combate:
		em_combate = false
		if estado == Estado.COMBAT_IDLE:
			_mudar_estado(Estado.IDLE)


# --------------------------------------------------------------------------- visual

## Desenho, sombra e caixas de combate escalam com a profundidade; o desenho sobe com a altura.
func _atualizar_perspectiva() -> void:
	if usar_perspectiva and not is_equal_approx(y_fundo, y_frente):
		var t := clampf(inverse_lerp(y_fundo, y_frente, global_position.y), 0.0, 1.0)
		_escala_atual = lerpf(escala_fundo, escala_frente, t)
	else:
		_escala_atual = 1.0
	sprite.scale = Vector2.ONE * _escala_atual
	sprite.position = Vector2(0.0, -roundf(altura * _escala_atual))
	# A sombra fica no chão (ou no topo da plataforma) e diminui um pouco quanto mais alto o pulo.
	var chao := _altura_do_chao(altura) if is_inside_tree() else piso
	var encolhe := lerpf(1.0, 0.65, clampf((altura - chao) / maxf(altura_pulo, 1.0), 0.0, 1.0))
	sombra.scale = Vector2.ONE * _escala_atual * encolhe
	sombra.position = Vector2(0.0, -roundf(chao * _escala_atual))


func _atualizar_caixas_combate() -> void:
	var lado := -1.0 if olhando_esquerda else 1.0
	var elevar := Vector2(0.0, -altura * _escala_atual)
	hitbox.position = elevar
	hitbox.scale = Vector2(lado * _escala_atual, _escala_atual)
	hurtbox.position = elevar + Vector2(0.0, _hurtbox_base_y * _escala_atual)
	hurtbox.scale = Vector2.ONE * _escala_atual


func _sincronizar_passos() -> void:
	var anim := sprite.animation
	var frames := sprite.sprite_frames
	# Duração de um ciclo em "quadros", somando a duração relativa de cada quadro
	# (quadros podem ter tempos diferentes para o pé de apoio andar em velocidade constante).
	var quadros := 0.0
	for i in frames.get_frame_count(anim):
		quadros += frames.get_frame_duration(anim, i)
	var fps_base := frames.get_animation_speed(anim)
	if quadros <= 0.0 or fps_base <= 0.0:
		return
	var passada := passada_ciclo_corrida if anim == ANIM_RUN else passada_ciclo
	var v := get_real_velocity()
	var dist := Vector2(v.x, v.y * 1.5).length()
	var ciclos_por_seg := dist / (passada * _escala_atual)
	sprite.speed_scale = maxf(0.5, ciclos_por_seg * quadros / fps_base) * velocidade_anim_walk


## Toca uma animação. reiniciar=true força começar do quadro 0 (golpes).
func _tocar(anim: StringName, reiniciar: bool = false) -> void:
	if not sprite.sprite_frames.has_animation(anim):
		push_warning("Animação inexistente: %s" % anim)
		return
	if reiniciar or sprite.animation != anim or not sprite.is_playing():
		_anim_terminou = false
		sprite.play(anim)
		if reiniciar:
			sprite.frame = 0
	_restaurar_velocidade_anim()


func _restaurar_velocidade_anim() -> void:
	match sprite.animation:
		ANIM_IDLE, ANIM_COMBAT_IDLE:
			sprite.speed_scale = velocidade_anim_idle
		ANIM_WALK, ANIM_RUN:
			sprite.speed_scale = velocidade_anim_walk
		_:
			sprite.speed_scale = velocidade_anim_golpes


## Nome do estado atual (debug).
func nome_estado() -> String:
	return Estado.keys()[estado]


# --------------------------------------------------------------------------- voz

## Kiai ao golpear, só de vez em quando (ver grupo "Voz").
func _talvez_gritar() -> void:
	if vozes_golpe.is_empty():
		return
	_golpes_sem_voz += 1
	if Time.get_ticks_msec() - _ultima_voz_ms < int(intervalo_voz_golpe * 1000.0):
		return
	if _golpes_sem_voz < golpes_ate_voz_garantida and randf() >= chance_voz_golpe:
		return
	var i := randi() % vozes_golpe.size()
	if vozes_golpe.size() > 1 and i == _ultima_voz:
		i = (i + 1 + randi() % (vozes_golpe.size() - 1)) % vozes_golpe.size()
	_ultima_voz = i
	_golpes_sem_voz = 0
	_ultima_voz_ms = Time.get_ticks_msec()
	_som_voz.bus = &"Master"
	_som_voz.stream = vozes_golpe[i]
	_som_voz.pitch_scale = randf_range(1.0 - variacao_tom_voz, 1.0 + variacao_tom_voz)
	_som_voz.play()


## Grito garantido (counter): ignora o intervalo e o sorteio.
func _gritar_agora() -> void:
	_ultima_voz_ms = -100000
	_golpes_sem_voz = golpes_ate_voz_garantida
	_talvez_gritar()


# --------------------------------------------------------------------------- counter / provocação

## Dá para fazer o counter agora? Precisa estar na guarda, no chão, e quem atacou
## precisa estar perto e poder ser preso. A fase chama isto no parry perfeito,
## antes de cobrar o KI.
func pode_contra_atacar() -> bool:
	var alvo := ultimo_atacante_bloqueado
	if estado != Estado.BLOCK or altura > piso or not is_instance_valid(alvo):
		return false
	if not alvo.has_method(&"prender_no_contra") or not alvo.pode_ser_preso_no_contra():
		return false
	return absf(alvo.global_position.x - global_position.x) <= alcance_agarrar * 1.6 * _escala_atual \
		and absf(alvo.global_position.y - global_position.y) <= profundidade_agarrar * 2.0


## Counter attack: segura o braço (soco aparado) ou a perna (chute aparado) de quem atacou
## e devolve um golpe único que derruba — soco ou chute, o jogador escolhe enquanto segura.
## Chame depois de pode_contra_atacar() e do KI pago.
## O counter nasce dentro do sinal de colisão da Hitbox (golpe defendido), onde a física
## não deixa ligar/desligar áreas; por isso ele começa no fim do quadro (call_deferred).
func contra_atacar(golpe_aparado: DadosAtaque) -> bool:
	if not pode_contra_atacar():
		return false
	_contra_pela_perna = golpe_aparado != null and golpe_aparado.categoria in \
		[DadosAtaque.Categoria.CHUTE_FRACO, DadosAtaque.Categoria.CHUTE_FORTE]
	_iniciar_contra.call_deferred(ultimo_atacante_bloqueado)
	return true


func _iniciar_contra(alvo: Node2D) -> void:
	if not is_instance_valid(alvo) or estado in [Estado.HURT, Estado.CAIDA, Estado.AGARRADA]:
		return
	if not alvo.prender_no_contra(self, _contra_pela_perna):
		return
	_contra_alvo = alvo
	_contra_escolha = &""
	_virar_para(alvo.global_position.x)
	_colidir_com(alvo, false)
	_mudar_estado(Estado.CONTRA_SEGURA)
	_posicionar_contra()
	# Clarão: deixa claro que foi um counter.
	sprite.modulate = Color(2.4, 2.2, 1.4)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.25)
	aplicar_hitstop(0.07)
	_mostrar_texto("COUNTER!", Color(1.0, 0.85, 0.2))
	contra_ataque_iniciado.emit(alvo)


## Golpe do counter: o próprio (exportado) ou, provisório, o golpe mais forte com dano de counter.
func _dados_do_contra(de_chute: bool) -> DadosAtaque:
	var proprio := ataque_contra_chute if de_chute else ataque_contra_soco
	if proprio:
		return proprio
	var base: DadosAtaque = ataque_chute if de_chute else (ataque_soco_2 if ataque_soco_2 else ataque_soco)
	var d := base.duplicate() as DadosAtaque
	d.nome = "counter"
	d.dano = dano_contra_ataque
	d.categoria = DadosAtaque.Categoria.CHUTE_FORTE if de_chute else DadosAtaque.Categoria.SOCO_FORTE
	d.knockback = Vector2(maxf(base.knockback.x, 160.0), 0.0)
	d.hitstop = 0.16
	return d


func _posicionar_contra() -> void:
	if not is_instance_valid(_contra_alvo):
		return
	var frente := -1.0 if olhando_esquerda else 1.0
	_contra_alvo.segurar_em(global_position + Vector2(frente * distancia_segurado * _escala_atual, 0.0))


## CONTRA_SEGURA: segura o braço/perna e espera o jogador escolher o golpe — soco ou chute.
## O golpe sai depois de tempo_segurando_contra (a pegada aparece); sem escolha até
## tempo_escolha_contra, sai soco se segurou o braço e chute se segurou a perna.
func _estado_contra_segura(delta: float) -> void:
	velocity = Vector2.ZERO
	if not is_instance_valid(_contra_alvo):
		_mudar_estado(Estado.COMBAT_IDLE)
		return
	_posicionar_contra()
	if _contra_escolha == &"":
		if _tem(ACAO_SOCO):
			_consumir(ACAO_SOCO)
			_contra_escolha = ACAO_SOCO
		elif _tem(ACAO_CHUTE):
			_consumir(ACAO_CHUTE)
			_contra_escolha = ACAO_CHUTE
		elif _tempo_no_estado >= tempo_escolha_contra:
			_contra_escolha = ACAO_CHUTE if _contra_pela_perna else ACAO_SOCO
	if _contra_escolha != &"" and _tempo_no_estado >= tempo_segurando_contra:
		_contra_dados = _dados_do_contra(_contra_escolha == ACAO_CHUTE)
		_mudar_estado(Estado.CONTRA_GOLPE)


## CONTRA_GOLPE: o golpe único. No primeiro quadro ativo ele vai ao chão.
func _estado_contra_golpe(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if not _contra_acertou and is_instance_valid(_contra_alvo):
		var impacto := _contra_dados.quadros_ativos[0] if not _contra_dados.quadros_ativos.is_empty() else 1
		if sprite.frame >= impacto:
			_contra_acertou = true
			var alvo := _contra_alvo
			_contra_alvo = null
			get_tree().create_timer(0.8).timeout.connect(_colidir_com.bind(alvo, true))
			alvo.ser_arremessado(_contra_dados, self)
			aplicar_hitstop(_contra_dados.hitstop)
			_som_golpe.stop()
			_tocar_som(_som_acerto, _contra_dados.som_acerto)
			golpe_acertou.emit(alvo.get_node_or_null(^"Hurtbox") as Hurtbox, _contra_dados)
		else:
			_posicionar_contra()
	if _anim_terminou:
		_mudar_estado(Estado.COMBAT_IDLE)


func _soltar_contra() -> void:
	if is_instance_valid(_contra_alvo):
		_colidir_com(_contra_alvo, true)
		_contra_alvo.soltar()
	_contra_alvo = null


func esta_no_contra() -> bool:
	return estado == Estado.CONTRA_SEGURA or estado == Estado.CONTRA_GOLPE


## PROVOCANDO: abaixa a guarda e chama o inimigo. Fica vulnerável até o fim.
func _estado_provocando(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if not _provocou and _tempo_no_estado >= 0.2:
		_provocou = true
		var irritados := 0
		for n in get_tree().get_nodes_in_group(&"inimigos"):
			if n.has_method(&"ser_provocado") and n.ser_provocado(self):
				irritados += 1
		if sprite.animation == ANIM_IDLE:  # sem animação de taunt: avisa com texto
			_mostrar_texto("COME ON!", Color.WHITE)
		provocou.emit(irritados)
	# Com animação de taunt, dura o que ela dura; sem, `tempo_provocacao`.
	var acabou := _anim_terminou if sprite.animation != ANIM_IDLE else _tempo_no_estado >= tempo_provocacao
	if acabou:
		_mudar_estado(Estado.COMBAT_IDLE)


## Sorteia uma das provocações do lutador (taunt_0, taunt_1, … ou "taunt").
## Sem nenhuma, usa a pose parada (idle) como provisória.
var _ultimo_taunt := -1


func _sortear_taunt() -> StringName:
	var opcoes: Array[StringName] = []
	var i := 0
	while sprite.sprite_frames.has_animation(StringName("%s_%d" % [ANIM_TAUNT, i])):
		opcoes.append(StringName("%s_%d" % [ANIM_TAUNT, i]))
		i += 1
	if opcoes.is_empty():
		return ANIM_TAUNT if sprite.sprite_frames.has_animation(ANIM_TAUNT) else ANIM_IDLE
	_ultimo_taunt = randi() % opcoes.size()
	return opcoes[_ultimo_taunt]


## Texto rápido acima da cabeça (COUNTER!, COME ON!, NO KI). Sobe e some.
func _mostrar_texto(texto: String, cor: Color) -> void:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override(&"font_size", 26)
	l.add_theme_color_override(&"font_color", cor)
	l.add_theme_color_override(&"font_outline_color", Color.BLACK)
	l.add_theme_constant_override(&"outline_size", 7)
	l.z_index = 20
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(160, 34)
	l.position = Vector2(-80, -250.0 * _escala_atual - altura)
	add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 40.0, 0.7)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.3)
	t.tween_callback(l.queue_free)


# --------------------------------------------------------------------------- agarrar / arremessar

## Só quem tem as animações de agarrar (por enquanto a Akemi) agarra.
func pode_agarrar() -> bool:
	return sprite.sprite_frames.has_animation(ANIM_GRAB) and sprite.sprite_frames.has_animation(ANIM_THROW)


## Inimigo mais perto que dá para agarrar: à frente, no alcance e na mesma faixa de profundidade.
func _procurar_agarravel() -> Node2D:
	var melhor: Node2D = null
	var melhor_dist := INF
	var frente := -1.0 if olhando_esquerda else 1.0
	for n in get_tree().get_nodes_in_group(&"inimigos"):
		var alvo := n as Node2D
		if alvo == null or not alvo.has_method(&"pode_ser_agarrado") or not alvo.pode_ser_agarrado():
			continue
		var dx := (alvo.global_position.x - global_position.x) * frente
		var dy := absf(alvo.global_position.y - global_position.y)
		if dx < 0.0 or dx > alcance_agarrar * _escala_atual or dy > profundidade_agarrar:
			continue
		if dx < melhor_dist:
			melhor_dist = dx
			melhor = alvo
	return melhor


## GRAB: estica os braços; no fim tenta pegar quem estiver na frente.
func _estado_agarrar(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if not _anim_terminou:
		return
	var alvo := _procurar_agarravel()
	if alvo and alvo.agarrar(self):
		_agarrado = alvo
		# Os dois corpos se sobrepõem enquanto ela segura: sem colisão entre eles
		# (senão a física empurra a Akemi para trás a cada quadro).
		_colidir_com(alvo, false)
		_mudar_estado(Estado.GRAB_HOLD)
		_posicionar_agarrado()
	else:
		_mudar_estado(Estado.GRAB_END)


## GRAB_HOLD: segura o oponente na frente; soco = arremesso; demorou, ele escapa.
func _estado_segurando(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if not is_instance_valid(_agarrado) or not _agarrado.esta_agarrado():
		_agarrado = null
		_mudar_estado(Estado.GRAB_END)
		return
	_posicionar_agarrado()
	if _tem(ACAO_SOCO) and ataque_arremesso:
		_consumir(ACAO_SOCO)
		_mudar_estado(Estado.THROW)
	elif _tempo_no_estado >= tempo_max_segurando:
		_mudar_estado(Estado.GRAB_END)  # solta (ver _mudar_estado)


## THROW: segura até o quadro do impacto, aí o oponente vai ao chão.
func _estado_arremesso(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if _agarrado and is_instance_valid(_agarrado):
		if sprite.frame >= quadro_impacto_arremesso:
			var alvo := _agarrado
			_agarrado = null
			# Volta a colidir só depois que ele já caiu longe (evita um tranco na Akemi).
			get_tree().create_timer(0.8).timeout.connect(_colidir_com.bind(alvo, true))
			alvo.ser_arremessado(ataque_arremesso, self)
			aplicar_hitstop(ataque_arremesso.hitstop)
			_som_golpe.stop()
			_tocar_som(_som_acerto, ataque_arremesso.som_acerto)
			var hb := alvo.get_node_or_null(^"Hurtbox") as Hurtbox
			golpe_acertou.emit(hb, ataque_arremesso)
		else:
			_posicionar_agarrado()
	if _anim_terminou:
		_mudar_estado(Estado.COMBAT_IDLE)


## GRAB_END: errou ou soltou; volta à guarda.
func _estado_fim_agarrar(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-frenagem_golpe * delta))
	if _anim_terminou:
		_mudar_estado(Estado.COMBAT_IDLE)


func _posicionar_agarrado() -> void:
	if not is_instance_valid(_agarrado):
		return
	var frente := -1.0 if olhando_esquerda else 1.0
	_agarrado.segurar_em(global_position + Vector2(frente * distancia_segurado * _escala_atual, 0.0))


func _soltar_agarrado() -> void:
	if is_instance_valid(_agarrado):
		_colidir_com(_agarrado, true)
		_agarrado.soltar()
	_agarrado = null


## Liga / desliga a colisão física entre a Akemi e quem ela segura (nos dois sentidos).
func _colidir_com(outro: Variant, colidir: bool) -> void:
	if not is_instance_valid(outro) or not (outro is PhysicsBody2D):
		return  # já saiu da cena
	var corpo: PhysicsBody2D = outro
	if colidir:
		remove_collision_exception_with(corpo)
		corpo.remove_collision_exception_with(self)
	else:
		add_collision_exception_with(corpo)
		corpo.add_collision_exception_with(self)


# --------------------------------------------------------------------------- comida

## Pode pegar comida do chão (de pé, com os pés no piso, sem estar presa ou caída).
func pode_comer() -> bool:
	return not derrotada and altura <= 1.0 and piso <= 0.0 \
		and not estado in [Estado.AGARRADA, Estado.CAIDA, Estado.LEVANTANDO, Estado.HURT]


## Soco em cima de uma comida = pega e come (em vez de socar). true = pegou.
func _pegar_comida() -> bool:
	if not pode_comer():
		return false
	for item in get_tree().get_nodes_in_group(&"itens"):
		if item.has_method(&"pode_ser_pego_por") and item.pode_ser_pego_por(self):
			item.comer_por(self)
			return true
	return false


## Pegou uma comida (ItemComida): a fase cura o HP pelo sinal `comeu`.
func comer(item: Node) -> void:
	var cura: int = item.get(&"cura") if item and item.get(&"cura") != null else 0
	comeu.emit(cura)


# --------------------------------------------------------------------------- agarrada / caída / levantar

## A guarda está alta (o inimigo usa para decidir agarrar).
func esta_bloqueando() -> bool:
	return estado == Estado.BLOCK and not _baixando_guarda


## Há quanto tempo (s) ela está parada na guarda (0 se não está defendendo).
func tempo_na_guarda() -> float:
	return _tempo_no_estado if esta_bloqueando() else 0.0


## Um inimigo agarrou: fica presa (sem apanhar de outros golpes) até ser derrubada ou solta.
func ser_agarrada(por: Node2D) -> bool:
	if derrotada or altura > piso + 1.0 or estado in [Estado.AGARRADA, Estado.CAIDA, Estado.LEVANTANDO]:
		return false
	if randf() >= chance_de_ser_agarrada():
		return false  # escapou da pegada
	velocity = Vector2.ZERO
	if por:
		_virar_para(signf(por.global_position.x - global_position.x))
	_mudar_estado(Estado.AGARRADA)
	_quem_segura = por
	_colidir_com(por, false)  # corpos sobrepostos: sem empurrões da física
	return true


## Chance (0..1) de um agarrão pegar agora: sobe com a vida perdida e os golpes seguidos.
func chance_de_ser_agarrada() -> float:
	return clampf(chance_ser_agarrado_base + chance_ser_agarrado_por_dano * (1.0 - energia)
			+ chance_ser_agarrado_por_golpe * float(_golpes_seguidos_agora()), 0.0, maxf(0.95, chance_ser_agarrado_base))


func _contar_golpe_seguido() -> int:
	_golpes_seguidos = _golpes_seguidos_agora() + 1
	_ms_ultimo_dano = Time.get_ticks_msec()
	return _golpes_seguidos


func _golpes_seguidos_agora() -> int:
	if Time.get_ticks_msec() - _ms_ultimo_dano > int(janela_golpes_seguidos * 1000.0):
		return 0
	return _golpes_seguidos


## Quem segura a posiciona (ponto no chão).
func ser_segurada_em(pos: Vector2) -> void:
	if estado == Estado.AGARRADA:
		global_position = pos


## Soltou sem derrubar (o inimigo apanhou no meio do agarrão).
func soltar_agarrada() -> void:
	if estado == Estado.AGARRADA:
		_mudar_estado(Estado.COMBAT_IDLE)


## Derrubada (fim do agarrão do inimigo): vai ao chão e o dano vai para o HUD pelo
## sinal da Hurtbox (categoria ARREMESSO nas regras).
func ser_derrubada(dados: DadosAtaque, por: Node2D) -> void:
	var lado := signf(global_position.x - por.global_position.x) if por else -1.0
	_derrubar(lado if lado != 0.0 else -1.0)
	sprite.modulate = Color(1.8, 0.55, 0.55)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.25)
	if dados:
		aplicar_hitstop(dados.hitstop)
		hurtbox.golpe_recebido.emit(dados, null)


## Perdeu: cai (se ainda está de pé) e fica no chão.
func derrotar() -> void:
	if not derrotada:
		_gritar_derrota()
	derrotada = true
	if estado != Estado.CAIDA and estado != Estado.AGARRADA:
		_derrubar(1.0 if olhando_esquerda else -1.0)


## Grito de derrota num bus com eco (criado na primeira vez).
func _gritar_derrota() -> void:
	if voz_derrota == null:
		return
	_som_voz.stream = voz_derrota
	_som_voz.pitch_scale = 1.0
	_som_voz.bus = _bus_eco()
	_som_voz.play()


static func _bus_eco() -> StringName:
	if AudioServer.get_bus_index(BUS_ECO) == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, BUS_ECO)
		AudioServer.set_bus_send(i, &"Master")
		var eco := AudioEffectDelay.new()
		eco.dry = 1.0
		eco.tap1_active = true
		eco.tap1_delay_ms = 220.0
		eco.tap1_level_db = -7.0
		eco.tap2_active = true
		eco.tap2_delay_ms = 440.0
		eco.tap2_level_db = -13.0
		eco.feedback_active = true
		eco.feedback_delay_ms = 330.0
		eco.feedback_level_db = -16.0
		AudioServer.add_bus_effect(i, eco)
		var sala := AudioEffectReverb.new()
		sala.room_size = 0.6
		sala.wet = 0.25
		AudioServer.add_bus_effect(i, sala)
	return BUS_ECO


func _derrubar(lado: float) -> void:
	_virar_para(-lado)
	velocity = Vector2(lado * empurrao_queda * _escala_atual, 0.0)
	_mudar_estado(Estado.CAIDA)


func _estado_caida(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-4.0 * delta))
	if not _anim_terminou or derrotada:
		return
	_tempo_deitada += delta
	if _tempo_deitada >= tempo_deitada:
		_mudar_estado(Estado.LEVANTANDO)


func _estado_levantando(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * delta))
	if _anim_terminou:
		_mudar_estado(Estado.COMBAT_IDLE)


# --------------------------------------------------------------------------- ficha (stats)

## Lê os stats do lutador na tabela da seleção e ajusta os números de jogo.
func _aplicar_ficha() -> void:
	if ficha == "" or not FileAccess.file_exists(TABELA_LUTADORES):
		return
	var tabela = JSON.parse_string(FileAccess.get_file_as_string(TABELA_LUTADORES))
	if not tabela is Dictionary:
		return
	for l: Dictionary in tabela.get("fighters", []):
		if str(l.get("name", "")) == ficha:
			stats = l.get("stats", [])
	if stats.size() < 5:
		push_warning("Ficha %s não encontrada em %s" % [ficha, TABELA_LUTADORES])
		return
	var r := FICHA_REFERENCIA
	fator_dano = float(stats[0]) / r[0]
	velocidade_movimento = VELOCIDADE_REFERENCIA * float(stats[1]) / r[1]
	velocidade_corrida = CORRIDA_REFERENCIA * float(stats[1]) / r[1]
	fator_defesa = float(r[2]) / float(stats[2])
	fator_agarrao = float(stats[3]) / r[3]
	alcance_agarrar = ALCANCE_AGARRAR_REFERENCIA * (0.8 + 0.04 * float(stats[3]))
	fator_tecnica = float(stats[4]) / r[4]


## Dano de um golpe deste lutador num inimigo (POWER; arremesso também GRAPPLING).
func dano_em_inimigo(dados: DadosAtaque) -> int:
	var f := fator_dano
	if dados.categoria == DadosAtaque.Categoria.ARREMESSO:
		f = fator_agarrao
	return maxi(1, roundi(dados.dano * f))
