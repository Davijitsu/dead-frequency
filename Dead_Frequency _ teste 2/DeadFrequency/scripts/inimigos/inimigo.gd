class_name Inimigo
extends CharacterBody2D
## Inimigo básico (por enquanto só ANDREAD): segue o jogador no estilo beat 'em up clássico —
## primeiro se alinha na mesma faixa de profundidade (Y do chão) e para a uma distância
## de luta, ao lado dele.
##
## Luta (dificuldade moderada):
##  - Ataca quando está alinhado e perto: soco (mais comum) ou chute. O começo da animação
##    avisa o golpe; a hitbox só liga nos quadros ativos. Depois espera um tempo (recarga).
##  - Às vezes bloqueia o primeiro golpe de uma sequência (só de frente, nunca atordoado,
##    no máximo algumas vezes seguidas). Golpe bloqueado não dá pontos/KI ao jogador.
##    Depois de bloquear, contra-ataca mais rápido.
##
## Golpes (Hurtbox, camada hurtbox_inimigo):
##  - soco → reação no rosto (hit_head); chute → reação na barriga (hit_body). Pisca branco,
##    é empurrado e fica atordoado até a reação acabar; outro golpe recomeça a reação.
##  - golpe final → cai (knockdown), fica deitado piscando, some e não volta (aparece uma vez).
##
## Coordenadas como no Lutador: position = ponto no piso (Y-sort e perspectiva usam este ponto).

signal vida_mudou(vida: int, vida_max: int)
## Vida chegou a 0 (no golpe final).
signal derrotado
## Terminou de piscar no chão e saiu da cena.
signal sumiu

enum Estado { SEGUINDO, ATINGIDO, CAINDO, NO_CHAO, ATACANDO, BLOQUEANDO, AGARRADO, DERRUBADO,
	PULANDO, AGARRANDO, DERRUBANDO, RINDO, RAIVA }

const ANIM_IDLE := &"idle"
const ANIM_WALK := &"walk"
const ANIM_HIT_HEAD := &"hit_head"
const ANIM_HIT_BODY := &"hit_body"
const ANIM_KNOCKDOWN := &"knockdown"
const ANIM_BLOCK := &"block"
const ANIM_BLOCK_END := &"block_end"
const ANIM_GET_UP := &"get_up"
const ANIM_JUMP := &"jump"
const ANIM_GRAB := &"grab"
const ANIM_GRAB_END := &"grab_end"
const ANIM_TAKEDOWN := &"takedown"
const ANIM_TAUNT := &"taunt"
const ANIM_RIR := &"laugh"   # aponta e ri (opcional)
## Quadros no ar (índices da animação) de cada pulo: sai do chão no 1º e pousa depois do último.
const QUADROS_NO_AR := {&"jump": [2, 7], &"air_kick": [2, 8], &"air_punch": [1, 5]}

## Nome mostrado na barra de vida.
@export var nome: String = "ANDREAD"
@export var vida_max: int = 100
## Tom da roupa/pele (variações do mesmo inimigo, ex.: Andread II verde e roxo).
@export var cor: Color = Color.WHITE
## Multiplica o dano que os golpes dele fazem no jogador.
@export var fator_dano: float = 1.0

@export_group("Ataque")
@export var ataque_soco: DadosAtaque
@export var ataque_chute: DadosAtaque
## Jab (a outra mão): rápido e fraco; costuma emendar no soco (combo jab → soco).
@export var ataque_jab: DadosAtaque
## Chute frontal (perna da frente): reveza com o chute.
@export var ataque_chute_frontal: DadosAtaque
## Quando vai de chute: chance de ser o chute frontal.
@export_range(0.0, 1.0, 0.05) var chance_chute_frontal: float = 0.5
## Chance de abrir com o jab.
@export_range(0.0, 1.0, 0.05) var chance_jab: float = 0.45
## Sem jab: chance de escolher o soco (o resto é chute).
@export_range(0.0, 1.0, 0.05) var chance_soco: float = 0.65
## Chance de fazer uma combinação: emenda socos e chutes (jab → soco → chute…) sem voltar
## para a guarda, a partir do quadro de cancelar de cada golpe (ou logo depois do impacto).
@export_range(0.0, 1.0, 0.05) var chance_combo: float = 0.7
## Máximo de golpes numa combinação (sorteia de 2 até este).
@export var max_golpes_combo: int = 3
## Espera entre ataques (sorteada entre min e max, segundos).
@export var recarga_min: float = 0.75
@export var recarga_max: float = 1.3
## Espera antes do primeiro ataque quando chega perto.
@export var recarga_inicial: float = 0.6
## Alcance extra além da distância de luta para começar um golpe (px no tamanho 1.0).
@export var folga_alcance: float = 30.0

@export_group("Defesa")
## Chance de bloquear o primeiro golpe de uma sequência.
@export_range(0.0, 1.0, 0.05) var chance_bloqueio: float = 0.35
## Bloqueios seguidos no máximo (depois disso o próximo golpe entra).
@export var max_bloqueios_seguidos: int = 2
## Quanto tempo segura a guarda depois do último golpe bloqueado.
@export var tempo_guarda: float = 0.45
## Recarga do contra-ataque depois de bloquear.
@export var recarga_apos_bloqueio: float = 0.3
## Multiplicador do empurrão quando bloqueia.
@export var fator_empurrao_defesa: float = 1.0
## Golpes repetitivos: depois de tantos golpes SEGUIDOS do mesmo tipo (soco ou chute),
## ele "lê" o padrão e passa a defender — mesmo atordoado. Variar soco e chute evita isso.
@export var golpes_repetidos_tolerados: int = 3
@export_range(0.0, 1.0, 0.05) var chance_bloqueio_repetitivo: float = 0.8
## Golpes com mais de tantos segundos entre eles não contam como sequência.
@export var janela_repeticao: float = 1.2
## Agarrão do jogador nele: chance de pegar = base + por_dano × (vida perdida, 0..1)
## + por_golpe × golpes seguidos que ele levou. Se falhar, ele se defende.
@export_range(0.0, 1.0, 0.05) var chance_ser_agarrado_base: float = 0.1
@export_range(0.0, 2.0, 0.05) var chance_ser_agarrado_por_dano: float = 0.8
@export_range(0.0, 1.0, 0.01) var chance_ser_agarrado_por_golpe: float = 0.12
## Pancada seguida: com tantos golpes sem respiro (menos de janela_golpes_seguidos entre
## um e outro) ele vai ao chão, empurrado para longe de quem bate, e levanta depois.
@export var golpes_para_cair: int = 3
## Golpes que ele aguenta deitado (soco no chão) a cada queda; depois do último levanta logo.
@export var golpes_no_chao_max: int = 1
@export var janela_golpes_seguidos: float = 1.4

@export_group("Inteligência")
## Acertou: emenda a pressão (recarga menor, sorteada entre min e max).
@export var recarga_apos_acerto_min: float = 0.5
@export var recarga_apos_acerto_max: float = 0.9
## O jogador terminou um golpe perto dele: chance de punir na hora (contra-ataque).
@export_range(0.0, 1.0, 0.05) var chance_punir: float = 0.7
## O jogador começou um golpe perto dele: chance de dar um passo para trás (sai do alcance).
@export_range(0.0, 1.0, 0.05) var chance_recuar: float = 0.3
@export var tempo_recuo: float = 0.3
## O jogador pulou perto dele: chance de esperar a descida e socar (anti-aéreo).
@export_range(0.0, 1.0, 0.05) var chance_anti_aereo: float = 0.6
## Evita repetir o mesmo golpe: chance de sortear de novo quando sai o mesmo da última vez.
@export_range(0.0, 1.0, 0.05) var chance_variar: float = 0.6

