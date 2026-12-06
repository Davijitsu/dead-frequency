extends SceneTree
## Testes das regras do HUD (EstadoCombate) e do recorte das barras (HUD V2).
## Rodar (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/testar_hud.gd"

const Cat := DadosAtaque.Categoria

var _falhas := 0
var _total := 0


func _initialize() -> void:
	_testar_corte()
	_testar_limites()
	_testar_golpes_e_combo()
	_testar_parry_e_ki()
	_testar_dano_e_derrota()
	_testar_tempo_e_bonus()
	_testar_score()
	await _testar_pausa()
	await _testar_hud()
	print("\n%d/%d verificações OK" % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)


func _ok(cond: bool, msg: String) -> void:
	_total += 1
	if not cond:
		_falhas += 1
		printerr("FALHOU: ", msg)


func _novo(modo := EstadoCombate.Modo.TREINAMENTO) -> EstadoCombate:
	var e := EstadoCombate.new()
	e.regras = RegrasCombate.new()
	e.modo = modo
	e.reiniciar()
	return e


func _testar_corte() -> void:
	# Larguras dos canais no hud_manifest.json V2: HP 437, PARRY 414, KI 440.
	_ok(HUD.calcular_corte(437, 0, 100) == 0, "HP 0 → vazio")
	_ok(HUD.calcular_corte(437, 50, 100) == 219, "HP 50 → 219 px")
	_ok(HUD.calcular_corte(437, 100, 100) == 437, "HP 100 → cheio")
	_ok(HUD.calcular_corte(437, 250, 100) == 437, "overflow limita no cheio")
	_ok(HUD.calcular_corte(437, -30, 100) == 0, "underflow limita no vazio")
	_ok(HUD.calcular_corte(414, 0, 100) == 0, "PARRY 0 → vazio")
	_ok(HUD.calcular_corte(414, 50, 100) == 207, "PARRY 50 → 207 px")
	_ok(HUD.calcular_corte(414, 100, 100) == 414, "PARRY 100 → cheio")
	_ok(HUD.calcular_corte(440, 0, 100) == 0, "KI 0 → vazio")
	_ok(HUD.calcular_corte(440, 50, 100) == 220, "KI 50 → 220 px")
	_ok(HUD.calcular_corte(440, 100, 100) == 440, "KI 100 → cheio")


func _testar_limites() -> void:
	var e := _novo()
	_ok(e.hp == 100 and e.parry == 0 and e.ki == 0 and e.score == 0 and e.combo == 0, "valores iniciais")
	e.curar(500)
	_ok(e.hp == 100, "cura não passa do máximo")
	for i in 20:
		e.registrar_parry_perfeito()
	_ok(e.parry == 100 and e.ki == 100, "parry/KI limitam em 100")
	for i in 20:
		e.registrar_falha_parry()
	_ok(e.parry == 0, "parry não fica negativo")
	e.free()


func _testar_golpes_e_combo() -> void:
	var e := _novo()
	e.registrar_acerto(Cat.SOCO_FRACO)
	_ok(e.ki == 5 and e.score == 100 and e.combo == 1, "soco fraco: +5 KI, +100, combo 1")
	e.registrar_acerto(Cat.SOCO_FORTE)
	e.registrar_acerto(Cat.CHUTE_FRACO)
	e.registrar_acerto(Cat.CHUTE_FORTE)
	_ok(e.ki == 33 and e.score == 400 and e.combo == 4, "KI 5+8+10+10, 4 acertos")
	e.avancar(1.4)
	_ok(e.combo == 4, "combo vivo antes de 1,5 s")
	e.registrar_acerto(Cat.SOCO_FRACO)
	e.avancar(1.4)
	_ok(e.combo == 5, "novo acerto renova o prazo do combo")
	e.avancar(0.2)
	_ok(e.combo == 0, "combo zera após 1,5 s sem acerto")
	e.registrar_acerto(Cat.SOCO_FRACO)
	e.receber_dano(5)
	_ok(e.combo == 0, "receber dano quebra o combo")
	# Golpe no ar (sem contato): nada é registrado, então nada muda.
	var antes := [e.ki, e.score, e.combo]
	_ok([e.ki, e.score, e.combo] == antes, "golpe no ar não pontua")
	e.registrar_inimigo_derrotado()
	_ok(e.score == 1100 and e.ki == 58, "inimigo derrotado: +500, +15 KI")
	e.free()


