extends SceneTree
## Teste headless do counter attack (parry perfeito + KI) e da provocação (Y + KI). Uso:
##   Godot_console.exe --headless --path . -s res://ferramentas/testar_contra_provocacao.gd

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


func _initialize() -> void:
	_rodar.call_deferred()


## Fase nova com o lutador escolhido. Andread só dá golpes simples no chão.
func _abrir(lutador: String) -> Node:
	root.get_node(^"Jogo").lutador_escolhido = lutador
	var cena := (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
	cena.vida_infinita = false  # o teste confere o dano no lutador
	cena.reaparecer_inimigo = false
	cena.chegam_andread_ii_e_iii = false  # os testes usam o Andread comum
	root.add_child(cena)
	await quadros(5)
	var a: Inimigo = cena.andread
	a.chance_agarrar = 0.0
	a.chance_agarrar_bloqueando = 0.0
	a.distancia_pulo_min = 99999.0
	a.chance_punir = 0.0
	a.chance_recuar = 0.0
	a.chance_anti_aereo = 0.0
	a.chance_variar = 0.0
	a.busca_comida = false
	a.chance_bloqueio = 0.0
	a.chance_bloqueio_repetitivo = 0.0
	return cena


func _fechar(cena: Node) -> void:
	for acao in [&"bloquear", &"provocar", &"soco", &"chute"]:
		Input.action_release(acao)
	cena.queue_free()
	await quadros(2)


func _tocar(acao: StringName) -> void:
	Input.action_press(acao)
	await quadros(2)
	Input.action_release(acao)


## Andread ataca; o jogador segura I. Janela de parry enorme = todo bloqueio é perfeito.
## `escolha`: tecla apertada enquanto segura (&"soco"/&"chute"); vazio = não escolhe.
func _counter(lutador: String, ki_inicial: int, ki_por_parry := -1, escolha: StringName = &"") -> Dictionary:
	var cena := await _abrir(lutador)
	var j: Lutador = cena.jogador()
	var a: Inimigo = cena.andread
	var estado: EstadoCombate = cena.estado
	estado.regras.janela_parry = 5.0
	if ki_por_parry >= 0:
		estado.regras.parry_perfeito_ki = ki_por_parry
	estado.ki = ki_inicial
	j.olhando_esquerda = false
	a.position = j.position + Vector2(90, 0)
	a.recarga_min = 0.3
	a.recarga_max = 0.4
	a._recarga = 0.3
	var hp0 := estado.hp
	var vida0 := a.vida
	var r := {"counter": false, "derrubado": false, "bloqueios": 0, "ki_min": estado.ki, "anims": {}}
	var escolheu := false
	j.golpe_bloqueado.connect(func(_d: DadosAtaque, _t: float) -> void: r.bloqueios += 1)
	Input.action_press(&"bloquear")
	for i in 240:
		await physics_frame
		if j.esta_no_contra():
			r.counter = true
			r.anims[j.sprite.animation] = true
			if escolha != &"" and not escolheu and j.estado == Lutador.Estado.CONTRA_SEGURA:
				escolheu = true
				Input.action_press(escolha)
				await quadros(2)
				Input.action_release(escolha)
		if a.estado == Inimigo.Estado.DERRUBADO:
			r.derrubado = true
		r.ki_min = mini(r.ki_min, estado.ki)
		if r.derrubado or (r.bloqueios > 0 and i > 120):
			break
	Input.action_release(&"bloquear")
	await quadros(60)
	r.hp_perdido = hp0 - estado.hp
	r.dano = vida0 - a.vida
	r.estado_final = j.nome_estado()
	await _fechar(cena)
	return r


func _rodar() -> void:
	checar(InputMap.has_action(&"provocar"), "ação provocar existe (Y)")

	print("--- 0) Animações de provocação: duas por lutador, sorteadas")
	for nome in ["AKEMI SATO", "DAVI SILVA"]:
		var c := await _abrir(nome)
		var l: Lutador = c.jogador()
		var sf := l.sprite.sprite_frames
		checar(sf.has_animation(&"taunt_0") and sf.has_animation(&"taunt_1"), "%s tem taunt_0 e taunt_1" % nome)
		checar(not sf.get_animation_loop(&"taunt_0") and not sf.get_animation_loop(&"taunt_1"), "%s: provocações não ficam em loop" % nome)
		var vistas := {}
		for i in 40:
			vistas[l._sortear_taunt()] = true
		checar(vistas.has(&"taunt_0") and vistas.has(&"taunt_1") and vistas.size() == 2, "%s sorteia as duas" % nome)
		await _fechar(c)

	print("--- 1) Akemi: parry perfeito com KI = counter")
	var r := await _counter("AKEMI SATO", 60)
	checar(r.bloqueios > 0, "golpe do Andread foi defendido")
	checar(r.counter, "Akemi entrou no counter (segurou o golpe)")
	checar(r.derrubado, "Andread foi ao chão com o golpe do counter")
	checar(r.dano >= 20, "counter tirou vida do Andread (%d)" % r.dano)
	checar(r.hp_perdido == 0, "Akemi não perdeu vida")
	checar(r.ki_min <= 60 + 10 - 30, "counter gastou KI (mín. %d)" % r.ki_min)

	print("--- 2) Akemi: parry perfeito sem KI = sem counter")
	r = await _counter("AKEMI SATO", 0, 0)  # parry não dá KI: continua sem KI
	checar(r.bloqueios > 0, "golpe defendido")
	checar(not r.counter, "sem KI não há counter")
	checar(not r.derrubado, "Andread continua de pé")

	print("--- 3) Davi: counter também funciona")
	r = await _counter("DAVI SILVA", 60)
	checar(r.counter and r.derrubado, "Davi fez o counter e derrubou o Andread")

	print("--- 3b) Escolha do golpe durante a pegada")
	for nome in ["AKEMI SATO", "DAVI SILVA"]:
		var sf: SpriteFrames = load("res://assets/characters/%s/%s_frames.tres" % ["akemi" if nome == "AKEMI SATO" else "davi", "akemi" if nome == "AKEMI SATO" else "davi"])
		checar(sf.has_animation(&"counter_hold") and sf.has_animation(&"counter_soco") and sf.has_animation(&"counter_chute"), "%s tem counter_hold, counter_soco e counter_chute" % nome)
		r = await _counter(nome, 60, -1, &"chute")
		checar(r.anims.has(&"counter_hold"), "%s segura com counter_hold" % nome)
		checar(r.anims.has(&"counter_chute") and not r.anims.has(&"counter_soco") and r.derrubado, "%s: chute na pegada = counter de chute" % nome)
		r = await _counter(nome, 60, -1, &"soco")
		checar(r.anims.has(&"counter_soco") and not r.anims.has(&"counter_chute") and r.derrubado, "%s: soco na pegada = counter de soco" % nome)
	r = await _counter("AKEMI SATO", 60)
	checar((r.anims.has(&"counter_soco") or r.anims.has(&"counter_chute")) and r.derrubado, "sem escolher: o golpe sai sozinho")

	print("--- 4) Provocação com KI")
	var cena := await _abrir("AKEMI SATO")
	var j: Lutador = cena.jogador()
	var a: Inimigo = cena.andread
	var estado: EstadoCombate = cena.estado
	estado.ki = 40
	j.olhando_esquerda = false
	a.position = j.position + Vector2(200, 0)
	a.recarga_min = 99.0
	a.recarga_max = 99.0
	a._recarga = 99.0
	var irritados := [-1]
	j.provocou.connect(func(n: int) -> void: irritados[0] = n)
	await _tocar(&"provocar")
	await quadros(4)
	checar(j.sprite.animation in [&"taunt_0", &"taunt_1"], "Akemi usa uma das duas provocações (%s)" % j.sprite.animation)
	await quadros(26)
	checar(estado.ki == 40 - estado.regras.ki_provocar, "provocar gastou KI (%d)" % estado.ki)
	checar(irritados[0] == 1, "um inimigo caiu na provocação")
	checar(a.estado == Inimigo.Estado.RAIVA and a.esta_com_raiva(), "Andread ficou com raiva")
	# Nervoso não defende: mesmo com 100% de chance de bloqueio, o soco entra.
	a.chance_bloqueio = 1.0
	a.position = j.position + Vector2(85, 0)
	for i in 90:  # a provocação termina (dura o que a animação dura)
		if j.estado != Lutador.Estado.PROVOCANDO:
			break
		await physics_frame
	var vida0 := a.vida
	await _tocar(&"soco")
	await quadros(30)
	checar(a.vida < vida0, "com raiva ele não defende (vida %d -> %d)" % [vida0, a.vida])
	checar(a.esta_com_raiva(), "apanhar não acaba a raiva")
	await quadros(90)
	checar(not a.esta_com_raiva() and a.estado != Inimigo.Estado.RAIVA, "a raiva passa depois de alguns instantes")
	await _fechar(cena)

	print("--- 5) Provocação sem KI")
	cena = await _abrir("AKEMI SATO")
	j = cena.jogador()
	a = cena.andread
	estado = cena.estado
	estado.ki = 5
	a.position = j.position + Vector2(200, 0)
	await _tocar(&"provocar")
	await quadros(30)
	checar(estado.ki == 5, "sem KI não gasta nada")
	checar(j.estado != Lutador.Estado.PROVOCANDO and not a.esta_com_raiva(), "sem KI não provoca")
	await _fechar(cena)

	print("--- 6) Inimigo que não cai na provocação")
	cena = await _abrir("DAVI SILVA")
	j = cena.jogador()
	a = cena.andread
	estado = cena.estado
	estado.ki = 40
	a.cai_na_provocacao = false
	a.position = j.position + Vector2(200, 0)
	await _tocar(&"provocar")
	await quadros(30)
	checar(estado.ki == 40 - estado.regras.ki_provocar, "Davi provocou (gastou KI)")
	checar(not a.esta_com_raiva(), "esse inimigo ignora a provocação")
	await _fechar(cena)

	print("\n%d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