@export_group("Pulo")
## Golpes pulando (chegam de longe): chute e soco no ar.
@export var ataque_chute_aereo: DadosAtaque
@export var ataque_soco_aereo: DadosAtaque
## Distância (px no tamanho 1.0) em que ele pode chegar pulando com um golpe.
@export var distancia_pulo_min: float = 150.0
@export var distancia_pulo_max: float = 300.0
## Espera entre um pulo e outro (sorteada, segundos).
@export var recarga_pulo_min: float = 3.0
@export var recarga_pulo_max: float = 6.0
## Na distância do pulo: chance de ser só um pulo (sem golpe) para chegar perto.
@export_range(0.0, 1.0, 0.05) var chance_pulo_simples: float = 0.25
## Velocidade máxima para a frente no ar (px/s no tamanho 1.0).
@export var velocidade_pulo: float = 420.0

@export_group("Comida")
## Vai comer a comida do chão (ItemComida) que o jogador demorou a pegar, se estiver ferido.
@export var busca_comida: bool = true

@export_group("Agarrão")
## Golpe usado ao derrubar (categoria ARREMESSO: o dano no jogador vem das regras).
@export var ataque_derrubar: DadosAtaque
## Agarrão é a resposta a quem fica defendendo muito: com o jogador que já defendeu
## bloqueios_para_agarrar golpes em janela_bloqueios segundos, ou que está parado na guarda
## há tempo_guarda_para_agarrar segundos, a chance de agarrar é chance_agarrar_bloqueando.
## Fora disso é chance_agarrar (0 = nunca).
@export_range(0.0, 1.0, 0.05) var chance_agarrar_bloqueando: float = 0.75
@export_range(0.0, 1.0, 0.05) var chance_agarrar: float = 0.0
@export var bloqueios_para_agarrar: int = 3
@export var janela_bloqueios: float = 4.0
@export var tempo_guarda_para_agarrar: float = 1.5
## Depois de derrubar: às vezes provoca (taunt), às vezes aponta e ri (laugh, se houver);
## no resto volta direto para a luta.
@export_range(0.0, 1.0, 0.05) var chance_provocar_apos_derrubar: float = 0.35
@export_range(0.0, 1.0, 0.05) var chance_rir_apos_derrubar: float = 0.3
## Alcance do agarrão (px no tamanho 1.0) e quadro da animação em que a mão fecha.
@export var alcance_agarrar: float = 115.0
@export var quadro_pega: int = 3
## Onde o jogador fica enquanto é derrubado (px à frente) e quadro do impacto no chão.
@export var distancia_segura: float = 70.0
@export var quadro_impacto_derrubar: int = 6
## Depois de derrubar: ri do jogador por este tempo (s) além da animação.
@export var tempo_extra_rindo: float = 0.5

@export_group("Movimento")
## Velocidade de caminhada (px/s no tamanho 1.0).
@export var velocidade: float = 135.0
## Fator da velocidade na profundidade (como no Lutador).
@export_range(0.1, 1.0, 0.05) var fator_profundidade: float = 0.7
## Distância horizontal em que ele para, ao lado do jogador (px no tamanho 1.0).
@export var distancia_luta: float = 85.0
## Diferença de profundidade aceitável para considerar "alinhado".
@export var tolerancia_profundidade: float = 4.0
@export var aceleracao: float = 10.0
## Velocidade do walk igual à velocidade de movimento (ajuste fino).
@export var velocidade_anim_walk: float = 1.0

@export_group("Reação a golpes")
## Multiplicador do knockback do golpe.
@export var fator_empurrao: float = 2.5
## Empurrão para trás ao cair (px/s no tamanho 1.0).
@export var empurrao_queda: float = 260.0

@export_group("Voz")
## Gemido ao apanhar: toca só às vezes (sorteio + tempo mínimo), para não ficar repetitivo.
@export var voz_dano: AudioStream = preload("res://assets/audio/vozes/andread_dano.mp3")
## Grito ao ser derrotado (sempre toca).
@export var voz_morte: AudioStream = preload("res://assets/audio/vozes/andread_morte.mp3")
@export_range(0.0, 1.0, 0.05) var chance_voz_dano: float = 0.3
## Segundos mínimos entre dois gemidos.
@export var intervalo_voz_dano: float = 2.5
## Depois de tantos golpes calado, o próximo gemido é garantido (se o intervalo já passou).
@export var golpes_ate_voz_garantida: int = 6
## Variação aleatória do tom (+/-), para o mesmo som não soar idêntico.
@export var variacao_tom_voz: float = 0.07

@export_group("Arremessado")
## Deitado depois de ser arremessado (sem morrer), antes de levantar.
@export var tempo_deitado_arremesso: float = 0.7
## Arremesso do agarrão: quantas vezes mais longe que uma queda normal ele escorrega.
@export var forca_arremesso: float = 2.4
## Batendo em outro inimigo enquanto escorrega: o outro cai e perde dano_choque_arremesso.
@export var dano_choque_arremesso: int = 10
## Distância (px no tamanho 1.0) e diferença de profundidade em que o choque acontece.
@export var raio_choque_arremesso: float = 75.0
## Alcance (px) para o corpo arremessado bater num objeto quebrável (a caixa é sólida e
## segura o corpo antes do centro dela, por isso é maior que o alcance contra inimigos).
@export var raio_choque_objeto: float = 115.0
@export var profundidade_choque_arremesso: float = 34.0
## Abaixo desta velocidade (px/s no tamanho 1.0) já não derruba ninguém.
@export var velocidade_minima_choque: float = 140.0
## Velocidade da animação de levantar (a queda tocada de trás para frente).
@export var velocidade_levantar: float = 1.6

@export_group("Derrota")
## Segundos deitado, parado, antes de começar a piscar.
@export var tempo_deitado: float = 0.6
## Segundos piscando antes de sumir.
@export var tempo_piscando: float = 1.2

@export_group("Provocação")
## Fica com raiva quando o jogador provoca (tecla Y). Nem todo inimigo cai na provocação.
@export var cai_na_provocacao: bool = true
## Distância máxima (px no tamanho 1.0) para a provocação fazer efeito.
@export var alcance_provocacao: float = 420.0
## Segundos nervoso: não ataca nem defende (fica vulnerável). Apanhar não acaba a raiva.
@export var tempo_raiva: float = 1.3

@export_group("Perspectiva")
@export var y_fundo: float = 318.0
@export var y_frente: float = 536.0
@export var escala_fundo: float = 0.60
@export var escala_frente: float = 1.08
## Ligado se o desenho original olha para a direita.
@export var sprite_olha_para_direita: bool = true

## Quem ele persegue (o jogador). A fase define.
var alvo: Node2D
var vida: int
var estado: Estado = Estado.SEGUINDO

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sombra: Node2D = $Sombra
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox

