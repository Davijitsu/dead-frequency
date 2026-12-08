extends SceneTree
## Teste headless da luta com o Andread: ataques dele, bloqueio da Akemi (I), parry perfeito
## e bloqueio do Andread. Uso:
##   Godot_console.exe --headless --path . -s res://ferramentas/testar_luta_andread.gd

var falhas := 0
var ok := 0


func checar(cond: bool, msg: String) -> void:
	if cond:
		ok += 1
		print("  ok   ", msg)
	else:
		falhas += 1
		print("  FALHA ", msg)


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


## Só os golpes no chão (sem agarrão nem pulo), para os testes antigos serem previsíveis.
func _so_golpes(a: Inimigo) -> void:
	a.chance_agarrar = 0.0
	a.chance_agarrar_bloqueando = 0.0
	a.distancia_pulo_min = 99999.0
	a.chance_punir = 0.0
	a.chance_recuar = 0.0
	a.chance_anti_aereo = 0.0
	a.chance_variar = 0.0
	# Sem "ler o padrão": senão ele defende o 2º soco igual mesmo com chance_bloqueio = 0.
	a.chance_bloqueio_repetitivo = 0.0
	a.busca_comida = false
	a.recarga_apos_acerto_min = a.recarga_min
	a.recarga_apos_acerto_max = a.recarga_max


## Segundos até o primeiro quadro ativo do golpe atual do inimigo (pela velocidade da animação).
func _ate_o_golpe(a: Inimigo) -> float:
	var fps := a.sprite.sprite_frames.get_animation_speed(a.sprite.animation) * a.sprite.speed_scale
	return (a._ataque.quadros_ativos[0] - a.sprite.frame - a.sprite.frame_progress) / maxf(fps, 0.001)


