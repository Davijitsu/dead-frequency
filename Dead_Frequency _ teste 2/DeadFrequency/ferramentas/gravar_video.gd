extends Node
## Grava um vídeo de divulgação só com cortes de gameplay: Akemi Sato e Davi Silva
## alternando contra o Andread na academia. Cada corte abre a fase do zero e "joga sozinho".
## Uso (Movie Maker do Godot):
##   Godot.exe --path . --write-movie C:/saida/trailer.avi --fixed-fps 60 --resolution 1920x1080 res://ferramentas/gravar_video.tscn

const CENA := "res://scenes/main/academia.tscn"
const AKEMI := "AKEMI SATO"
const DAVI := "DAVI SILVA"
const Y := 450.0

var cena: Node
var j: Lutador
var a: Inimigo


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Trilha.volume_musica_db = -8.0
	Trilha.tocar_parte(CENA)
	_rodar.call_deferred()


func _rodar() -> void:
	await _corte_akemi_entra()
	await _corte_davi_saco()
	await _corte_akemi_chute_voador()
	await _corte_davi_socos()
	await _corte_akemi_quebra_caixa()
	await _corte_davi_chutes()
	await _corte_akemi_arremesso()
	await _corte_davi_pula_banco()
	await _corte_akemi_pula_caixa()
	await _corte_davi_defesa()
	await _corte_akemi_soco_voador()
	await _corte_davi_chute_voador()
	await _corte_davi_counter()
	await _corte_akemi_nocaute()
	get_tree().quit()


# --------------------------------------------------------------------------- cenário

func _corte_davi_saco() -> void:
	await _abrir(DAVI, Vector2(395, 396), Vector2.ZERO)
	await _esperar(0.2)
	await _segurar(&"soco", 1.3)
	await _esperar(0.15)
	await _tocar(&"chute")
	await _esperar(0.35)
	await _tocar(&"chute")
	await _esperar(0.8)


func _corte_akemi_quebra_caixa() -> void:
	await _abrir(AKEMI, Vector2(955, 422), Vector2.ZERO)
	await _esperar(0.25)
	await _tocar(&"chute")
	await _esperar(0.4)
	await _tocar(&"chute")
	await _esperar(0.4)
	await _tocar(&"soco")
	await _esperar(1.3)  # a coxinha sai da caixa


func _corte_davi_pula_banco() -> void:
	await _abrir(DAVI, Vector2(1400, 478), Vector2.ZERO)
	await _esperar(0.2)
	Input.action_press(&"mover_direita")
	await _esperar(0.3)
	await _tocar(&"pular")
	await _esperar(0.75)
	Input.action_release(&"mover_direita")
	await _esperar(0.5)
	# Lá de cima: chute voador para a esquerda.
	Input.action_press(&"mover_esquerda")
	await _esperar(0.1)  # vira para a esquerda antes de pular
	await _tocar(&"pular")
	await _esperar(0.14)
	await _tocar(&"chute")
	await _esperar(0.6)
	Input.action_release(&"mover_esquerda")
	await _esperar(0.6)


func _corte_akemi_pula_caixa() -> void:
	await _abrir(AKEMI, Vector2(860, 408), Vector2.ZERO)
	await _esperar(0.2)
	Input.action_press(&"mover_direita")
	await _esperar(0.35)
	await _tocar(&"pular")
	await _esperar(0.7)
	Input.action_release(&"mover_direita")
	await _esperar(0.4)
	# Em cima da caixa: soco e chute.
	await _tocar(&"soco")
	await _esperar(0.4)
	await _tocar(&"chute")
	await _esperar(0.9)


## Cortes sem o Andread: ele sai da cena e a barra dele some.
func _sem_andread() -> void:
	a.queue_free()
	a = null
	cena.hud.esconder_inimigo()

# --------------------------------------------------------------------------- cortes