var _escala := 1.0
var _hurtbox_base_y := 0.0
var _hitstop := 0.0
var _anim_terminou := false
var _tempo_no_chao := 0.0
var _olhando_esquerda := true
var _recarga := 0.0
var _ataque: DadosAtaque
var _combo_pendente := false
var _fila_combo: Array[DadosAtaque] = []   # próximos golpes da combinação em curso
var _ms_bloqueios: Array[int] = []          # quando o jogador defendeu golpes dele
var _tipo_ultimo_golpe := ""
var _ms_ultimo_golpe := -100000
var _repeticoes := 0
var _tempo_agarrado := 0.0
var _levantando := false
var _golpes_no_chao := 0          # golpes levados deitado nesta queda
var _voando := false              # arremessado e ainda rápido: derruba quem estiver no caminho
var _quem_arremessou: Node2D
var _ja_atingidos: Array[Inimigo] = []
var _objetos_atingidos: Array[Node2D] = []
var _bloqueios_seguidos := 0
var _guarda := 0.0
var _baixando_guarda := false
var _som_golpe: AudioStreamPlayer
var _som_acerto: AudioStreamPlayer
var _som_voz: AudioStreamPlayer
var _ultima_voz_ms := -100000
var _golpes_sem_voz := 0
var _recarga_pulo := 2.0
var _vel_pulo := 0.0
var _vitima: Node2D
var _derrubou := false
var _tempo_rindo := 0.0
var _tentou_pegar := false
var _acertou := false
var _alvo_atacava := false
var _alvo_no_ar := false
var _anti_aereo := false
var _recuo := 0.0
var _ultimo_ataque: DadosAtaque
var _golpes_seguidos := 0
var _ms_ultimo_dano := -100000
## Segundos de raiva que faltam (provocado). Enquanto > 0 não defende.
var _raiva := 0.0
var _tween_raiva: Tween
var _marca_raiva: Label


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	add_to_group(&"inimigos")
	vida = vida_max
	sprite.self_modulate = cor  # o piscar do golpe usa modulate; o tom fica
	hurtbox.dono = self
	hurtbox.defesa = _defende
	hurtbox.golpe_recebido.connect(_ao_receber_golpe)
	hitbox.dono = self
	hitbox.acertou.connect(_ao_acertar)
	hitbox.bloqueado.connect(func(_a: Hurtbox, _d: DadosAtaque) -> void:
		_hitstop = 0.05
		_ms_bloqueios.append(Time.get_ticks_msec()))
	sprite.animation_finished.connect(func() -> void: _anim_terminou = true)
	sprite.frame_changed.connect(_ao_mudar_quadro)
	_som_golpe = _criar_som()
	_som_acerto = _criar_som()
	_som_voz = _criar_som()
	_recarga = recarga_inicial
	_hurtbox_base_y = hurtbox.position.y
	_atualizar_perspectiva()
	sprite.play(ANIM_IDLE)


func _criar_som() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = &"Master"
	add_child(p)
	return p


func _tocar_som(p: AudioStreamPlayer, s: AudioStream, volume_db := 0.0, tom := 1.0) -> void:
	if s == null:
		return
	p.stream = s
	p.volume_db = volume_db
	p.pitch_scale = tom
	p.play()


func _physics_process(delta: float) -> void:
	if _hitstop > 0.0:
		_hitstop -= delta
		sprite.speed_scale = 0.0
		if _hitstop <= 0.0:
			sprite.speed_scale = 1.0
		return
	if _raiva > 0.0:
		_raiva -= delta
		if _raiva <= 0.0:
			_acalmar()
	if _voando:
		_checar_choque_arremessado()
	match estado:
		Estado.SEGUINDO:
			_seguir(delta)
		Estado.ATINGIDO:
			_frear(delta, 8.0)
			if _anim_terminou:
				if _raiva > 0.0:
					_entrar_raiva()  # apanhou nervoso: continua nervoso
				else:
					estado = Estado.SEGUINDO
		Estado.RAIVA:
			_frear(delta, 10.0)
		Estado.ATACANDO:
			_frear(delta, 12.0)
			if _anim_terminou:
				_terminar_ataque()
		Estado.BLOQUEANDO:
			_bloquear(delta)
		Estado.CAINDO:
			_frear(delta, 3.0)
			if _anim_terminou:
				estado = Estado.NO_CHAO
				_tempo_no_chao = 0.0
				velocity = Vector2.ZERO
		Estado.NO_CHAO:
			_no_chao(delta)
			return
		Estado.AGARRADO:
			velocity = Vector2.ZERO
			_tempo_agarrado += delta
			if _tempo_agarrado > 5.0:  # segurança: quem segurava sumiu
				soltar()
			_atualizar_perspectiva()
			return
		Estado.DERRUBADO:
			_derrubado(delta)
		Estado.PULANDO:
			_pulando(delta)
		Estado.AGARRANDO:
			_agarrando(delta)
		Estado.DERRUBANDO:
			_derrubando(delta)
		Estado.RINDO:
			_rindo(delta)
	move_and_slide()
	_atualizar_perspectiva()


func _frear(delta: float, forca: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-forca * delta))


# --------------------------------------------------------------------------- seguir

func _seguir(delta: float) -> void:
	if alvo == null or not is_instance_valid(alvo):
		velocity = Vector2.ZERO
		_animar(false)
		return
	# Fica do lado em que já está (não atravessa o jogador).
	var lado := signf(global_position.x - alvo.global_position.x)
	if lado == 0.0:
		lado = 1.0
	if _buscar_comida(delta):
		return
	if _ler_jogador(delta):
		return
	# Recuo: um passo para trás, saindo do alcance do golpe que o jogador começou.
	if _recuo > 0.0:
		_recuo -= delta
		velocity = velocity.lerp(Vector2(lado * velocidade * 1.2 * _escala, 0.0), 1.0 - exp(-aceleracao * 1.5 * delta))
		_virar_para(alvo.global_position.x)
		_animar(true)
		return
	var ponto := alvo.global_position + Vector2(lado * distancia_luta * _escala, 0.0)
	var dif := ponto - global_position
	var dir := Vector2.ZERO
	if absf(dif.x) > 6.0:
		dir.x = signf(dif.x)
	if absf(dif.y) > tolerancia_profundidade:
		dir.y = signf(dif.y)
	var alvo_vel := Vector2(dir.x, dir.y * fator_profundidade) * velocidade * _escala
	velocity = velocity.lerp(alvo_vel, 1.0 - exp(-aceleracao * delta))
	if dir == Vector2.ZERO and velocity.length() < 4.0:
		velocity = Vector2.ZERO
	_virar_para(alvo.global_position.x)
	_animar(velocity.length() > 8.0)
	# Só conta a recarga quando está perto (não ataca assim que entra na tela).
	var dx := absf(alvo.global_position.x - global_position.x)
	var perto := dx <= (distancia_luta + folga_alcance) * _escala
	if perto:
		_recarga -= delta
	_recarga_pulo -= delta
	if perto and _recarga <= 0.0 and _alinhado() and _alvo_pode_apanhar():
		_atacar()
		return
	# De média distância, às vezes chega pulando (com chute/soco no ar ou só o pulo).
	var dist_pulo := dx / maxf(_escala, 0.01)
	if _recarga_pulo <= 0.0 and dist_pulo >= distancia_pulo_min and dist_pulo <= distancia_pulo_max \
			and _alinhado() and _alvo_pode_apanhar():
		_recarga_pulo = randf_range(recarga_pulo_min, recarga_pulo_max)
		var d: DadosAtaque = null
		if randf() >= chance_pulo_simples:
			d = ataque_chute_aereo if randf() < 0.55 else ataque_soco_aereo
		_pular(d)


# --------------------------------------------------------------------------- comida

## Comida no chão que o jogador demorou a pegar (null = nenhuma).
func _comida_disponivel() -> Node2D:
	if not busca_comida or vida <= 0 or vida >= vida_max:
		return null
	var melhor: Node2D = null
	for item in get_tree().get_nodes_in_group(&"itens"):
		if item is Node2D and item.has_method(&"disponivel_para_inimigo") and item.disponivel_para_inimigo():
			if melhor == null or global_position.distance_to(item.global_position) \
					< global_position.distance_to(melhor.global_position):
				melhor = item
	return melhor


## Anda até a comida e come quando chega. true = está ocupado com isso.
func _buscar_comida(delta: float) -> bool:
	var item := _comida_disponivel()
	if item == null:
		return false
	var dif := item.global_position - global_position
	var alcance: Vector2 = item.get(&"alcance") if item.get(&"alcance") != null else Vector2(40, 14)
	if absf(dif.x) <= alcance.x * 0.6 and absf(dif.y) <= alcance.y * 0.6:
		item.comer_por(self)
		return true
	var dir := Vector2(signf(dif.x) if absf(dif.x) > 4.0 else 0.0, signf(dif.y) if absf(dif.y) > 4.0 else 0.0)
	var alvo_vel := Vector2(dir.x, dir.y * fator_profundidade) * velocidade * 1.15 * _escala
	velocity = velocity.lerp(alvo_vel, 1.0 - exp(-aceleracao * delta))
	_virar_para(item.global_position.x)
	_animar(velocity.length() > 8.0)
	return true


