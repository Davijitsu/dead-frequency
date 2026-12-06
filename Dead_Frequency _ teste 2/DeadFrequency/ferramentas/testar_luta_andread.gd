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

	print("\n%d ok, %d falhas" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