func _corte_akemi_entra() -> void:
	await _abrir(AKEMI, Vector2(380, Y), Vector2(760, Y))
	_andread_passivo()
	await _segurar(&"mover_direita", 1.3)
	await _esperar(0.15)
	for i in 4:
		await _tocar(&"soco")
		await _esperar(0.22)
	await _esperar(0.6)


func _corte_davi_socos() -> void:
	await _abrir(DAVI, Vector2(700, Y), Vector2(800, Y))
	_andread_passivo()
	await _esperar(0.2)
	await _segurar(&"soco", 1.7)
	await _esperar(0.7)


func _corte_akemi_chute_voador() -> void:
	await _abrir(AKEMI, Vector2(560, Y), Vector2(780, Y))
	_andread_passivo()
	await _esperar(0.25)
	Input.action_press(&"mover_direita")
	await _tocar(&"pular")
	await _esperar(0.14)
	await _tocar(&"chute")
	await _esperar(0.6)
	Input.action_release(&"mover_direita")
	await _esperar(0.9)


func _corte_davi_chutes() -> void:
	await _abrir(DAVI, Vector2(900, Y), Vector2(1010, Y))
	_andread_passivo()
	await _esperar(0.2)
	for i in 4:
		await _tocar(&"chute")
		await _esperar(0.3)
	await _esperar(0.7)


func _corte_akemi_arremesso() -> void:
	await _abrir(AKEMI, Vector2(620, Y), Vector2(700, Y))
	_andread_passivo()
	a.vida = 45  # machucado: só assim ele se deixa agarrar
	a.vida_mudou.emit(a.vida, a.vida_max)
	await _esperar(0.3)
	await _tocar(&"agarrar")
	for i in 90:
		if j.estado == Lutador.Estado.GRAB_HOLD:
			break
		await get_tree().physics_frame
	await _esperar(0.3)
	await _tocar(&"soco")
	await _esperar(1.8)


func _corte_davi_defesa() -> void:
	await _abrir(DAVI, Vector2(620, Y), Vector2(720, Y))
	_andread_passivo()
	a.recarga_min = 0.35
	a.recarga_max = 0.6
	a._recarga = 0.25
	a.chance_combo = 1.0
	Input.action_press(&"bloquear")
	await _esperar(2.2)
	Input.action_release(&"bloquear")
	await _esperar(0.1)
	_andread_passivo()
	a._recarga = 99.0
	await _segurar(&"soco", 0.9)
	await _esperar(0.5)


func _corte_akemi_soco_voador() -> void:
	await _abrir(AKEMI, Vector2(380, Y), Vector2(820, Y))
	_andread_passivo()
	a.velocidade = 0.0
	Input.action_press(&"mover_direita")
	j._ultimo_toque_dir = 1
	j.correndo = true
	await _esperar(0.85)
	await _tocar(&"pular")
	await _esperar(0.16)
	await _tocar(&"soco")
	await _esperar(0.5)
	Input.action_release(&"mover_direita")
	await _esperar(0.9)


func _corte_davi_chute_voador() -> void:
	await _abrir(DAVI, Vector2(600, Y), Vector2(800, Y))
	_andread_passivo()
	await _esperar(0.2)
	Input.action_press(&"mover_direita")
	await _tocar(&"pular")
	await _esperar(0.14)
	await _tocar(&"chute")
	await _esperar(0.55)
	Input.action_release(&"mover_direita")
	await _esperar(0.25)
	await _segurar(&"soco", 1.0)
	await _esperar(0.6)


## Parry perfeito com KI: segura a perna do Andread e devolve com o counter de chute.
func _corte_davi_counter() -> void:
	await _abrir(DAVI, Vector2(620, Y), Vector2(700, Y))
	_andread_passivo()
	cena.estado.ki = 100
	cena.estado.regras.janela_parry = 5.0
	Input.action_press(&"bloquear")
	await _esperar(0.3)
	a._iniciar_golpe(a.ataque_chute)
	await _esperar(0.45)
	await _tocar(&"chute")
	Input.action_release(&"bloquear")
	await _esperar(2.0)