## Comeu (ItemComida): recupera uma fração da vida máxima.
func comer(item: Node) -> void:
	var fracao: float = item.get(&"cura_inimigo") if item and item.get(&"cura_inimigo") != null else 0.25
	vida = mini(vida_max, vida + maxi(1, roundi(fracao * vida_max)))
	vida_mudou.emit(vida, vida_max)
	_recarga = maxf(_recarga, 0.4)


func _alinhado() -> bool:
	var alcance := ataque_soco.alcance_profundidade if ataque_soco else 18.0
	return absf(alvo.global_position.y - global_position.y) <= minf(alcance, tolerancia_profundidade * 2.0)


func _alvo_pode_apanhar() -> bool:
	var hb := alvo.get_node_or_null(^"Hurtbox") as Hurtbox
	return hb == null or (hb.vulneravel and hb.monitorable)


# --------------------------------------------------------------------------- ataque

func _atacar() -> void:
	# Jogador que fica defendendo muito: agarra e derruba em vez de golpear.
	if ataque_derrubar and sprite.sprite_frames.has_animation(ANIM_GRAB):
		if randf() < (chance_agarrar_bloqueando if alvo_defende_muito() else chance_agarrar):
			_iniciar_agarrao()
			return
	var d: DadosAtaque
	if ataque_jab and randf() < chance_jab:
		d = ataque_jab
	else:
		d = ataque_soco if randf() < chance_soco else _escolher_chute()
	# Não repete o mesmo golpe toda hora (o jogador não decora o ritmo).
	if d == _ultimo_ataque and randf() < chance_variar:
		if d != ataque_jab and ataque_jab and randf() < 0.4:
			d = ataque_jab
		else:
			d = ataque_soco if _e_chute(d) else _escolher_chute()
	if d == null:
		d = ataque_soco if ataque_soco else ataque_chute
	if d == null:
		return
	_ultimo_ataque = d
	_fila_combo.clear()
	if randf() < chance_combo:
		_fila_combo = _montar_combo(d)
	_combo_pendente = not _fila_combo.is_empty()
	_iniciar_golpe(d)


## O jogador está defendendo demais? (muitos golpes defendidos há pouco, ou parado na guarda)
func alvo_defende_muito() -> bool:
	if alvo == null or not is_instance_valid(alvo):
		return false
	var agora := Time.get_ticks_msec()
	_ms_bloqueios.assign(_ms_bloqueios.filter(func(ms: int) -> bool: return agora - ms <= int(janela_bloqueios * 1000.0)))
	if _ms_bloqueios.size() >= bloqueios_para_agarrar:
		return true
	var bloqueando: bool = alvo.has_method(&"esta_bloqueando") and alvo.esta_bloqueando()
	return bloqueando and alvo.has_method(&"tempo_na_guarda") and alvo.tempo_na_guarda() >= tempo_guarda_para_agarrar


## Combinação que começa em `primeiro`: mais 1 até max_golpes_combo-1 golpes, mistura de
## socos e chutes (jab → soco → chute, soco → chute frontal, chute frontal → soco…).
func _montar_combo(primeiro: DadosAtaque) -> Array[DadosAtaque]:
	var fila: Array[DadosAtaque] = []
	var extra := randi_range(1, maxi(1, max_golpes_combo - 1))
	var atual := primeiro
	for i in extra:
		var opcoes: Array = []
		if atual == ataque_jab:
			opcoes = [ataque_soco, ataque_soco, ataque_jab, ataque_chute_frontal]
		elif atual == ataque_soco:
			opcoes = [ataque_chute, ataque_chute_frontal, ataque_jab]
		elif atual == ataque_chute_frontal:
			opcoes = [ataque_soco, ataque_jab, ataque_chute]
		else:
			opcoes = [ataque_soco, ataque_jab]
		opcoes = opcoes.filter(func(o) -> bool: return o != null and sprite.sprite_frames.has_animation((o as DadosAtaque).animacao))
		# não repete o mesmo golpe três vezes
		if fila.size() >= 1 and opcoes.size() > 1 and fila[-1] == atual:
			opcoes = opcoes.filter(func(o) -> bool: return o != atual)
		if opcoes.is_empty():
			break
		atual = opcoes.pick_random()
		fila.append(atual)
	return fila


## Quadro em que o golpe pode emendar no próximo da combinação.
func _quadro_emenda(d: DadosAtaque) -> int:
	if d.cancelar_a_partir_do_quadro >= 0:
		return d.cancelar_a_partir_do_quadro
	if d.quadros_ativos.is_empty():
		return 99
	return d.quadros_ativos[d.quadros_ativos.size() - 1] + 1


func _iniciar_golpe(d: DadosAtaque) -> void:
	hitbox.desligar()
	_ataque = d
	estado = Estado.ATACANDO
	if alvo and is_instance_valid(alvo):
		_virar_para(alvo.global_position.x)
	hitbox.iniciar_golpe(d)
	_atualizar_hitbox()
	_tocar(d.animacao)


func _ao_mudar_quadro() -> void:
	if (estado != Estado.ATACANDO and estado != Estado.PULANDO) or _ataque == null:
		return
	# Combinação: emenda o próximo golpe sem voltar para a guarda.
	if _combo_pendente and estado == Estado.ATACANDO and sprite.frame >= _quadro_emenda(_ataque):
		var proximo: DadosAtaque = _fila_combo.pop_front() if not _fila_combo.is_empty() else null
		_combo_pendente = not _fila_combo.is_empty()
		# O jogador saiu do alcance (empurrão, recuou, caiu): para a combinação.
		var perto: bool = alvo != null and is_instance_valid(alvo) \
				and absf(alvo.global_position.x - global_position.x) <= (distancia_luta + folga_alcance * 2.0) * _escala
		if proximo and perto and _alvo_pode_apanhar():
			_virar_para(alvo.global_position.x)
			_iniciar_golpe(proximo)
			return
		_combo_pendente = false
		_fila_combo.clear()
	var ativo := _ataque.quadros_ativos.has(sprite.frame)
	if ativo and not hitbox.esta_ligada():
		_atualizar_hitbox()
		hitbox.ligar()
		_tocar_som(_som_golpe, _ataque.som_golpe, -4.0, 0.9)
	elif not ativo and hitbox.esta_ligada():
		hitbox.desligar()


func _ao_acertar(_alvo: Hurtbox, d: DadosAtaque) -> void:
	_acertou = true
	_som_golpe.stop()
	_tocar_som(_som_acerto, d.som_acerto, 0.0, 0.9)
	_hitstop = d.hitstop


func _terminar_ataque() -> void:
	hitbox.desligar()
	_ataque = null
	# Acertou: continua pressionando; errou: espera o normal.
	if _acertou:
		_recarga = randf_range(recarga_apos_acerto_min, recarga_apos_acerto_max)
	else:
		_recarga = randf_range(recarga_min, recarga_max)
	_acertou = false
	estado = Estado.SEGUINDO
	_bloqueios_seguidos = 0


func _atualizar_hitbox() -> void:
	var lado := -1.0 if _olhando_esquerda else 1.0
	hitbox.scale = Vector2(lado * _escala, _escala)


# --------------------------------------------------------------------------- defesa

