extends SceneTree
## Teste jogado: um "jogador robô" controla a Akemi pelos mesmos botões do teclado numa luta
## inteira na academia (Andread → Andread II → Andread III) e anota tudo o que acontece:
## golpes e combinações dos inimigos, defesas e guardas, agarrões, quedas e jeitos de
## levantar, provocações, risadas, chegada de cada inimigo. Salva fotos de tempos em tempos.
## Uso (com janela, para as fotos):
##   Godot.exe --path . -s res://ferramentas/jogar_sozinho.gd
## Registro e fotos em: C:/GAME BEAT E UP/TESTE_JOGO/

const PASTA := "C:/GAME BEAT E UP/TESTE_JOGO/"
const DURACAO_MAX := 60 * 240   # quadros (4 min)
const FOTO_CADA := 45           # quadros

var c: Node
var j: Lutador
var _log: FileAccess
var _t := 0
var _segurando := {}            # ação -> quadros restantes
var _bloqueando_ataque: Object = null
var _ultimo_golpe := 0
var _soco_vez := true
var _intervalo := 24
var _recuando := 0
var _est_j := -1
var _est_ini := {}              # inimigo -> [estado, animação]
var _seq_ini := {}              # inimigo -> golpes seguidos na combinação atual
var _conhecidos := {}
var _anim_j := &""
var _foto := 0
var _contagem := {}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA)
	for f in DirAccess.get_files_at(PASTA):
		DirAccess.remove_absolute(PASTA + f)
	_log = FileAccess.open(PASTA + "registro.txt", FileAccess.WRITE)
	_rodar.call_deferred()


func _anotar(texto: String) -> void:
	var linha := "%6.1fs  %s" % [_t / 60.0, texto]
	print(linha)
	_log.store_line(linha)
	_log.flush()


func _contar(chave: String) -> void:
	_contagem[chave] = _contagem.get(chave, 0) + 1


func _apertar(acao: StringName, quadros := 2) -> void:
	Input.action_press(acao)
	_segurando[acao] = quadros


func _soltar_tudo_movimento() -> void:
	for a in [&"mover_direita", &"mover_esquerda", &"mover_cima", &"mover_baixo"]:
		if not _segurando.has(a):
			Input.action_release(a)


func _rodar() -> void:
	root.get_node(^"Jogo").lutador_escolhido = "AKEMI SATO"
	c = (load("res://scenes/main/academia.tscn") as PackedScene).instantiate()
	root.add_child(c)
	await physics_frame
	await physics_frame
	j = c.jogador()
	j.atingido.connect(func(d: DadosAtaque) -> void: _contar("akemi apanhou"))
	j.golpe_bloqueado.connect(func(d: DadosAtaque, _tg: float) -> void:
		_contar("akemi defendeu")
		await process_frame
		_anotar("Akemi DEFENDEU %s com a guarda %s" % [d.animacao, j.sprite.animation]))
	_anotar("início: Akemi HP %d, KI %d" % [c.estado.hp, c.estado.ki])
	while _t < DURACAO_MAX:
		await physics_frame
		_t += 1
		_passo()
		if _t % FOTO_CADA == 0 and DisplayServer.get_name() != "headless":
			_tirar_foto("")
		if c.estado.encerrado:
			_anotar("luta encerrada")
			break
		if _todos_derrotados():
			_anotar("os três Andreads foram derrotados")
			for k in 120:
				await physics_frame
			break
	_resumo()
	quit()


func _todos_derrotados() -> bool:
	if _conhecidos.size() < 3:
		return false
	for n in _conhecidos:
		if is_instance_valid(n) and n.vida > 0:
			return false
	return true


