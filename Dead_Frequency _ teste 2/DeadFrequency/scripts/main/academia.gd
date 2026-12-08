extends Node2D
## Academia: troca a Akemi (que fica na cena para editar/testar direto) pelo lutador
## escolhido na seleção (Jogo.lutador_escolhido).

const CENAS_LUTADORES := {
	"AKEMI SATO": "res://scenes/personagens/akemi_sato.tscn",
	"DAVI SILVA": "res://scenes/personagens/davi_silva.tscn",
}

@onready var mundo: Node2D = $Mundo


## Modo de jogo desta fase (relógio e regras do HUD).
## Academia: contagem regressiva de 10 minutos (10:00 → 00:00).
@export var modo: EstadoCombate.Modo = EstadoCombate.Modo.ARCADE
## Tempo da contagem regressiva desta fase (s). Só vale para esta fase; as regras gerais
## do arcade (180 s por seção, 99 s chefe) continuam em RegrasCombate.
@export var tempo_limite: int = 600
## Arcade com tempo de chefe (regras.tempo_chefe) em vez de tempo_limite.
@export var tempo_de_chefe: bool = false
## Relógio em segundos com 2 dígitos (99) em vez de MM:SS (só serve para até 99 s).
@export var tempo_em_segundos: bool = false

## Teste: o lutador não perde vida com os golpes recebidos.
@export var vida_infinita: bool = false
## Teste: quando o inimigo some, outro aparece depois de tempo_reaparecer segundos (sem fim).
@export var reaparecer_inimigo: bool = false
@export var tempo_reaparecer: float = 3.0

var pausa: MenuPausa
var estado: EstadoCombate
var hud: HUD


func _ready() -> void:
	pausa = MenuPausa.new()
	pausa.name = "MenuPausa"
	add_child(pausa)
	pausa.salvar_pedido.connect(_salvar)
	_colocar_lutador()
	_montar_hud()
	_colocar_inimigos()
	_montar_camera()


## Largura do cenário (a imagem do fundo). A câmera acompanha o lutador dentro dela.
var _camera: Camera2D


func _montar_camera() -> void:
	var fundo := get_node_or_null(^"Cenario") as Sprite2D
	_camera = Camera2D.new()
	_camera.name = "Camera"
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(fundo.texture.get_width()) if fundo and fundo.texture else 960
	_camera.limit_bottom = int(fundo.texture.get_height()) if fundo and fundo.texture else 540
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 6.0
	add_child(_camera)
	_seguir_jogador()
	_camera.reset_smoothing()
	_camera.make_current()


func _process(_delta: float) -> void:
	_seguir_jogador()


func _seguir_jogador() -> void:
	var j := jogador()
	if _camera and j:
		_camera.position = Vector2(j.position.x, 270.0)


## Inimigos, um de cada vez: o ANDREAD comum entra sozinho; só depois que ele é derrotado (e
## some do chão) chega o ANDREAD II (verde, mais esperto), e só depois dele o ANDREAD III (roxo,
## o mais difícil). tempo_entre_inimigos = pausa entre um sumir e o próximo entrar.
## Com chegam_andread_ii_e_iii = false fica só o Andread comum (os testes usam assim).
const CENA_ANDREAD := "res://scenes/inimigos/andread.tscn"
const CENA_ANDREAD_II := "res://scenes/inimigos/andread_ii_verde.tscn"
const CENA_ANDREAD_III := "res://scenes/inimigos/andread_iii_roxo.tscn"
@export var posicao_andread: Vector2 = Vector2(1120, 445)
@export var chegam_andread_ii_e_iii: bool = true
@export var tempo_entre_inimigos: float = 1.5
@export var posicao_andread_ii: Vector2 = Vector2(1300, 480)
@export var posicao_andread_iii: Vector2 = Vector2(1300, 410)
## O primeiro inimigo (o Andread comum).
var andread: Inimigo


func _colocar_inimigos() -> void:
	andread = _colocar_inimigo(CENA_ANDREAD, posicao_andread)
	if not chegam_andread_ii_e_iii:
		return
	# Carrega os próximos já aqui, junto com a fase: carregar o Andread II na hora em
	# que ele entra travava o jogo ~0,35 s no meio da luta.
	for c in [CENA_ANDREAD_II, CENA_ANDREAD_III]:
		_cenas_prontas[c] = load(c)
	var atual := andread
	for proximo in [[CENA_ANDREAD_II, posicao_andread_ii], [CENA_ANDREAD_III, posicao_andread_iii]]:
		await atual.sumiu  # derrotado e já saiu do chão
		await get_tree().create_timer(tempo_entre_inimigos).timeout
		if not is_inside_tree() or estado.encerrado:
			return
		atual = _colocar_inimigo(proximo[0], proximo[1])


## Cenas de inimigos já carregadas no começo da fase (guardadas para não sair da memória).
var _cenas_prontas: Dictionary = {}


func _cena_pronta(cena: String) -> PackedScene:
	if _cenas_prontas.has(cena):
		return _cenas_prontas[cena]
	return load(cena) as PackedScene