## Espera o inimigo terminar o que estiver fazendo (golpe, guarda, reação) e ficar só seguindo,
## sem atacar. Cada passo começa do zero, sem um golpe de antes já no meio.
func _esperar_parado(a: Inimigo) -> void:
	a._recarga = 99.0
	for i in 300:
		if a.estado == Inimigo.Estado.SEGUINDO:
			break
		await physics_frame
	a._recarga = 99.0
	await quadros(10)


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var cena := (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
	cena.vida_infinita = false  # o teste confere o dano no lutador
	cena.reaparecer_inimigo = false
	cena.chegam_andread_ii_e_iii = false  # os testes usam o Andread comum
	root.add_child(cena)
	await quadros(5)
	var akemi: Lutador = cena.jogador()
	var andread: Inimigo = cena.andread
	var estado: EstadoCombate = cena.estado
	checar(akemi != null and andread != null, "cena com Akemi e Andread")
	checar(InputMap.has_action(&"bloquear"), "ação bloquear existe (I)")
	checar(akemi.sprite.sprite_frames.has_animation(&"block"), "Akemi tem animação block")
	checar(akemi.sprite.sprite_frames.has_animation(&"block_end"), "Akemi tem animação block_end")
	for a in [&"block", &"block_end", &"punch", &"kick"]:
		checar(andread.sprite.sprite_frames.has_animation(a), "Andread tem animação %s" % a)

	# --- 1) Andread ataca e acerta a Akemi parada
	_so_golpes(andread)
	andread.chance_bloqueio = 0.0
	andread.global_position = akemi.global_position + Vector2(90, 0)
	andread._recarga = 0.3
	var hp0 := estado.hp
	var hurt_visto := false
	var ataque_visto := false
	for i in 150:
		await physics_frame
		if andread.estado == Inimigo.Estado.ATACANDO:
			ataque_visto = true
		if akemi.estado == Lutador.Estado.HURT:
			hurt_visto = true
		if estado.hp < hp0 and hurt_visto:
			break
	checar(ataque_visto, "Andread começou um golpe")
	checar(estado.hp < hp0, "golpe do Andread tirou vida (%d -> %d)" % [hp0, estado.hp])
	checar(hurt_visto, "Akemi entrou em HURT")
	await quadros(90)
	# com as combinações ele pode ter emendado golpes e até derrubado: espera ela se recompor
	await _esperar_parado(andread)
	for i in 400:
		if akemi.estado in [Lutador.Estado.COMBAT_IDLE, Lutador.Estado.IDLE]:
			break
		await physics_frame

	# --- 2) Akemi segura I: golpe bloqueado, sem dano
	var bloqueios := [0]
	akemi.golpe_bloqueado.connect(func(_d: DadosAtaque, _t: float) -> void: bloqueios[0] += 1)
	akemi.olhando_esquerda = false
	andread.global_position = akemi.global_position + Vector2(90, 0)
	Input.action_press(&"bloquear")
	await quadros(3)
	checar(akemi.estado == Lutador.Estado.BLOCK, "I põe a Akemi em BLOCK")
	andread._recarga = 0.0
	var hp1 := estado.hp
	for i in 120:
		await physics_frame
		if bloqueios[0] > 0:
			break
	checar(bloqueios[0] > 0, "golpe do Andread foi bloqueado")
	checar(estado.hp == hp1, "bloqueio não tira vida")
	checar(estado.parry > 0, "defesa enche a barra de parry (%d)" % estado.parry)
	Input.action_release(&"bloquear")
	await quadros(30)
	checar(akemi.estado != Lutador.Estado.BLOCK, "soltar I sai do bloqueio")

	# --- 3) Parry perfeito: aperta I logo antes do golpe chegar
	var perfeitos := [0]
	estado.parry_perfeito_feito.connect(func() -> void: perfeitos[0] += 1)
	await _esperar_parado(andread)
	andread.global_position = akemi.global_position + Vector2(90, 0)
	andread._recarga = 0.0
	var pressionou := false
	for i in 150:
		await physics_frame
		if not pressionou and andread.estado == Inimigo.Estado.ATACANDO \
				and andread._ataque and _ate_o_golpe(andread) > 0.0 and _ate_o_golpe(andread) <= 0.04:  # bem dentro da janela de parry
			Input.action_press(&"bloquear")
			pressionou = true
		if perfeitos[0] > 0:
			break
	Input.action_release(&"bloquear")
	checar(perfeitos[0] > 0, "bloquear na hora certa = parry perfeito")
	await quadros(40)

	# --- 4) Andread bloqueia o soco da Akemi
	andread.chance_bloqueio = 1.0
	var punir0 := andread.chance_punir
	andread.chance_punir = 0.0  # 4) e 5) testam só a defesa e o soco: sem punir nem combinação
	andread.chance_recuar = 0.0
	andread.chance_combo = 0.0
	andread._recarga = 99.0
	await quadros(60)
	await _esperar_parado(andread)  # pode estar no meio de uma combinação
	andread.global_position = akemi.global_position + Vector2(80, 0)
	akemi.olhando_esquerda = false
	await quadros(5)
	var vida0 := andread.vida
	var score0 := estado.score
	Input.action_press(&"soco")
	await quadros(2)
	Input.action_release(&"soco")
	var bloqueou := false
	for i in 40:
		await physics_frame
		if andread.estado == Inimigo.Estado.BLOQUEANDO:
			bloqueou = true
	checar(bloqueou, "Andread bloqueou o soco")
	checar(andread.vida == vida0, "soco bloqueado não tira vida do Andread")
	checar(estado.score == score0, "soco bloqueado não dá pontos")
	andread._recarga = 99.0
	await quadros(60)

	# --- 5) Sem bloqueio, o soco entra
	andread.chance_bloqueio = 0.0
	await _esperar_parado(andread)
	andread.global_position = akemi.global_position + Vector2(80, 0)
	await quadros(5)
	Input.action_press(&"soco")
	await quadros(2)
	Input.action_release(&"soco")
	await quadros(40)
	checar(andread.vida < vida0, "soco sem bloqueio tira vida (%d -> %d)" % [vida0, andread.vida])
	checar(estado.score > score0, "soco que entra dá pontos")

	andread.chance_punir = punir0
	# --- 6) Combinação a partir do jab: golpes seguidos, sem voltar para a guarda
	checar(andread.sprite.sprite_frames.has_animation(&"jab"), "Andread tem animação jab")
	await _esperar_parado(andread)  # ao apanhar no passo 5 ele volta a atacar
	andread.chance_jab = 1.0
	andread.chance_combo = 1.0
	akemi.olhando_esquerda = false
	andread.global_position = akemi.global_position + Vector2(90, 0)
	andread._recarga = 0.0
	var golpes_recebidos: Array[StringName] = []
	var registrar := func(d: DadosAtaque, _hb: Hitbox) -> void: golpes_recebidos.append(d.animacao)
	akemi.hurtbox.golpe_recebido.connect(registrar)
	var hp2 := estado.hp
	var anims: Array[StringName] = []
	for i in 150:
		await physics_frame
		if andread.estado == Inimigo.Estado.ATACANDO and (anims.is_empty() or anims[-1] != andread.sprite.animation):
			anims.append(andread.sprite.animation)
		if andread.estado == Inimigo.Estado.SEGUINDO and anims.size() >= 2:
			break
	akemi.hurtbox.golpe_recebido.disconnect(registrar)
	checar(anims.size() >= 2 and anims[0] == &"jab", "jab emenda em outro golpe, combinação (%s)" % [anims])
	checar(golpes_recebidos.has(&"jab"), "jab acerta a Akemi (%s)" % [golpes_recebidos])
	checar(estado.hp < hp2, "combo tira vida (%d -> %d)" % [hp2, estado.hp])

	# --- 7) Voz: gemido só às vezes; grito de derrota sempre
	checar(andread.voz_dano != null and andread.voz_morte != null, "Andread tem sons de dano e de morte")
	andread._recarga = 99.0
	andread.vida = 10000
	andread.vida_max = 10000
	andread.golpes_para_cair = 999  # aqui só a voz: sem cair por pancada seguida
	var soco: DadosAtaque = load("res://resources/ataques/akemi_soco.tres")
	var gemidos := 0
	var ultima: int = andread._ultima_voz_ms
	for k in 20:  # 20 golpes em ~3 s
		andread._ao_receber_golpe(soco, null)
		if andread._ultima_voz_ms != ultima:
			gemidos += 1
			ultima = andread._ultima_voz_ms
		await quadros(9)
	checar(gemidos >= 1 and gemidos <= 3, "gemido só às vezes (%d em 20 golpes)" % gemidos)
	andread.vida = 1
	andread.estado = Inimigo.Estado.SEGUINDO
	andread._ao_receber_golpe(soco, null)
	checar(andread._som_voz.stream == andread.voz_morte and andread._som_voz.playing, "grito ao ser derrotado")

	# --- 8) Kiai da Akemi: só às vezes, nunca o mesmo duas vezes seguidas
	checar(akemi.vozes_golpe.size() == 2, "Akemi tem 2 gritos de golpe")
	var gritos: Array[int] = []
	var ultimo_grito: int = akemi._ultima_voz_ms
	var dados_soco: DadosAtaque = load("res://resources/ataques/akemi_soco.tres")
	for k in 30:  # 30 golpes em ~4,5 s
		akemi._talvez_gritar()
		if akemi._ultima_voz_ms != ultimo_grito:
			gritos.append(akemi._ultima_voz)
			ultimo_grito = akemi._ultima_voz_ms
		await quadros(9)
	var repetiu := false
	for k in range(1, gritos.size()):
		repetiu = repetiu or gritos[k] == gritos[k - 1]
	checar(gritos.size() >= 2 and gritos.size() <= 4, "kiai só às vezes (%d em 30 golpes)" % gritos.size())
	checar(not repetiu, "kiai não repete o mesmo seguido (%s)" % [gritos])

	# --- 9) Chute frontal do Andread acerta a Akemi
	var a2: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a2)
	_so_golpes(a2)
	a2.alvo = akemi
	checar(a2.sprite.sprite_frames.has_animation(&"front_kick"), "Andread tem animação front_kick")
	a2.chance_bloqueio = 0.0
	a2.chance_jab = 0.0
	a2.chance_soco = 0.0
	a2.chance_chute_frontal = 1.0
	akemi.olhando_esquerda = false
	a2.global_position = akemi.global_position + Vector2(90, 0)
	await quadros(2)
	a2._recarga = 0.0
	var chutes: Array[StringName] = []
	var reg2 := func(d: DadosAtaque, _hb: Hitbox) -> void: chutes.append(d.animacao)
	akemi.hurtbox.golpe_recebido.connect(reg2)
	for i in 120:
		await physics_frame
		if not chutes.is_empty():
			break
	akemi.hurtbox.golpe_recebido.disconnect(reg2)
	checar(chutes.has(&"front_kick"), "chute frontal acerta a Akemi (%s)" % [chutes])

	# --- 10) Agarrar (U) e arremessar (soco segurando)
	checar(InputMap.has_action(&"agarrar"), "ação agarrar existe (U)")
	checar(akemi.pode_agarrar(), "Akemi tem animações de agarrar e arremessar")
	if is_instance_valid(a2):
		a2.queue_free()
	await quadros(30)
	var a3: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a3)
	_so_golpes(a3)
	a3.chance_bloqueio = 0.0
	a3._recarga = 99.0
	akemi.olhando_esquerda = false
	a3.global_position = akemi.global_position + Vector2(70, 0)
	await quadros(3)
	a3._recarga = 99.0
	# Sem chance de pegar ele não se deixa agarrar: levanta a guarda.
	a3.chance_ser_agarrado_base = 0.0
	a3.chance_ser_agarrado_por_golpe = 0.0
	Input.action_press(&"agarrar")
	await quadros(2)
	Input.action_release(&"agarrar")
	var recusou := false
	for i in 60:
		await physics_frame
		if a3.estado == Inimigo.Estado.BLOQUEANDO:
			recusou = true
		if akemi.estado == Lutador.Estado.COMBAT_IDLE and i > 10:
			break
	checar(recusou and not a3.esta_agarrado(), "vida cheia: Andread recusa o agarrão (guarda)")
	await quadros(60)
	a3.vida = 40  # machucado: agora aceita
	a3.chance_ser_agarrado_base = 1.0  # o agarrão é sorteio; aqui sempre pega
	a3._recarga = 99.0
	akemi.olhando_esquerda = false
	a3.global_position = akemi.global_position + Vector2(70, 0)
	await quadros(3)
	Input.action_press(&"agarrar")
	await quadros(2)
	Input.action_release(&"agarrar")
	var segurou := false
	for i in 60:
		await physics_frame
		if akemi.estado == Lutador.Estado.GRAB_HOLD:
			segurou = true
			break
	checar(segurou and a3.esta_agarrado(), "U agarra o Andread")
	var x_segurando := akemi.global_position.x
	await quadros(30)
	checar(absf(akemi.global_position.x - x_segurando) < 2.0, "segurando, a Akemi não anda para trás (%.1f px)" % (akemi.global_position.x - x_segurando))
	var vida_a3 := a3.vida
	var score_a := estado.score
	Input.action_press(&"soco")
	await quadros(2)
	Input.action_release(&"soco")
	var arremessou := false
	for i in 90:
		await physics_frame
		if a3.estado == Inimigo.Estado.DERRUBADO:
			arremessou = true
			break
	checar(arremessou, "soco segurando = arremesso, Andread vai ao chão")
	checar(a3.vida < vida_a3, "arremesso tira vida (%d -> %d)" % [vida_a3, a3.vida])
	checar(estado.score > score_a, "arremesso dá pontos")
	var levantou := false
	for i in 240:
		await physics_frame
		if a3.estado == Inimigo.Estado.SEGUINDO:
			levantou = true
			break
	checar(levantou, "Andread levanta depois do arremesso")
	await quadros(3)
	checar(a3.hurtbox.monitorable, "de pé, volta a poder apanhar")
	# Agarrar no vazio: volta para a guarda
	a3.global_position = akemi.global_position + Vector2(400, 0)
	a3.alvo = null
	await quadros(30)
	Input.action_press(&"agarrar")
	await quadros(2)
	Input.action_release(&"agarrar")
	var voltou := false
	for i in 90:
		await physics_frame
		if akemi.estado == Lutador.Estado.COMBAT_IDLE:
			voltou = true
			break
	checar(voltou, "agarrar no vazio volta para a guarda")

	# --- 11) Golpes repetitivos: o mesmo tipo seguido demais ele passa a defender
	var a4: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a4)
	_so_golpes(a4)
	a4.chance_bloqueio = 0.0
	a4.chance_bloqueio_repetitivo = 1.0
	a4.golpes_para_cair = 999  # aqui só a leitura do padrão: sem cair por pancada seguida
	await quadros(2)
	a4._recarga = 99.0
	var soco_rep: DadosAtaque = load("res://resources/ataques/akemi_soco.tres")
	var chute_rep: DadosAtaque = load("res://resources/ataques/akemi_chute.tres")
	var hb_ak: Hitbox = akemi.hitbox
	a4.global_position = akemi.global_position + Vector2(80, 0)
	akemi.olhando_esquerda = false
	a4._virar_para(akemi.global_position.x)
	var entrou: Array[bool] = []
	for k in 5:
		entrou.append(a4.hurtbox.receber_golpe(soco_rep, hb_ak))
		await quadros(12)
	checar(entrou[0] and entrou[1] and entrou[2], "3 socos seguidos entram (%s)" % [entrou])
	checar(not entrou[3], "4º soco seguido: ele lê o padrão e defende (%s)" % [entrou])
	await quadros(90)  # passa da janela_repeticao (1.2 s), senão o 1º soco ainda conta como repetido
	a4._recarga = 99.0
	var variado: Array[bool] = []
	for dd in [soco_rep, chute_rep, soco_rep, chute_rep, soco_rep]:
		variado.append(a4.hurtbox.receber_golpe(dd, hb_ak))
		await quadros(12)
	checar(not variado.has(false), "alternando soco e chute os golpes entram (%s)" % [variado])

	await _testar_novos(cena, akemi, estado)
	await _testar_ia(cena, akemi)
	await _testar_ficha(cena, akemi)
	await _testar_davi(cena, akemi)
	await _testar_comida(cena, akemi, estado)
	await _testar_vozes(cena, akemi)
	await _testar_defesa_davi(cena)
	await _testar_chute_alternado_davi(cena)

	print("\n%d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)


## 12) Animações novas: dano no rosto/corpo, pulo com chute, agarrão → derrubar → rir, levantar.
func _testar_novos(cena: Node, akemi: Lutador, estado: EstadoCombate) -> void:
	for n in cena.get_tree().get_nodes_in_group(&"inimigos"):
		(n as Node2D).global_position.x += 3000.0  # tira os Andreads antigos do caminho
		(n as Inimigo).alvo = null
	await quadros(30)
	for a in [&"jump", &"air_kick", &"air_punch", &"grab", &"grab_end", &"takedown", &"taunt", &"get_up"]:
		checar(cena.andread == null or not is_instance_valid(cena.andread) \
			or cena.andread.sprite.sprite_frames.has_animation(a), "Andread tem animação %s" % a)
	for a in [&"hurt_head", &"hurt_body", &"fall", &"get_up_strong", &"get_up_tired"]:
		checar(akemi.sprite.sprite_frames.has_animation(a), "Akemi tem animação %s" % a)

	# Dano no rosto (soco) e no corpo (chute)
	var soco: DadosAtaque = load("res://resources/ataques/andread_soco.tres")
	var chute: DadosAtaque = load("res://resources/ataques/andread_chute.tres")
	akemi.hurtbox.receber_golpe(soco, null)
	await quadros(8)
	checar(akemi.sprite.animation == &"hurt_head", "soco: Akemi reage no rosto (%s)" % akemi.sprite.animation)
	await quadros(40)
	akemi.hurtbox.receber_golpe(chute, null)
	await quadros(8)
	checar(akemi.sprite.animation == &"hurt_body", "chute: Akemi reage no corpo (%s)" % akemi.sprite.animation)
	await quadros(40)

	# Pulo com chute no ar: chega de longe, fica invulnerável no ar e pousa
	var p: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(p)
	p.chance_agarrar = 0.0
	p.chance_agarrar_bloqueando = 0.0
	p.chance_pulo_simples = 0.0
	p.chance_bloqueio = 0.0
	p.global_position = akemi.global_position + Vector2(230, 0)
	await quadros(2)
	p._recarga_pulo = 0.0
	p.alvo = akemi
	var x0 := p.global_position.x
	var pulou := false
	var invul_no_ar := false
	var voltou := false
	for i in 200:
		await physics_frame
		if p.estado == Inimigo.Estado.PULANDO:
			pulou = true
			if not p.hurtbox.vulneravel:
				invul_no_ar = true
		elif pulou:
			voltou = true
			break
	checar(pulou, "Andread pula de média distância")
	checar(invul_no_ar, "no ar ele não apanha de golpes no chão")
	checar(voltou and absf(p.global_position.x - akemi.global_position.x) < absf(x0 - akemi.global_position.x) - 60.0,
		"pousou mais perto da Akemi (%.0f -> %.0f)" % [absf(x0 - akemi.global_position.x), absf(p.global_position.x - akemi.global_position.x)])
	p.alvo = null
	p.global_position.x += 3000.0
	await quadros(90)

	# Agarrão → derrubar → rir; Akemi cai e levanta com energia
	# espera a Akemi levantar do chute no ar
	for i in 300:
		if akemi.estado in [Lutador.Estado.COMBAT_IDLE, Lutador.Estado.IDLE]:
			break
		await physics_frame
	var g: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(g)
	_so_golpes(g)
	g.chance_agarrar = 1.0
	g.chance_provocar_apos_derrubar = 1.0  # depois de derrubar é sorteio; aqui sempre provoca
	g.chance_rir_apos_derrubar = 0.0
	g.distancia_pulo_min = 99999.0
	g.global_position = akemi.global_position + Vector2(85, 0)
	await quadros(2)
	estado.curar(estado.regras.hp_max)  # energia cheia
	g._recarga = 0.0
	g.alvo = akemi
	akemi.chance_ser_agarrado_base = 1.0  # o agarrão é sorteio; aqui sempre pega
	var hp0 := estado.hp
	var vistos := {}
	var anim_levantar := &""
	for i in 600:
		await physics_frame
		vistos[Lutador.Estado.keys()[akemi.estado]] = true
		vistos["andread_" + Inimigo.Estado.keys()[g.estado]] = true
		if akemi.estado == Lutador.Estado.LEVANTANDO:
			anim_levantar = akemi.sprite.animation
		if vistos.has("LEVANTANDO") and akemi.estado == Lutador.Estado.COMBAT_IDLE:
			break
	checar(vistos.has("AGARRADA"), "Andread agarra a Akemi")
	checar(vistos.has("andread_DERRUBANDO"), "Andread derruba (takedown)")
	checar(vistos.has("CAIDA"), "Akemi cai")
	checar(estado.hp < hp0, "derrubada tira vida (%d -> %d)" % [hp0, estado.hp])
	checar(vistos.has("andread_RINDO"), "Andread ri depois de derrubar")
	checar(anim_levantar == &"get_up_strong", "com muita energia levanta com o salto (%s)" % anim_levantar)
	checar(akemi.estado == Lutador.Estado.COMBAT_IDLE and akemi.hurtbox.vulneravel, "Akemi volta à guarda e pode apanhar de novo")
	g.alvo = null
	g.global_position.x += 3000.0

	# Pouca energia: levanta cansada
	estado.receber_dano(estado.hp - 20)  # sobra 20% de vida
	akemi.ser_derrubada(null, g)
	anim_levantar = &""
	for i in 400:
		await physics_frame
		if akemi.estado == Lutador.Estado.LEVANTANDO:
			anim_levantar = akemi.sprite.animation
		if anim_levantar != &"" and akemi.estado == Lutador.Estado.COMBAT_IDLE:
			break
	checar(anim_levantar == &"get_up_tired", "com pouca energia levanta cansada (%s)" % anim_levantar)


## 13) IA: pune o golpe que terminou perto dele e pressiona depois de acertar.
func _testar_ia(cena: Node, akemi: Lutador) -> void:
	for i in 300:
		if akemi.estado in [Lutador.Estado.COMBAT_IDLE, Lutador.Estado.IDLE]:
			break
		await physics_frame
	var a: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a)
	_so_golpes(a)
	a.chance_punir = 1.0
	a.global_position = akemi.global_position + Vector2(90, 0)
	await quadros(2)
	a._recarga = 5.0
	a.alvo = akemi
	await quadros(10)
	a._alvo_atacava = true  # simula: a Akemi acabou de terminar um golpe ao lado dele
	var puniu := false
	for i in 20:
		await physics_frame
		if a.estado == Inimigo.Estado.ATACANDO:
			puniu = true
			break
	checar(puniu, "IA: pune o golpe que acabou perto dele (%s)" % Inimigo.Estado.keys()[a.estado])
	a.recarga_apos_acerto_min = 0.5
	a.recarga_apos_acerto_max = 0.9
	a._acertou = true
	a._terminar_ataque()
	checar(a._recarga <= 0.9, "IA: depois de acertar, pressiona (recarga %.2f)" % a._recarga)
	a.alvo = null
	a.global_position.x += 3000.0