func _tirar_foto(motivo: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var img := root.get_texture().get_image()
	img.resize(img.get_width() / 2, img.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	img.save_png(PASTA + "%04d%s.png" % [_foto, ("_" + motivo) if motivo != "" else ""])
	_foto += 1


func _alvo() -> Inimigo:
	var melhor: Inimigo = null
	for n in c.get_tree().get_nodes_in_group(&"inimigos"):
		var a := n as Inimigo
		if a == null or a.vida <= 0 or not a.visible:
			continue
		if melhor == null or absf(a.global_position.x - j.global_position.x) < absf(melhor.global_position.x - j.global_position.x):
			melhor = a
	return melhor


func _passo() -> void:
	# solta botões apertados
	for a in _segurando.keys():
		_segurando[a] -= 1
		if _segurando[a] <= 0:
			Input.action_release(a)
			_segurando.erase(a)
	_observar()
	# mantém a Akemi viva para ver a luta toda
	if c.estado.hp < c.estado.regras.hp_max * 0.25:
		c.estado.curar(c.estado.regras.hp_max)
		_anotar("(teste) Akemi recuperou a vida para continuar")
	var a := _alvo()
	if a == null:
		_soltar_tudo_movimento()
		return
	if j.estado in [Lutador.Estado.CAIDA, Lutador.Estado.LEVANTANDO, Lutador.Estado.AGARRADA, Lutador.Estado.HURT]:
		Input.action_release(&"bloquear")
		_soltar_tudo_movimento()
		return
	var dx := a.global_position.x - j.global_position.x
	var dy := a.global_position.y - j.global_position.y
	var dist := absf(dx)
	# Defesa: às vezes segura a guarda contra o golpe que vem.
	var vem: DadosAtaque = a.ataque_em_curso()
	if vem and dist < 230.0 and not a.esta_pulando():
		if _bloqueando_ataque != a and randf() < 0.55:
			_bloqueando_ataque = a
		if _bloqueando_ataque == a:
			_soltar_tudo_movimento()
			Input.action_press(&"bloquear")
			return
	elif _bloqueando_ataque:
		_bloqueando_ataque = null
		Input.action_release(&"bloquear")
	# Anti-aéreo: ele vem pulando para cima dela.
	if a.esta_pulando() and dist < 240.0 and _t - _ultimo_golpe > 10:
		_ultimo_golpe = _t
		_apertar(&"chute")
		return
	# Vira para ele.
	if (dx < 0.0) != j.olhando_esquerda and dist > 10.0:
		_apertar(&"mover_esquerda" if dx < 0.0 else &"mover_direita", 1)
		return
	# Às vezes recua um pouco (dá espaço para ele atacar).
	if _recuando > 0:
		_recuando -= 1
		Input.action_press(&"mover_esquerda" if dx > 0.0 else &"mover_direita")
		return
	# Derrubou e tem KI: às vezes provoca.
	if a.estado == Inimigo.Estado.DERRUBADO and not a.pode_levar_golpe_no_chao() and c.estado.ki >= 15 and randf() < 0.02:
		_apertar(&"provocar")
		return
	# Provoca de longe quando tem KI.
	if c.estado.ki >= 40 and dist > 260.0 and randf() < 0.01:
		_apertar(&"provocar")
		return
	# Anda até a distância de luta (com o caído, chega mais perto).
	var caido := a.pode_levar_golpe_no_chao()
	var longe := 190.0 if caido else 125.0
	Input.action_release(&"mover_direita")
	Input.action_release(&"mover_esquerda")
	Input.action_release(&"mover_cima")
	Input.action_release(&"mover_baixo")
	var mexeu := false
	if dist > longe:
		Input.action_press(&"mover_direita" if dx > 0.0 else &"mover_esquerda")
		mexeu = true
	if absf(dy) > 6.0:
		Input.action_press(&"mover_baixo" if dy > 0.0 else &"mover_cima")
		mexeu = true
	if mexeu and dist > longe:
		return
	# Ataca: alterna soco e chute (sequência rápida = combinação dela).
	if _t - _ultimo_golpe > _intervalo and absf(dy) <= 10.0 and a.estado != Inimigo.Estado.NO_CHAO:
		if a.estado == Inimigo.Estado.DERRUBADO and not caido:
			return  # levantando: espera
		_ultimo_golpe = _t
		# ritmo de gente: às vezes emenda rápido, às vezes espera, às vezes recua
		_intervalo = [16, 22, 30, 45, 60].pick_random()
		if not caido and randf() < 0.12:
			_recuando = randi_range(15, 35)
			return
		if not caido and a.chance_de_ser_agarrado() > 0.6 and randf() < 0.3:
			_apertar(&"agarrar")
		else:
			_apertar(&"soco" if (_soco_vez or caido) else &"chute")
			_soco_vez = not _soco_vez


func _observar() -> void:
	# Akemi
	if j.estado != _est_j:
		var nome: String = Lutador.Estado.keys()[j.estado]
		if nome in ["CAIDA", "AGARRADA", "PROVOCANDO", "LEVANTANDO", "CONTRA_GOLPE"]:
			await process_frame
			var extra := ""
			if nome == "LEVANTANDO":
				extra = " (%s, energia %.0f%%)" % [j.sprite.animation, j.energia * 100]
				_contar("akemi levantou " + str(j.sprite.animation))
			if nome == "PROVOCANDO":
				extra = " (%s)" % j.sprite.animation
				_contar("akemi provocou")
			if nome == "CAIDA":
				_contar("akemi caiu")
			_anotar("Akemi → %s%s" % [nome, extra])
			if nome in ["CAIDA", "PROVOCANDO", "AGARRADA"]:
				_tirar_foto(nome.to_lower())
		_est_j = j.estado
	if j.sprite.animation != _anim_j:
		_anim_j = j.sprite.animation
		if str(_anim_j) in ["ground_punch", "ground_punch_jump", "anti_air_kick"]:
			_contar("akemi " + str(_anim_j))
			_anotar("Akemi usa %s" % _anim_j)
	# Inimigos
	for n in c.get_tree().get_nodes_in_group(&"inimigos"):
		var a := n as Inimigo
		if a == null:
			continue
		if not _conhecidos.has(a):
			_conhecidos[a] = true
			_anotar("ENTROU %s (vida %d)" % [a.nome, a.vida])
			_tirar_foto("entrou")
		var ant: Array = _est_ini.get(a, [-1, &""])
		var est := a.estado
		var anim := a.sprite.animation
		if est == Inimigo.Estado.ATACANDO and (ant[0] != est or ant[1] != anim):
			var seguidos: int = (_seq_ini.get(a, 0) + 1) if ant[0] == est else 1
			_seq_ini[a] = seguidos
			if seguidos == 2:
				_contar("combinações %s" % a.nome)
			_contar("golpes %s" % a.nome)
			_anotar("  %s golpe %s%s" % [a.nome, anim, ("  ← combinação, %dº golpe" % seguidos) if seguidos > 1 else ""])
		if est != ant[0]:
			var nome: String = Inimigo.Estado.keys()[est]
			match nome:
				"AGARRANDO":
					_contar("agarrões %s" % a.nome)
					_anotar("  %s tenta AGARRAR (Akemi defendendo muito: %s)" % [a.nome, a.alvo_defende_muito()])
				"DERRUBANDO":
					_anotar("  %s DERRUBA a Akemi" % a.nome)
				"RINDO":
					_contar("%s %s depois" % [a.nome, anim])
					_anotar("  %s %s" % [a.nome, "PROVOCA (taunt)" if anim == &"taunt" else "APONTA E RI"])
					_tirar_foto("andread_" + str(anim))
				"DERRUBADO":
					_contar("%s caiu (golpes seguidos)" % a.nome)
					_anotar("  %s CAIU (vida %d)" % [a.nome, a.vida])
				"CAINDO":
					_anotar("  %s DERROTADO" % a.nome)
					_tirar_foto("derrotado")
				"PULANDO":
					_anotar("  %s pula (%s)" % [a.nome, anim])
		_est_ini[a] = [est, anim]


func _resumo() -> void:
	_anotar("---- RESUMO ----")
	var chaves := _contagem.keys()
	chaves.sort()
	for k in chaves:
		_anotar("%-40s %d" % [k, _contagem[k]])
	_anotar("Akemi HP %d  KI %d  score %d" % [c.estado.hp, c.estado.ki, c.estado.score])
	_log.close()