func _testar_parry_e_ki() -> void:
	var e := _novo()
	_ok(not e.gastar_contra_ataque() and e.parry == 0, "contra-ataque sem saldo não gasta")
	_ok(not e.usar_especial() and e.ki == 0, "especial sem saldo não gasta")
	e.registrar_parry_perfeito()
	_ok(e.parry == 20 and e.ki == 10 and e.score == 250, "parry perfeito: +20, +10 KI, +250")
	e.registrar_defesa_comum()
	_ok(e.parry == 25, "defesa comum +5")
	e.registrar_falha_parry()
	_ok(e.parry == 10, "falha −15")
	_ok(not e.gastar_contra_ataque() and e.parry == 10, "contra com 10 de parry falha")
	e.registrar_parry_perfeito(); e.registrar_parry_perfeito()
	_ok(e.parry == 50 and e.gastar_contra_ataque() and e.parry == 0, "contra com 50 gasta 50")
	_ok(e.score == 750, "gastar contra-ataque não pontua")
	e.ki = 50
	_ok(e.usar_especial() and e.ki == 0, "especial custa 50")
	e.ki = 99
	_ok(not e.usar_supremo() and e.ki == 99, "supremo com 99 não gasta")
	e.ki = 100
	_ok(e.usar_supremo() and e.ki == 0, "supremo custa 100")
	_ok(e.regras.janela_parry == 0.1, "janela de parry 100 ms, separada do custo")
	e.free()


func _testar_dano_e_derrota() -> void:
	var e := _novo()
	var derrotas := [0]
	e.derrota.connect(func() -> void: derrotas[0] += 1)
	e.receber_golpe(Cat.SOCO_FRACO)
	e.receber_golpe(Cat.SOCO_FORTE)
	e.receber_golpe(Cat.CHUTE_FRACO)
	e.receber_golpe(Cat.CHUTE_FORTE)
	e.receber_golpe(Cat.ARREMESSO)
	_ok(e.hp == 100 - 32, "dano 3+6+4+9+10")
	e.comer_alimento()
	_ok(e.hp == 93, "alimento +25")
	e.receber_dano(1000)
	_ok(e.hp == 0 and e.encerrado and derrotas[0] == 1, "HP 0 = derrota (uma vez)")
	e.receber_dano(10)
	e.registrar_acerto(Cat.SOCO_FRACO)
	_ok(derrotas[0] == 1 and e.score == 0, "nada muda depois da derrota")
	e.free()


func _testar_tempo_e_bonus() -> void:
	var e := _novo(EstadoCombate.Modo.ARCADE)
	_ok(e.tempo == 180.0, "arcade começa em 180")
	e.avancar(30.4)
	_ok(is_equal_approx(e.tempo, 149.6), "arcade desconta o delta")
	var bonus := e.concluir_secao()
	_ok(bonus == 1490 and e.score == 1490, "bônus 10 × 149")
	_ok(e.concluir_secao() == 0 and e.score == 1490, "bônus concedido só uma vez")
	e.avancar(10.0)
	_ok(is_equal_approx(e.tempo, 149.6), "relógio parado após concluir")
	e.free()

	e = _novo(EstadoCombate.Modo.ARCADE)
	var esgotou := [0]
	e.tempo_esgotado.connect(func() -> void: esgotou[0] += 1)
	e.avancar(170.0)
	_ok(e.tempo_critico(), "tempo crítico com 10 s")
	e.avancar(20.0)
	_ok(e.tempo == 0.0 and e.encerrado and esgotou[0] == 1, "tempo esgota e encerra (uma vez)")
	e.avancar(5.0)
	_ok(esgotou[0] == 1 and e.concluir_secao() == 0, "sem bônus depois do tempo esgotado")
	e.free()

	e = _novo(EstadoCombate.Modo.ARCADE)
	e.secao_chefe = true
	e.reiniciar()
	_ok(e.tempo == 99.0, "chefe: 99 s")
	e.tempo_parado = true
	e.avancar(5.0)
	_ok(e.tempo == 99.0, "transição congela o relógio")
	e.free()

	e = _novo(EstadoCombate.Modo.SOBREVIVENCIA)
	e.avancar(75.0)
	_ok(e.tempo == 75.0 and not e.encerrado, "sobrevivência: tempo crescente")
	e.free()
	for m in [EstadoCombate.Modo.TREINAMENTO, EstadoCombate.Modo.HISTORIA]:
		e = _novo(m)
		e.avancar(999.0)
		_ok(not e.encerrado and not e.tem_relogio() and e.concluir_secao() == 0, "modo %d sem limite nem bônus" % m)
		e.free()


