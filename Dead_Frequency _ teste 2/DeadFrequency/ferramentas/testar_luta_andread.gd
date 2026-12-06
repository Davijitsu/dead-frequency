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


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var cena := (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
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
	await quadros(90)
	andread.global_position = akemi.global_position + Vector2(90, 0)
	andread._recarga = 0.0
	var pressionou := false
	for i in 150:
		await physics_frame
		if not pressionou and andread.estado == Inimigo.Estado.ATACANDO \
				and andread.sprite.frame >= 3:
			Input.action_press(&"bloquear")
			pressionou = true
		if perfeitos[0] > 0:
			break
	Input.action_release(&"bloquear")
	checar(perfeitos[0] > 0, "bloquear na hora certa = parry perfeito")
	await quadros(40)

	# --- 4) Andread bloqueia o soco da Akemi
	andread.chance_bloqueio = 1.0
	andread._recarga = 99.0
	await quadros(60)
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
	andread._recarga = 99.0
	await quadros(90)
	andread._recarga = 99.0
	andread.global_position = akemi.global_position + Vector2(80, 0)
	await quadros(5)
	Input.action_press(&"soco")
	await quadros(2)
	Input.action_release(&"soco")
	await quadros(40)
	checar(andread.vida < vida0, "soco sem bloqueio tira vida (%d -> %d)" % [vida0, andread.vida])
	checar(estado.score > score0, "soco que entra dá pontos")

	# --- 6) Combo jab → soco: dois golpes seguidos, sem voltar para a guarda
	checar(andread.sprite.sprite_frames.has_animation(&"jab"), "Andread tem animação jab")
	await quadros(120)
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
	checar(anims.size() >= 2 and anims[0] == &"jab" and anims[1] == &"punch", "jab emenda no soco (%s)" % [anims])
	checar(golpes_recebidos.has(&"jab"), "jab acerta a Akemi (%s)" % [golpes_recebidos])
	checar(estado.hp < hp2, "combo tira vida (%d -> %d)" % [hp2, estado.hp])

	# --- 7) Voz: gemido só às vezes; grito de derrota sempre
	checar(andread.voz_dano != null and andread.voz_morte != null, "Andread tem sons de dano e de morte")
	andread._recarga = 99.0
	andread.vida = 10000
	andread.vida_max = 10000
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
	a3.chance_bloqueio = 0.0
	a3._recarga = 99.0
	akemi.olhando_esquerda = false
	a3.global_position = akemi.global_position + Vector2(70, 0)
	await quadros(3)
	a3._recarga = 99.0
	# Com a vida cheia ele não se deixa agarrar: levanta a guarda.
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
	a4.chance_bloqueio = 0.0
	a4.chance_bloqueio_repetitivo = 1.0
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
	await quadros(60)
	a4._recarga = 99.0
	var variado: Array[bool] = []
	for dd in [soco_rep, chute_rep, soco_rep, chute_rep, soco_rep]:
		variado.append(a4.hurtbox.receber_golpe(dd, hb_ak))
		await quadros(12)
	checar(not variado.has(false), "alternando soco e chute os golpes entram (%s)" % [variado])

	print("\n%d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