## 14) Davi: dano no rosto/corpo, queda e levantar, agarrão e derrubada (arremesso).
func _testar_davi(cena: Node, akemi: Lutador) -> void:
	for n in cena.get_tree().get_nodes_in_group(&"inimigos"):
		(n as Inimigo).alvo = null
		(n as Node2D).global_position.x += 3000.0
	akemi.global_position.x += 2500.0
	var davi: Lutador = (load("res://scenes/personagens/davi_silva.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(davi)
	davi.global_position = Vector2(500, 440)
	await quadros(10)
	for a in [&"hurt_head", &"hurt_body", &"fall", &"get_up_strong", &"get_up_tired", &"grab", &"grab_hold", &"grab_end", &"throw"]:
		checar(davi.sprite.sprite_frames.has_animation(a), "Davi tem animação %s" % a)
	checar(davi.pode_agarrar(), "Davi pode agarrar")
	var soco: DadosAtaque = load("res://resources/ataques/andread_soco.tres")
	var chute: DadosAtaque = load("res://resources/ataques/andread_chute.tres")
	davi.hurtbox.receber_golpe(soco, null)
	await quadros(4)
	checar(davi.sprite.animation == &"hurt_head", "Davi: soco → dano no rosto (%s)" % davi.sprite.animation)
	await quadros(40)
	davi.hurtbox.receber_golpe(chute, null)
	await quadros(4)
	checar(davi.sprite.animation == &"hurt_body", "Davi: chute → dano no corpo (%s)" % davi.sprite.animation)
	await quadros(40)
	for energia in [1.0, 0.2]:
		davi.energia = energia
		davi.ser_derrubada(null, null)
		var caiu := davi.estado == Lutador.Estado.CAIDA
		var anim := &""
		for i in 400:
			await physics_frame
			if davi.estado == Lutador.Estado.LEVANTANDO:
				anim = davi.sprite.animation
			if anim != &"" and davi.estado == Lutador.Estado.COMBAT_IDLE:
				break
		var esperado := &"get_up_strong" if energia > 0.5 else &"get_up_tired"
		checar(caiu and anim == esperado, "Davi cai e levanta (energia %.1f → %s)" % [energia, anim])
	# Agarrão: Andread machucado na frente, U agarra, O derruba.
	var a: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a)
	_so_golpes(a)
	a.global_position = davi.global_position + Vector2(70, 0)
	await quadros(2)
	a._recarga = 99.0
	a.vida = 40
	a.chance_ser_agarrado_base = 1.0  # o agarrão é sorteio; aqui sempre pega
	davi.olhando_esquerda = false
	davi.em_combate = true
	await quadros(20)
	Input.action_press(&"agarrar"); await quadros(2); Input.action_release(&"agarrar")
	var segurou := false
	for i in 60:
		await physics_frame
		if davi.estado == Lutador.Estado.GRAB_HOLD:
			segurou = true
			break
	checar(segurou, "Davi agarra o Andread")
	Input.action_press(&"soco"); await quadros(2); Input.action_release(&"soco")
	var derrubou := false
	for i in 120:
		await physics_frame
		if a.estado == Inimigo.Estado.DERRUBADO:
			derrubou = true
			break
	checar(derrubou and a.vida < 40, "Davi derruba o Andread (vida %d)" % a.vida)


## 15) Ficha (stats da tabela da seleção): Akemi é a referência; Davi bate mais forte,
## é mais lento, um pouco menos resistente, arremessa mais forte e tem parry mais curto.
func _testar_ficha(cena: Node, akemi: Lutador) -> void:
	checar(akemi.stats == [7, 8, 9, 5, 10] or akemi.stats == [7.0, 8.0, 9.0, 5.0, 10.0], "Akemi leu a ficha (%s)" % [akemi.stats])
	checar(is_equal_approx(akemi.fator_dano, 1.0) and is_equal_approx(akemi.fator_defesa, 1.0) \
		and is_equal_approx(akemi.velocidade_movimento, 228.0), "Akemi = referência (multiplicadores 1.0)")
	var davi: Lutador = (load("res://scenes/personagens/davi_silva.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(davi)
	await quadros(2)
	var soco: DadosAtaque = load("res://resources/ataques/akemi_soco.tres")
	var arremesso: DadosAtaque = load("res://resources/ataques/akemi_arremesso.tres")
	checar(davi.dano_em_inimigo(soco) > akemi.dano_em_inimigo(soco), "POWER 9 > 7: Davi bate mais forte (%d x %d)" % [davi.dano_em_inimigo(soco), akemi.dano_em_inimigo(soco)])
	checar(davi.velocidade_movimento < akemi.velocidade_movimento, "SPEED 6 < 8: Davi anda mais devagar (%.0f x %.0f)" % [davi.velocidade_movimento, akemi.velocidade_movimento])
	checar(davi.fator_defesa > akemi.fator_defesa, "DEFENSE 8 < 9: Davi leva um pouco mais de dano (x%.3f)" % davi.fator_defesa)
	checar(davi.dano_em_inimigo(arremesso) > akemi.dano_em_inimigo(arremesso), "GRAPPLING 6 > 5: arremesso do Davi mais forte (%d x %d)" % [davi.dano_em_inimigo(arremesso), akemi.dano_em_inimigo(arremesso)])
	checar(davi.fator_tecnica < akemi.fator_tecnica, "TECHNIQUE 7 < 10: parry perfeito do Davi mais curto (x%.1f)" % davi.fator_tecnica)
	checar(davi.pode_bloquear() and davi.ataque_soco_voador != null and davi.ataque_chute_voador != null, "Davi tem os mesmos controles: bloqueio (I) e golpes no ar")
	davi.queue_free()


## 15) Coxinha: sai da caixa quebrada, o jogador come e recupera HP; se demorar, o Andread come.
func _testar_comida(cena: Node, akemi: Lutador, estado: EstadoCombate) -> void:
	var caixa: CaixaQuebravel = cena.mundo.get_node(^"Caixa")
	checar(caixa.item_dentro != null, "caixa da academia tem a coxinha dentro")
	var soco: DadosAtaque = load("res://resources/ataques/akemi_soco.tres")
	for i in caixa.golpes_para_quebrar:
		caixa.hurtbox.golpe_recebido.emit(soco, null)
	await quadros(3)
	var itens := cena.get_tree().get_nodes_in_group(&"itens")
	checar(itens.size() == 1 and itens[0] is ItemComida, "caixa quebrada solta a coxinha (%d itens)" % itens.size())
	if itens.is_empty():
		return
	var cox: ItemComida = itens[0]
	await quadros(50)
	checar(cox.pronto, "coxinha terminou o pulo e está no chão")
	# Jogador ferido passa por cima: come e cura.
	estado.reiniciar()
	akemi.derrotada = false
	await quadros(2)
	estado.receber_dano(40)
	var hp0 := estado.hp
	for i in 300:
		if akemi.pode_comer():
			break
		await physics_frame
	akemi.global_position = cox.global_position + Vector2(10, 0)
	await quadros(10)
	checar(is_instance_valid(cox), "só passar por cima não pega a coxinha")
	Input.action_press(&"soco")
	await quadros(2)
	Input.action_release(&"soco")
	await quadros(2)
	checar(not is_instance_valid(cox), "soco em cima da coxinha: pegou")
	checar(akemi.estado != Lutador.Estado.PUNCH, "pegou em vez de socar")
	checar(estado.hp == hp0 + estado.regras.cura_alimento, "HP subiu %d (%d → %d)" % [estado.regras.cura_alimento, hp0, estado.hp])
	# Ninguém pega: depois do tempo o Andread vai até ela e come.
	var a: Inimigo = (load("res://scenes/inimigos/andread.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(a)
	_so_golpes(a)
	a.busca_comida = true
	a.global_position = akemi.global_position + Vector2(-300, 0)
	await quadros(2)
	a.alvo = akemi
	a._recarga = 99.0
	a.vida = a.vida_max / 2
	var c2: ItemComida = (load("res://scenes/itens/coxinha.tscn") as PackedScene).instantiate()
	c2.position = a.position + Vector2(-160, 10)
	cena.mundo.add_child(c2)
	await quadros(40)
	checar(is_instance_valid(c2) and a._comida_disponivel() == null, "antes do tempo o Andread não vai buscar")
	akemi.global_position.x += 600.0  # jogador longe da comida
	c2.tempo_no_chao = c2.tempo_para_inimigo
	var vida0 := a.vida
	for i in 400:
		await physics_frame
		if not is_instance_valid(c2):
			break
	checar(not is_instance_valid(c2), "Andread foi até a coxinha e comeu")
	checar(a.vida == vida0 + roundi(a.vida_max * 0.25), "vida do Andread subiu 25%% (%d → %d)" % [vida0, a.vida])
	a.alvo = null
	a.queue_free()


## 16) Vozes: Davi grita ao golpear; derrota toca o grito com eco.
func _testar_vozes(cena: Node, akemi: Lutador) -> void:
	var davi: Lutador = (load("res://scenes/personagens/davi_silva.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(davi)
	await quadros(2)
	checar(davi.vozes_golpe.size() == 2, "Davi tem 2 gritos de luta")
	checar(davi.voz_derrota != null and akemi.voz_derrota != null, "Akemi e Davi têm grito de derrota")
	davi.derrotar()
	checar(davi._som_voz.playing and davi._som_voz.stream == davi.voz_derrota and davi._som_voz.bus == Lutador.BUS_ECO, "derrota: grito toca no bus com eco")
	var i := AudioServer.get_bus_index(Lutador.BUS_ECO)
	checar(i != -1 and AudioServer.get_bus_effect(i, 0) is AudioEffectDelay, "bus VozEco tem eco (delay)")
	davi.queue_free()


## 17) Defesa do Davi muda com o golpe: soco e chute têm defesas próprias, alternando.
func _testar_defesa_davi(cena: Node) -> void:
	var davi: Lutador = (load("res://scenes/personagens/davi_silva.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(davi)
	davi.global_position = Vector2(400, 440)
	await quadros(3)
	var sf := davi.sprite.sprite_frames
	checar(sf.get_frame_count(&"block") >= 2 and sf.has_animation(&"block_chute_4") and sf.has_animation(&"block_soco_2"), "Davi tem a guarda e 8 defesas (3 de soco, 5 de chute)")
	Input.action_press(&"bloquear")
	await quadros(6)
	checar(davi.estado == Lutador.Estado.BLOCK, "Davi levanta a guarda (I)")
	var chute: DadosAtaque = load("res://resources/ataques/andread_chute.tres")
	var soco: DadosAtaque = load("res://resources/ataques/andread_soco.tres")
	var vistas: Array[StringName] = []
	var repetiu := false
	for k in 8:
		davi._defende(chute, null)
		var a := davi.sprite.animation
		if not vistas.is_empty() and vistas[-1] == a:
			repetiu = true
		vistas.append(a)
		await quadros(16)
	checar(vistas.all(func(a: StringName) -> bool: return String(a).begins_with("block_chute_")), "chute: defesa de chute (%s)" % [vistas])
	checar(not repetiu, "chutes seguidos alternam a defesa (nunca a mesma duas vezes)")
	var unicas := {}
	for a in vistas:
		unicas[a] = true
	checar(unicas.size() >= 3, "chutes usam várias defesas (%d diferentes)" % unicas.size())
	davi._defende(soco, null)
	checar(String(davi.sprite.animation).begins_with("block_soco_"), "soco: defesa de soco (%s)" % davi.sprite.animation)
	await quadros(30)
	checar(davi.sprite.animation.begins_with("block_soco_") and davi.estado == Lutador.Estado.BLOCK, "depois da defesa continua na guarda")
	Input.action_release(&"bloquear")
	await quadros(30)
	checar(davi.estado == Lutador.Estado.COMBAT_IDLE, "soltou I: abaixa a guarda")
	davi.queue_free()


## 18) Chute do Davi: apertar chute várias vezes alterna perna direita e esquerda.
func _testar_chute_alternado_davi(cena: Node) -> void:
	var davi: Lutador = (load("res://scenes/personagens/davi_silva.tscn") as PackedScene).instantiate()
	cena.mundo.add_child(davi)
	davi.global_position = Vector2(300, 470)
	await quadros(5)
	checar(davi.ataque_chute_2 != null and davi.sprite.sprite_frames.has_animation(&"kick_left"), "Davi tem o chute da outra perna")
	var chutes: Array[StringName] = []
	for k in 4:
		Input.action_press(&"chute")
		await quadros(2)
		Input.action_release(&"chute")
		for i in 120:
			await physics_frame
			if davi.estado == Lutador.Estado.KICK:
				break
		chutes.append(davi.sprite.animation)
		for i in 120:
			await physics_frame
			if davi.estado != Lutador.Estado.KICK:
				break
	checar(chutes == [&"kick", &"kick_left", &"kick", &"kick_left"], "chutes seguidos alternam as pernas (%s)" % [chutes])
	await quadros(60)  # passa da janela: recomeça na perna da frente
	Input.action_press(&"chute")
	await quadros(2)
	Input.action_release(&"chute")
	await quadros(4)
	checar(davi.sprite.animation == &"kick", "depois de uma pausa recomeça no primeiro chute (%s)" % davi.sprite.animation)
	davi.queue_free()