## Callable da Hurtbox: true = bloqueou (o golpe não entra).
func _defende(dados: DadosAtaque, hb: Hitbox) -> bool:
	var repetitivo := _registrar_golpe(dados)
	var atacante: Node2D = hb.dono if hb else null
	if atacante == null or _raiva > 0.0:
		return false  # nervoso (provocado) não defende
	var lado := signf(atacante.global_position.x - global_position.x)
	match estado:
		Estado.BLOQUEANDO:
			if _baixando_guarda:
				return false
			if lado != 0.0 and (lado < 0.0) != _olhando_esquerda:
				return false  # pelas costas
		Estado.SEGUINDO, Estado.ATINGIDO:
			# Repetiu o mesmo tipo de golpe: defende com chance alta, até saindo do atordoamento.
			var le_padrao := repetitivo and randf() < chance_bloqueio_repetitivo
			if not le_padrao:
				if estado == Estado.ATINGIDO:
					return false  # atordoado só defende golpe repetitivo
				if _bloqueios_seguidos >= max_bloqueios_seguidos or randf() >= chance_bloqueio:
					_bloqueios_seguidos = 0
					return false
			_virar_para(atacante.global_position.x)
			_entrar_guarda()
		_:
			return false  # atacando, atordoado ou caído: não defende
	_bloqueios_seguidos += 1
	_guarda = tempo_guarda
	velocity = Vector2(-lado * dados.knockback.x * fator_empurrao_defesa * _escala, 0.0)
	_hitstop = 0.05
	_tocar_som(_som_acerto, dados.som_acerto, -10.0, 1.6)
	return true


func _bloquear(delta: float) -> void:
	_frear(delta, 10.0)
	if _baixando_guarda:
		if _anim_terminou:
			_baixando_guarda = false
			estado = Estado.SEGUINDO
			_recarga = minf(_recarga, recarga_apos_bloqueio)
		return
	_guarda -= delta
	if _guarda <= 0.0 and _anim_terminou:
		_baixando_guarda = true
		_tocar(ANIM_BLOCK_END)


func _animar(andando: bool) -> void:
	if andando:
		if sprite.animation != ANIM_WALK:
			sprite.play(ANIM_WALK)
		sprite.speed_scale = clampf(velocity.length() / maxf(velocidade * _escala, 1.0), 0.5, 1.5) * velocidade_anim_walk
	else:
		if sprite.animation != ANIM_IDLE:
			sprite.play(ANIM_IDLE)
		sprite.speed_scale = 1.0


func _virar_para(x: float) -> void:
	if absf(x - global_position.x) > 2.0:
		_olhando_esquerda = x < global_position.x
		sprite.flip_h = _olhando_esquerda == sprite_olha_para_direita


func _tocar(anim: StringName) -> void:
	_anim_terminou = false
	sprite.speed_scale = 1.0
	sprite.play(anim)
	sprite.frame = 0


# --------------------------------------------------------------------------- golpes

func _ao_receber_golpe(dados: DadosAtaque, hb: Hitbox) -> void:
	if estado == Estado.CAINDO or estado == Estado.NO_CHAO or estado == Estado.DERRUBADO:
		return
	# Apanhar interrompe o golpe e a guarda.
	_soltar_vitima()
	hurtbox.vulneravel = true
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_baixando_guarda = false
	_recarga = maxf(_recarga, recarga_apos_bloqueio + 0.4)
	var atacante: Node2D = hb.dono if hb and hb.dono else null
	vida = maxi(vida - _dano_de(dados, atacante), 0)
	vida_mudou.emit(vida, vida_max)
	var lado := signf(global_position.x - atacante.global_position.x) if atacante else -1.0
	if lado == 0.0:
		lado = 1.0
	if atacante:
		_virar_para(atacante.global_position.x)
	_piscar_branco()
	if vida == 0:
		_cair(lado)
		return
	_talvez_gemer()
	_hitstop = dados.hitstop
	if _contar_golpe_seguido() >= golpes_para_cair:
		_ir_ao_chao(lado)  # apanhou demais sem respiro
		return
	velocity = Vector2(lado * dados.knockback.x * fator_empurrao * _escala, 0.0)
	estado = Estado.ATINGIDO
	_tocar(ANIM_HIT_BODY if _e_chute(dados) else ANIM_HIT_HEAD)


func _e_chute(dados: DadosAtaque) -> bool:
	return dados.categoria == DadosAtaque.Categoria.CHUTE_FRACO \
		or dados.categoria == DadosAtaque.Categoria.CHUTE_FORTE


func _piscar_branco() -> void:
	sprite.modulate = Color(2.2, 2.2, 2.2)
	var t := create_tween()
	t.tween_interval(0.06)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.1)


func _cair(lado: float) -> void:
	_parar_raiva()
	estado = Estado.CAINDO
	hurtbox.set_deferred(&"monitorable", false)  # no chão não apanha mais
	velocity = Vector2(lado * empurrao_queda * _escala, 0.0)
	_tocar(ANIM_KNOCKDOWN)
	derrotado.emit()
	_falar(voz_morte, 0.5 * variacao_tom_voz)


func _no_chao(delta: float) -> void:
	_tempo_no_chao += delta
	if _tempo_no_chao < tempo_deitado:
		return
	var t := _tempo_no_chao - tempo_deitado
	if t < tempo_piscando:
		visible = int(t * 14.0) % 2 == 0
		return
	visible = false
	sumiu.emit()
	queue_free()


# --------------------------------------------------------------------------- perspectiva

func _atualizar_perspectiva() -> void:
	var t := clampf(inverse_lerp(y_fundo, y_frente, global_position.y), 0.0, 1.0)
	_escala = lerpf(escala_fundo, escala_frente, t)
	sprite.scale = Vector2.ONE * _escala
	sombra.scale = Vector2.ONE * _escala
	hurtbox.position = Vector2(0.0, _hurtbox_base_y * _escala)
	hurtbox.scale = Vector2.ONE * _escala
	_atualizar_hitbox()


# --------------------------------------------------------------------------- voz

## Gemido ao apanhar só de vez em quando: respeita o intervalo mínimo, sorteia a chance
## e garante um gemido depois de vários golpes calado.
func _talvez_gemer() -> void:
	_golpes_sem_voz += 1
	if Time.get_ticks_msec() - _ultima_voz_ms < int(intervalo_voz_dano * 1000.0):
		return
	if _golpes_sem_voz < golpes_ate_voz_garantida and randf() >= chance_voz_dano:
		return
	_falar(voz_dano, variacao_tom_voz)


func _falar(som: AudioStream, variacao: float) -> void:
	if som == null:
		return
	_golpes_sem_voz = 0
	_ultima_voz_ms = Time.get_ticks_msec()
	_tocar_som(_som_voz, som, 0.0, randf_range(1.0 - variacao, 1.0 + variacao))


func _escolher_chute() -> DadosAtaque:
	if ataque_chute_frontal and (ataque_chute == null or randf() < chance_chute_frontal):
		return ataque_chute_frontal
	return ataque_chute


# --------------------------------------------------------------------------- agarrado / arremessado

## Dá para agarrar agora? (de pé, sem estar caído nem já seguro)
func pode_ser_agarrado() -> bool:
	return vida > 0 and estado in [Estado.SEGUINDO, Estado.ATACANDO, Estado.BLOQUEANDO, Estado.ATINGIDO, Estado.RAIVA]


func esta_agarrado() -> bool:
	return estado == Estado.AGARRADO


## Chance (0..1) de um agarrão pegar agora: sobe com a vida perdida e os golpes seguidos.
func chance_de_ser_agarrado() -> float:
	var dano := 1.0 - float(vida) / maxf(float(vida_max), 1.0)
	return clampf(chance_ser_agarrado_base + chance_ser_agarrado_por_dano * dano
			+ chance_ser_agarrado_por_golpe * float(_golpes_seguidos_agora()), 0.0, maxf(0.95, chance_ser_agarrado_base))


## Conta um golpe recebido na sequência (zera se passou da janela) e devolve o total.
func _contar_golpe_seguido() -> int:
	_golpes_seguidos = _golpes_seguidos_agora() + 1
	_ms_ultimo_dano = Time.get_ticks_msec()
	return _golpes_seguidos


func _golpes_seguidos_agora() -> int:
	if Time.get_ticks_msec() - _ms_ultimo_dano > int(janela_golpes_seguidos * 1000.0):
		return 0
	return _golpes_seguidos