func _colocar_inimigo(cena: String, pos: Vector2) -> Inimigo:
	var ini := _cena_pronta(cena).instantiate() as Inimigo
	ini.position = pos
	ini.alvo = jogador()
	mundo.add_child(ini)
	hud.mostrar_inimigo(ini.nome, ini.vida, ini.vida_max, true)
	ini.vida_mudou.connect(func(v: int, m: int) -> void: hud.mostrar_inimigo(ini.nome, v, m))
	ini.derrotado.connect(estado.registrar_inimigo_derrotado)
	ini.sumiu.connect(hud.esconder_inimigo)
	if reaparecer_inimigo:
		ini.sumiu.connect(func() -> void:
			await get_tree().create_timer(tempo_reaparecer).timeout
			if is_inside_tree():
				var novo := _colocar_inimigo(cena, pos)
				if ini == andread:
					andread = novo)
	return ini


func _montar_hud() -> void:
	estado = EstadoCombate.new()
	estado.name = "EstadoCombate"
	estado.modo = modo
	estado.secao_chefe = tempo_de_chefe
	estado.regras = RegrasCombate.new()
	estado.regras.tempo_arcade = tempo_limite
	add_child(estado)
	hud = HUD.new()
	hud.lutador = Jogo.lutador_escolhido if Jogo.lutador_escolhido != "" else "AKEMI SATO"
	hud.name = "HUD"
	hud.tempo_em_segundos = tempo_em_segundos
	add_child(hud)
	hud.observar(estado)
	var j := jogador()
	if j:
		# Só acertos confirmados pontuam: golpe_acertou vem da Hitbox, uma vez por alvo.
		j.golpe_acertou.connect(func(_alvo: Hurtbox, dados: DadosAtaque) -> void:
			estado.registrar_acerto(dados.categoria))
		j.hurtbox.golpe_recebido.connect(func(dados: DadosAtaque, hb: Hitbox) -> void:
			# Inimigo mais forte (fator_dano) bate mais forte.
			if not vida_infinita:
				var forca: float = hb.dono.fator_dano if hb and hb.dono is Inimigo else 1.0
				estado.receber_golpe(dados.categoria, j.fator_defesa * forca))
		# Defesa (tecla I): bloquear logo que o golpe chega = parry perfeito.
		# Parry perfeito com KI suficiente = counter attack (segura o braço/perna e devolve).
		j.golpe_bloqueado.connect(func(dados: DadosAtaque, tempo_na_guarda: float) -> void:
			if tempo_na_guarda <= estado.regras.janela_parry * j.fator_tecnica:
				estado.registrar_parry_perfeito()
				if j.pode_contra_atacar() and estado.gastar_ki(estado.regras.ki_contra_ataque):
					j.contra_atacar(dados)
			else:
				estado.registrar_defesa_comum())
		# Provocação (tecla Y): só sai se pagar o KI.
		j.pagar_provocacao = func() -> bool: return estado.gastar_ki(estado.regras.ki_provocar)
	# Sem vida: o inimigo para de atacar.
	# Energia da Akemi (vida) para escolher como ela levanta; sem vida ela cai e o Andread ri.
	if j:
		j.comeu.connect(estado.curar)
		estado.mudou.connect(func() -> void:
			j.energia = float(estado.hp) / maxf(float(estado.regras.hp_max), 1.0))
	estado.derrota.connect(func() -> void:
		if j:
			j.derrotar()
		for ini in get_tree().get_nodes_in_group(&"inimigos"):
			ini.alvo = null
			ini.rir())


## Atalhos de teste do HUD (só em build de depuração): ainda não há inimigos,
## parry, itens nem especiais no jogo, então estes eventos são simulados aqui.
func _unhandled_input(evento: InputEvent) -> void:
	if not OS.is_debug_build() or get_tree().paused or estado == null:
		return
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	match tecla.physical_keycode:
		KEY_1: estado.receber_golpe(DadosAtaque.Categoria.SOCO_FORTE)
		KEY_2: estado.registrar_parry_perfeito()
		KEY_3: estado.registrar_defesa_comum()
		KEY_4: estado.registrar_falha_parry()
		KEY_5: estado.gastar_contra_ataque()
		KEY_6: estado.usar_especial()
		KEY_7: estado.usar_supremo()
		KEY_8: estado.comer_alimento()
		KEY_9: estado.registrar_inimigo_derrotado()
		KEY_0: estado.concluir_secao()
		KEY_MINUS: estado.mudar_modo(wrapi(estado.modo + 1, 0, EstadoCombate.Modo.size()), tempo_de_chefe)
		KEY_EQUAL: estado.reiniciar()
		_: return
	get_viewport().set_input_as_handled()


func _salvar() -> void:
	var j := jogador()
	var ok := Jogo.salvar_jogo({
		"fase": scene_file_path,
		"lutador": Jogo.lutador_escolhido if Jogo.lutador_escolhido != "" else "AKEMI SATO",
		"posicao": [j.position.x, j.position.y] if j else [],
		"olhando_esquerda": j.olhando_esquerda if j else false,
	})
	pausa.mostrar_aviso("GAME SAVED" if ok else "SAVE FAILED", ok)


func _colocar_lutador() -> void:
	var padrao := mundo.get_node_or_null(^"AkemiSato") as Lutador
	var caminho: String = CENAS_LUTADORES.get(Jogo.lutador_escolhido, "")
	if padrao == null or caminho == "" or caminho == padrao.scene_file_path:
		return
	var novo := (load(caminho) as PackedScene).instantiate() as Lutador
	novo.position = padrao.position
	mundo.remove_child(padrao)
	padrao.queue_free()
	mundo.add_child(novo)


## O lutador controlado pelo jogador.
func jogador() -> Lutador:
	for filho in mundo.get_children():
		if filho is Lutador:
			return filho
	return null