func _corte_akemi_nocaute() -> void:
	await _abrir(AKEMI, Vector2(640, Y), Vector2(740, Y))
	_andread_passivo()
	a.vida = 22
	a.vida_mudou.emit(a.vida, a.vida_max)
	await _esperar(0.3)
	await _tocar(&"soco")
	await _esperar(0.25)
	await _tocar(&"soco")
	await _esperar(0.3)
	await _tocar(&"chute")
	await _esperar(0.35)
	await _tocar(&"chute")
	await _esperar(2.6)
	await _escurecer(0.7)


# --------------------------------------------------------------------------- ajuda

func _abrir(lutador: String, pos_j: Vector2, pos_a: Vector2) -> void:
	_soltar_tudo()
	if cena:
		cena.queue_free()
		await get_tree().process_frame
	Jogo.lutador_escolhido = lutador
	cena = (load(CENA) as PackedScene).instantiate()
	add_child(cena)
	j = cena.jogador()
	a = cena.andread
	j.position = pos_j
	if pos_a == Vector2.ZERO:  # corte sem o Andread (cenário): olhando para a direita
		_sem_andread()
		j.olhando_esquerda = false
	else:
		j.olhando_esquerda = pos_a.x < pos_j.x
		a.position = pos_a
	cena._seguir_jogador()
	cena._camera.reset_smoothing()
	await get_tree().physics_frame


## Andread só apanha: não ataca, não bloqueia, não pula nem agarra.
func _andread_passivo() -> void:
	a.chance_bloqueio = 0.0
	a.chance_bloqueio_repetitivo = 0.0
	a.chance_agarrar = 0.0
	a.chance_agarrar_bloqueando = 0.0
	a.distancia_pulo_min = 99999.0
	a.chance_punir = 0.0
	a.chance_recuar = 0.0
	a.chance_anti_aereo = 0.0
	a.busca_comida = false
	a.recarga_min = 99.0
	a.recarga_max = 99.0
	a.recarga_apos_acerto_min = 99.0
	a.recarga_apos_acerto_max = 99.0
	a._recarga = 99.0


func _soltar_tudo() -> void:
	for acao in [&"mover_esquerda", &"mover_direita", &"mover_cima", &"mover_baixo",
			&"pular", &"soco", &"chute", &"bloquear", &"agarrar"]:
		Input.action_release(acao)


func _esperar(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout


func _tocar(acao: StringName) -> void:
	Input.action_press(acao)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(acao)


func _segurar(acao: StringName, s: float) -> void:
	Input.action_press(acao)
	await _esperar(s)
	Input.action_release(acao)


func _escurecer(s: float) -> void:
	var tela := CanvasLayer.new()
	tela.layer = 120
	var preto := ColorRect.new()
	preto.color = Color.BLACK
	preto.modulate.a = 0.0
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.add_child(preto)
	add_child(tela)
	var t := create_tween()
	t.tween_property(preto, "modulate:a", 1.0, s)
	var bus := AudioServer.get_bus_index(&"Master")
	var t2 := create_tween()
	t2.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(bus, v), 0.0, -40.0, s)
	await t.finished
	await _esperar(0.15)


# Fotos para conferir os cortes (variável de ambiente GRAVAR_FOTOS=<pasta>).
var _fotos_t := 0.0
var _fotos_n := 0


func _process(delta: float) -> void:
	var pasta := OS.get_environment("GRAVAR_FOTOS")
	if pasta == "":
		return
	_fotos_t += delta
	if _fotos_t >= 0.25:
		_fotos_t = 0.0
		_fotos_n += 1
		get_viewport().get_texture().get_image().save_jpg("%s/f%03d.jpg" % [pasta, _fotos_n], 0.8)