## Vai ao chão sem morrer (pancada seguida): escorrega para longe de quem bate e levanta.
func _ir_ao_chao(lado: float) -> void:
	_parar_raiva()
	_golpes_seguidos = 0
	estado = Estado.DERRUBADO
	_levantando = false
	_tempo_no_chao = 0.0
	_golpes_no_chao = 0
	hurtbox.set_deferred(&"monitorable", false)  # no chão não apanha
	velocity = Vector2(lado * empurrao_queda * 1.3 * _escala, 0.0)
	_tocar(ANIM_KNOCKDOWN)


## Caído (derrubado, ainda não levantando): dá para levar o soco no chão.
func pode_levar_golpe_no_chao() -> bool:
	return vida > 0 and estado == Estado.DERRUBADO and not _levantando and _golpes_no_chao < golpes_no_chao_max


## Soco no chão: leva o dano deitado. Sem vida, fica no chão (derrota) em vez de levantar.
func levar_golpe_no_chao(dados: DadosAtaque, por: Node2D) -> bool:
	if not pode_levar_golpe_no_chao():
		return false
	vida = maxi(vida - _dano_de(dados, por), 0)
	vida_mudou.emit(vida, vida_max)
	_piscar_branco()
	_hitstop = dados.hitstop
	_golpes_no_chao += 1
	if _golpes_no_chao >= golpes_no_chao_max:
		# Já apanhou o que aguenta deitado: levanta assim que puder (não fica no chão apanhando).
		_tempo_no_chao = maxf(_tempo_no_chao, tempo_deitado_arremesso - 0.15)
	if vida == 0:
		_parar_raiva()
		estado = Estado.NO_CHAO
		_tempo_no_chao = 0.0
		velocity = Vector2.ZERO
		derrotado.emit()
		_falar(voz_morte, 0.5 * variacao_tom_voz)
	else:
		_talvez_gemer()
	return true


## Golpe que ele está dando agora (no chão ou pulando); null se não está atacando.
## A Akemi lê isto para ajeitar a guarda antes do impacto.
func ataque_em_curso() -> DadosAtaque:
	if vida <= 0 or not (estado == Estado.ATACANDO or estado == Estado.PULANDO):
		return null
	return _ataque


## Pulando (pulo, chute ou soco aéreo): alvo do chute anti-aéreo da Akemi.
func esta_pulando() -> bool:
	return vida > 0 and estado == Estado.PULANDO


## Fora do chão agora (nos quadros do ar do pulo): os golpes no chão passam por baixo.
func esta_no_ar() -> bool:
	if not esta_pulando():
		return false
	var ar: Array = QUADROS_NO_AR.get(sprite.animation, [99, 99])
	return sprite.frame >= ar[0] and sprite.frame <= ar[1]


## Chute anti-aéreo: pega no ar (a hurtbox está desligada lá), corta o golpe dele e
## derruba para longe de quem chutou. Sem vida, cai de vez.
func levar_golpe_no_ar(dados: DadosAtaque, por: Node2D) -> bool:
	if not esta_no_ar():
		return false
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	hurtbox.vulneravel = true
	vida = maxi(vida - _dano_de(dados, por), 0)
	vida_mudou.emit(vida, vida_max)
	_piscar_branco()
	_hitstop = dados.hitstop
	var lado := 1.0 if global_position.x >= por.global_position.x else -1.0
	if vida == 0:
		_cair(lado)
	else:
		_ir_ao_chao(lado)
		_talvez_gemer()
	return true


## Alguém tentou agarrar. Pode pegar ou não (chance_de_ser_agarrado); se não pegou,
## ele se defende (devolve false). Pegou: para tudo e fica atordoado na mão de quem agarrou.
func agarrar(por: Node2D) -> bool:
	if not pode_ser_agarrado():
		return false
	# Quanto mais machucado e mais pancada seguida, mais fácil de pegar; senão se defende.
	if randf() >= chance_de_ser_agarrado():
		if por:
			_virar_para(por.global_position.x)
		_entrar_guarda()
		_guarda = tempo_guarda
		_recarga = minf(_recarga, recarga_apos_bloqueio)
		return false
	_ficar_preso(por)
	return true


## Counter attack do jogador: o golpe dele foi aparado no tempo certo e quem defendeu
## segura o braço/perna. Diferente do agarrão comum, aqui a vida não importa.
## `pela_perna`: o golpe aparado foi um chute (ele fica preso pela perna).
func prender_no_contra(por: Node2D, pela_perna := false) -> bool:
	if not pode_ser_preso_no_contra():
		return false
	_ficar_preso(por, pela_perna)
	return true


func pode_ser_preso_no_contra() -> bool:
	return vida > 0 and estado in [Estado.ATACANDO, Estado.SEGUINDO, Estado.ATINGIDO,
			Estado.BLOQUEANDO, Estado.RAIVA]


func _ficar_preso(por: Node2D, pela_perna := false) -> void:
	_parar_raiva()
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_baixando_guarda = false
	velocity = Vector2.ZERO
	estado = Estado.AGARRADO
	_tempo_agarrado = 0.0
	if por:
		_virar_para(por.global_position.x)
	var anim := ANIM_HIT_BODY if pela_perna else ANIM_HIT_HEAD
	_tocar(anim)
	sprite.frame = mini(2, sprite.sprite_frames.get_frame_count(anim) - 1)
	sprite.pause()


## Quem segura o posiciona (ponto no chão).
func segurar_em(pos: Vector2) -> void:
	global_position = pos
	_atualizar_perspectiva()


## Escapou / foi solto sem arremesso.
func soltar() -> void:
	if estado != Estado.AGARRADO:
		return
	estado = Estado.SEGUINDO
	_recarga = maxf(_recarga, 0.6)
	sprite.play(ANIM_IDLE)


## Arremessado: leva o dano e vai ao chão. Se ainda tem vida, levanta depois.
func ser_arremessado(dados: DadosAtaque, por: Node2D) -> void:
	if estado == Estado.CAINDO or estado == Estado.NO_CHAO or estado == Estado.DERRUBADO:
		return
	_parar_raiva()
	var lado := signf(global_position.x - por.global_position.x) if por else 1.0
	if lado == 0.0:
		lado = 1.0
	vida = maxi(vida - (_dano_de(dados, por) if dados else 20), 0)
	vida_mudou.emit(vida, vida_max)
	_piscar_branco()
	# Arremesso do agarrão: vai bem mais longe e derruba quem estiver no caminho.
	var arremesso: bool = dados != null and dados.categoria == DadosAtaque.Categoria.ARREMESSO
	if vida == 0:
		_cair(lado)
		if arremesso:
			velocity *= forca_arremesso
			_virar_projetil(por)
		return
	_talvez_gemer()
	estado = Estado.DERRUBADO
	_levantando = false
	_tempo_no_chao = 0.0
	_golpes_no_chao = 0
	hurtbox.set_deferred(&"monitorable", false)  # no chão não apanha
	velocity = Vector2(lado * empurrao_queda * _escala, 0.0)
	_tocar(ANIM_KNOCKDOWN)
	if arremesso:
		velocity *= forca_arremesso
		_virar_projetil(por)


## Arremessado: enquanto escorrega rápido, derruba os outros inimigos em que bater.
func _virar_projetil(por: Node2D) -> void:
	_voando = true
	_quem_arremessou = por
	_ja_atingidos.clear()
	_objetos_atingidos.clear()