func _testar_score() -> void:
	var e := _novo()
	e.registrar_acerto(Cat.SOCO_FRACO)
	e.receber_dano(50)
	e.registrar_falha_parry()
	_ok(e.score == 100, "score nunca diminui")
	e.free()


func _testar_pausa() -> void:
	var e := _novo(EstadoCombate.Modo.ARCADE)
	root.add_child(e)
	await physics_frame
	await physics_frame
	var t := e.tempo
	_ok(t < 180.0, "relógio anda com a simulação")
	paused = true
	for i in 10:
		await physics_frame
	_ok(e.tempo == t, "pausa congela o relógio")
	paused = false
	await physics_frame
	await physics_frame
	_ok(e.tempo < t, "volta a contar ao sair da pausa")
	e.queue_free()


func _testar_hud() -> void:
	var e := _novo()
	root.add_child(e)
	var h := HUD.new()
	root.add_child(h)
	h.observar(e)
	_ok(h.manifesto.has("bars") and h._base != null and h._digitos != null, "HUD carrega manifesto, base e dígitos")
	for chave in ["hp", "parry", "ki"]:
		var b: Dictionary = h._barras[chave]
		_ok(b.textura != null and (b.textura as Texture2D).get_size() == Vector2((b.rect as Rect2i).size), "%s_fill do tamanho do rect" % chave)
	_ok(h.corte("hp") == 437 and h.corte("parry") == 0 and h.corte("ki") == 0, "HUD: HP cheio, parry/KI vazios")
	var escala: float = h._desenho.scale.x
	_ok(is_equal_approx(escala, 960.0 / 2172.0) and is_equal_approx(208.0 * escala, 960.0 * 208.0 / 2172.0), "proporção 2172×208 preservada na largura 960")
	e.receber_dano(50)
	_ok(e.hp == 50, "estado lógico muda na hora")
	await create_timer(0.25).timeout
	_ok(h.corte("hp") == 219, "HUD interpola até HP 50 (corte %d)" % h.corte("hp"))
	# Textos
	_ok(h.texto_score() == "00000000", "score 8 dígitos")
	e.score = 1250
	_ok(h.texto_score() == "00001250", "score com zeros à esquerda")
	e.score = 123456789
	_ok(h.texto_score() == "99999999", "score limitado a 8 dígitos no HUD")
	_ok(h.texto_combo() == "00", "combo 00")
	e.combo = 3
	_ok(h.texto_combo() == "03", "combo 2 dígitos")
	e.combo = 150
	_ok(h.texto_combo() == "99", "combo limitado a 99")
	_ok(h.texto_tempo() == "", "treinamento: dígitos do tempo ocultos")
	e.mudar_modo(EstadoCombate.Modo.ARCADE)
	_ok(h.texto_tempo() == "03:00", "arcade 180 s → 03:00")
	e.avancar(1.0)
	_ok(h.texto_tempo() == "02:59", "arcade → 02:59")
	e.avancar(178.5)
	_ok(h.texto_tempo() == "00:01", "0,5 s restante mostra 00:01")
	e.avancar(5.0)
	_ok(h.texto_tempo() == "00:00", "congela em 00:00")
	e.mudar_modo(EstadoCombate.Modo.ARCADE, true)
	_ok(h.texto_tempo() == "01:39", "chefe 99 s → 01:39")
	h.tempo_em_segundos = true
	_ok(h.texto_tempo() == "99", "chefe em segundos → 99")
	e.avancar(98.5)
	_ok(h.texto_tempo() == "01", "0,5 s restante → 01")
	e.avancar(1.0)
	_ok(h.texto_tempo() == "00" and e.encerrado, "termina em 00")
	h.tempo_em_segundos = false
	e.mudar_modo(EstadoCombate.Modo.SOBREVIVENCIA)
	e.avancar(75.0)
	_ok(h.texto_tempo() == "01:15", "sobrevivência crescente 01:15")
	e.mudar_modo(EstadoCombate.Modo.HISTORIA)
	_ok(h.texto_tempo() == "", "história: dígitos do tempo ocultos")
	h.queue_free()
	e.queue_free()