func _checar_choque_arremessado() -> void:
	if not (estado == Estado.DERRUBADO or estado == Estado.CAINDO) or absf(velocity.x) < velocidade_minima_choque * _escala:
		_voando = false
		return
	for n in get_tree().get_nodes_in_group(&"inimigos"):
		var outro := n as Inimigo
		if outro == null or outro == self or outro in _ja_atingidos or not outro.pode_ser_atingido_por_arremessado():
			continue
		var dx := absf(outro.global_position.x - global_position.x)
		var dy := absf(outro.global_position.y - global_position.y)
		if dx <= raio_choque_arremesso * _escala and dy <= profundidade_choque_arremesso:
			_ja_atingidos.append(outro)
			outro.ser_atingido_por_arremessado(self, _quem_arremessou)
			velocity.x *= 0.55  # perde força no choque
			_hitstop = 0.08
	# Objetos quebráveis no caminho (caixas): levam um golpe cada, como um soco.
	for n in get_tree().get_nodes_in_group(&"quebraveis"):
		var obj := n as Node2D
		if obj == null or obj in _objetos_atingidos or obj.get(&"quebrada") == true or not obj.has_method(&"levar_golpe"):
			continue
		var dx := absf(obj.global_position.x - global_position.x)
		var dy := absf(obj.global_position.y - global_position.y)
		if dx <= raio_choque_objeto * _escala and dy <= profundidade_choque_arremesso + 10.0:
			_objetos_atingidos.append(obj)
			obj.levar_golpe(self)
			_hitstop = maxf(_hitstop, 0.05)


## De pé (ou atacando, bloqueando...): dá para ser derrubado por um corpo arremessado.
func pode_ser_atingido_por_arremessado() -> bool:
	return vida > 0 and estado not in [Estado.CAINDO, Estado.NO_CHAO, Estado.DERRUBADO, Estado.AGARRADO]


## Levou com um inimigo arremessado em cima: cai para o lado em que o outro vinha e perde vida.
func ser_atingido_por_arremessado(corpo: Node2D, _quem_arremessou_por: Node2D) -> void:
	_soltar_vitima()
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_fila_combo.clear()
	var lado := signf(corpo.velocity.x) if corpo is CharacterBody2D and corpo.velocity.x != 0.0 \
			else signf(global_position.x - corpo.global_position.x)
	if lado == 0.0:
		lado = 1.0
	vida = maxi(vida - dano_choque_arremesso, 0)
	vida_mudou.emit(vida, vida_max)
	_piscar_branco()
	_hitstop = 0.08
	_tocar_som(_som_acerto, _som_choque(), 0.0, 0.85)
	if vida == 0:
		_cair(lado)
	else:
		_talvez_gemer()
		_ir_ao_chao(lado)


func _som_choque() -> AudioStream:
	return ataque_chute.som_acerto if ataque_chute else null


func _derrubado(delta: float) -> void:
	_frear(delta, 3.0)
	if _levantando:
		if _anim_terminou:
			_levantando = false
			sprite.speed_scale = 1.0
			hurtbox.set_deferred(&"monitorable", true)
			estado = Estado.SEGUINDO
			_recarga = maxf(_recarga, 0.8)
			sprite.play(ANIM_IDLE)
		return
	if not _anim_terminou:
		return
	velocity = Vector2.ZERO
	_tempo_no_chao += delta
	if _tempo_no_chao >= tempo_deitado_arremesso:
		_levantando = true
		if sprite.sprite_frames.has_animation(ANIM_GET_UP):
			_tocar(ANIM_GET_UP)
		else:
			# Sem a animação própria: a queda de trás para frente.
			_anim_terminou = false
			sprite.play_backwards(ANIM_KNOCKDOWN)
			sprite.speed_scale = velocidade_levantar


# --------------------------------------------------------------------------- leitura do jogador

## Anota o golpe que chegou e diz se ele já é repetitivo (mesmo tipo seguido demais).
func _registrar_golpe(dados: DadosAtaque) -> bool:
	var tipo := "chute" if _e_chute(dados) else "soco"
	var agora := Time.get_ticks_msec()
	if tipo == _tipo_ultimo_golpe and agora - _ms_ultimo_golpe <= int(janela_repeticao * 1000.0):
		_repeticoes += 1
	else:
		_repeticoes = 1
	_tipo_ultimo_golpe = tipo
	_ms_ultimo_golpe = agora
	return _repeticoes > golpes_repetidos_tolerados


# --------------------------------------------------------------------------- provocação

## O jogador provocou. Se ele cai na provocação (e está perto, de pé e livre), fica
## nervoso por `tempo_raiva`: para, treme, não ataca nem defende. Devolve true se caiu.
func ser_provocado(por: Node2D) -> bool:
	if not cai_na_provocacao or vida <= 0 or por == null:
		return false
	if not estado in [Estado.SEGUINDO, Estado.BLOQUEANDO, Estado.ATINGIDO, Estado.RAIVA]:
		return false
	if absf(por.global_position.x - global_position.x) > alcance_provocacao * _escala:
		return false
	_virar_para(por.global_position.x)
	_raiva = tempo_raiva
	if estado != Estado.ATINGIDO:
		_entrar_raiva()
	return true


func esta_com_raiva() -> bool:
	return _raiva > 0.0


## Animação provisória da raiva: respiração acelerada, vermelho pulsando e "!!" na cabeça.
## Quando houver a animação própria ("angry"), ela é usada no lugar.
func _entrar_raiva() -> void:
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_baixando_guarda = false
	estado = Estado.RAIVA
	if sprite.sprite_frames.has_animation(&"angry"):
		_tocar(&"angry")
	else:
		_tocar(ANIM_IDLE)
		sprite.speed_scale = 2.6
	if _tween_raiva == null or not _tween_raiva.is_valid():
		_tween_raiva = create_tween().set_loops()
		_tween_raiva.tween_property(sprite, "modulate", Color(1.6, 0.55, 0.5), 0.12)
		_tween_raiva.tween_property(sprite, "modulate", Color(1.15, 0.85, 0.8), 0.12)
	if _marca_raiva == null:
		_marca_raiva = Label.new()
		_marca_raiva.text = "!!"
		_marca_raiva.add_theme_font_size_override(&"font_size", 34)
		_marca_raiva.add_theme_color_override(&"font_color", Color(1.0, 0.25, 0.15))
		_marca_raiva.add_theme_color_override(&"font_outline_color", Color.BLACK)
		_marca_raiva.add_theme_constant_override(&"outline_size", 8)
		_marca_raiva.position = Vector2(-14, -290)
		_marca_raiva.z_index = 10
		add_child(_marca_raiva)
	_marca_raiva.position.y = -290.0 * _escala
	_marca_raiva.visible = true


## A raiva passou: volta a lutar, e vem com tudo (ataca logo).
func _acalmar() -> void:
	_parar_raiva()
	if estado == Estado.RAIVA:
		estado = Estado.SEGUINDO
		_recarga = 0.0
		sprite.play(ANIM_IDLE)


func _parar_raiva() -> void:
	_raiva = 0.0
	if _tween_raiva and _tween_raiva.is_valid():
		_tween_raiva.kill()
	_tween_raiva = null
	sprite.modulate = Color.WHITE
	sprite.speed_scale = 1.0
	if _marca_raiva:
		_marca_raiva.visible = false


func _entrar_guarda() -> void:
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	estado = Estado.BLOQUEANDO
	_baixando_guarda = false
	_tocar(ANIM_BLOCK)


# --------------------------------------------------------------------------- pulo / golpes no ar

## Pula na direção do jogador; com d = chute/soco no ar, sem d = só o pulo.
## A altura do pulo está desenhada nos quadros; aqui ele só avança, para pousar na distância de luta.
func _pular(d: DadosAtaque) -> void:
	var anim: StringName = d.animacao if d else ANIM_JUMP
	if not sprite.sprite_frames.has_animation(anim):
		return
	hitbox.desligar()
	_ataque = d
	_combo_pendente = false
	estado = Estado.PULANDO
	var falta := 0.0
	if alvo and is_instance_valid(alvo):
		_virar_para(alvo.global_position.x)
		falta = absf(alvo.global_position.x - global_position.x) - distancia_luta * _escala
	if d:
		hitbox.iniciar_golpe(d)
		_atualizar_hitbox()
	_tocar(anim)
	var ar: Array = QUADROS_NO_AR.get(anim, [1, sprite.sprite_frames.get_frame_count(anim) - 2])
	var tempo_ar := float(ar[1] - ar[0] + 1) / maxf(sprite.sprite_frames.get_animation_speed(anim), 1.0)
	var lado := -1.0 if _olhando_esquerda else 1.0
	_vel_pulo = lado * clampf(falta / maxf(tempo_ar, 0.1), 0.0, velocidade_pulo * _escala)


func _pulando(_delta: float) -> void:
	var ar: Array = QUADROS_NO_AR.get(sprite.animation, [99, 99])
	var no_ar: bool = sprite.frame >= ar[0] and sprite.frame <= ar[1]
	velocity = Vector2(_vel_pulo if no_ar else 0.0, 0.0)
	hurtbox.vulneravel = not no_ar  # no ar os golpes da Akemi (no chão) passam por baixo
	if _anim_terminou:
		hurtbox.vulneravel = true
		_terminar_ataque()


# --------------------------------------------------------------------------- agarrão / derrubar / rir

func _iniciar_agarrao() -> void:
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_vitima = null
	_derrubou = false
	_tentou_pegar = false
	estado = Estado.AGARRANDO
	if alvo and is_instance_valid(alvo):
		_virar_para(alvo.global_position.x)
	_tocar(ANIM_GRAB)


func _agarrando(delta: float) -> void:
	_frear(delta, 12.0)
	if sprite.animation == ANIM_GRAB:
		if not _tentou_pegar and sprite.frame >= quadro_pega:
			_tentou_pegar = true
			if _tentar_pegar():
				return
		if _anim_terminou:
			_tocar(ANIM_GRAB_END)  # errou: volta à guarda
	elif _anim_terminou:
		_terminar_ataque()


## A mão fechou: pega o jogador se ele está na frente, perto e na mesma faixa.
func _tentar_pegar() -> bool:
	if alvo == null or not is_instance_valid(alvo) or not alvo.has_method(&"ser_agarrada"):
		return false
	var lado := -1.0 if _olhando_esquerda else 1.0
	var frente := (alvo.global_position.x - global_position.x) * lado
	var alcance_y := ataque_soco.alcance_profundidade if ataque_soco else 18.0
	if frente < 0.0 or frente > alcance_agarrar * _escala \
			or absf(alvo.global_position.y - global_position.y) > alcance_y:
		return false
	if not alvo.ser_agarrada(self):
		return false
	_vitima = alvo
	estado = Estado.DERRUBANDO
	_tocar(ANIM_TAKEDOWN)
	_posicionar_vitima()
	return true


func _derrubando(_delta: float) -> void:
	velocity = Vector2.ZERO
	_posicionar_vitima()
	if not _derrubou and sprite.frame >= quadro_impacto_derrubar:
		_derrubou = true
		var v := _vitima
		_vitima = null
		if is_instance_valid(v):
			v.ser_derrubada(ataque_derrubar, self)
		if ataque_derrubar:
			_tocar_som(_som_acerto, ataque_derrubar.som_acerto, 0.0, 0.8)
			_hitstop = ataque_derrubar.hitstop
	if _anim_terminou:
		_depois_de_derrubar()


## Derrubou: às vezes provoca, às vezes aponta e ri, às vezes só volta para a luta.
func _depois_de_derrubar() -> void:
	var r := randf()
	if r < chance_rir_apos_derrubar:
		if sprite.sprite_frames.has_animation(ANIM_RIR):
			rir(ANIM_RIR)
		else:
			_terminar_ataque()  # sem os quadros de rir ainda: só volta para a luta
	elif r < chance_rir_apos_derrubar + chance_provocar_apos_derrubar:
		rir(ANIM_TAUNT)
	else:
		_terminar_ataque()


func _posicionar_vitima() -> void:
	if _vitima and is_instance_valid(_vitima) and _vitima.has_method(&"ser_segurada_em"):
		var lado := -1.0 if _olhando_esquerda else 1.0
		_vitima.ser_segurada_em(global_position + Vector2(lado * distancia_segura * _escala, 0.0))


## Larga o jogador sem derrubar (apanhou no meio do agarrão etc.).
func _soltar_vitima() -> void:
	if _vitima and is_instance_valid(_vitima) and _vitima.has_method(&"soltar_agarrada"):
		_vitima.soltar_agarrada()
	_vitima = null


## Provoca (taunt) ou aponta e ri (laugh) do jogador caído (depois de derrubar, ou quando o
## jogador perde). Sem `anim`: ri se tiver a animação, senão provoca.
func rir(anim: StringName = &"") -> void:
	if vida <= 0 or estado in [Estado.CAINDO, Estado.NO_CHAO, Estado.DERRUBADO, Estado.AGARRADO]:
		return
	if anim == &"":
		anim = ANIM_RIR if sprite.sprite_frames.has_animation(ANIM_RIR) else ANIM_TAUNT
	if not sprite.sprite_frames.has_animation(anim):
		return
	_parar_raiva()
	hitbox.desligar()
	_ataque = null
	_combo_pendente = false
	_soltar_vitima()
	hurtbox.vulneravel = true
	velocity = Vector2.ZERO
	estado = Estado.RINDO
	_tempo_rindo = 0.0
	if alvo and is_instance_valid(alvo):
		_virar_para(alvo.global_position.x)
	_tocar(anim)


func _rindo(delta: float) -> void:
	_frear(delta, 10.0)
	if not _anim_terminou:
		return
	_tempo_rindo += delta
	# Sem alvo (o jogador perdeu): fica no último quadro, apontando.
	if _tempo_rindo >= tempo_extra_rindo and alvo != null and is_instance_valid(alvo):
		estado = Estado.SEGUINDO
		_recarga = maxf(_recarga, recarga_min)
		sprite.play(ANIM_IDLE)


# --------------------------------------------------------------------------- leitura do jogador (IA)

## Observa o jogador a cada quadro (seguindo): pune golpe que terminou perto, recua de golpe
## que começou, prepara o anti-aéreo. Devolve true se já agiu (começou um golpe).
func _ler_jogador(_delta: float) -> bool:
	var l := alvo as Lutador
	if l == null:
		return false
	var dx := absf(alvo.global_position.x - global_position.x)
	var perto := dx <= (distancia_luta + folga_alcance + 40.0) * _escala
	var atacando := l.estado in [Lutador.Estado.PUNCH, Lutador.Estado.KICK]
	var no_ar := l.altura > l.piso + 1.0
	# Começou um golpe colado nele (e ele não vai atacar já): às vezes dá um passo para trás.
	if atacando and not _alvo_atacava and perto and _recarga > 0.25 and randf() < chance_recuar:
		_recuo = tempo_recuo
	# O golpe acabou e ela está perto: pune antes de ela se recompor.
	if _alvo_atacava and not atacando and perto and randf() < chance_punir:
		_recarga = minf(_recarga, 0.05)
		_recuo = 0.0
	_alvo_atacava = atacando
	# Pulou perto dele: espera ela descer e soca (anti-aéreo).
	if no_ar and not _alvo_no_ar:
		_anti_aereo = perto and randf() < chance_anti_aereo
	_alvo_no_ar = no_ar
	if _anti_aereo and no_ar and l.vel_altura < 0.0 and perto and _alinhado():
		_anti_aereo = false
		var d := ataque_soco if ataque_soco else ataque_jab
		if d:
			_virar_para(alvo.global_position.x)
			_ultimo_ataque = d
			_combo_pendente = false
			_iniciar_golpe(d)
			return true
	if not no_ar:
		_anti_aereo = false
	return false


## Dano que um golpe faz nele: o do golpe, ajustado pela ficha de quem bateu (POWER / GRAPPLING).
func _dano_de(dados: DadosAtaque, atacante: Node) -> int:
	if atacante and atacante.has_method(&"dano_em_inimigo"):
		return atacante.dano_em_inimigo(dados)
	return dados.dano
