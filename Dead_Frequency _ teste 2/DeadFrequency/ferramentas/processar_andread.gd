extends SceneTree
## Gera os quadros do inimigo ANDREAD a partir dos sheets em ferramentas/originais/andread/.
##
## Rodar (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_andread.gd"
##
## Todos os sheets têm transparência real. Por quadro:
##  - fica só o maior pedaço (o corpo) e os pedaços perto da caixa dele (faísca do golpe);
##    o texto embaixo dos quadros do walk (1 CONTACT (R), 2 DOWN…) fica de fora;
##  - escala: o walk define o tamanho (altura mediana = ALTURA, como o Davi); nos outros sheets
##    o quadro 0 (guarda) fica com FATOR_GUARDA da altura do quadro parado do walk;
##  - âncora: "tronco" = centro do peito e pé mais baixo (walk: o corpo não "dança");
##    "celula" = centro da célula e a linha do chão da fileira (reações e queda: o movimento
##    desenhado no sheet é preservado, inclusive ele no ar);
##  - todos os quadros na mesma tela, pés no mesmo ponto; alfa binário.

const ORIGINAIS := "res://ferramentas/originais/andread/"
const DESTINO := "res://assets/characters/andread/"
const FRAMES_TRES := "res://assets/characters/andread/andread_frames.tres"
const ALTURA := 236.0          # altura do corpo no jogo (px), como o Davi
## Altura da guarda (quadro 0 dos sheets de reação) em relação ao quadro parado do walk.
const FATOR_GUARDA := 0.95
const MARGEM_PES := 8
const LIMIAR_ALFA := 0.5

const SHEETS := [
	{"nome": "walk", "arquivo": "andread_walk_b.webp", "colunas": 4, "linhas": 2, "ancora": "tronco", "juntar": 2},
	{"nome": "hit_head", "arquivo": "andread_hit_head.webp", "colunas": 8, "linhas": 1, "ancora": "celula", "juntar": 40},
	{"nome": "hit_body", "arquivo": "andread_hit_body.webp", "colunas": 8, "linhas": 1, "ancora": "celula", "juntar": 6},
	{"nome": "knockdown", "arquivo": "andread_knockdown.webp", "colunas": 7, "linhas": 2, "ancora": "celula", "juntar": 6},
	# Guarda, soco e chute: o pé de trás fica plantado; a perna do chute invade a célula vizinha,
	# então a âncora segue o pé de trás (alinhado ao tronco do quadro 0).
	{"nome": "block", "arquivo": "andread_block.png", "colunas": 8, "linhas": 1, "ancora": "pe_tras", "juntar": 6},
	{"nome": "punch", "arquivo": "andread_punch.png", "colunas": 8, "linhas": 1, "ancora": "pe_tras", "juntar": 6},
	{"nome": "kick", "arquivo": "andread_kick.png", "colunas": 8, "linhas": 1, "ancora": "pe_tras", "juntar": 6},
	# Jab (a outra mão): 6 quadros numa fileira; o 3 é o braço esticado.
	{"nome": "jab", "arquivo": "andread_jab.png", "colunas": 6, "linhas": 1, "ancora": "pe_tras", "juntar": 6},
	# Chute frontal (perna da frente): 4x2; 3..5 perna esticada.
	{"nome": "front_kick", "arquivo": "andread_chute_frontal.png", "colunas": 4, "linhas": 2, "ancora": "pe_tras", "juntar": 6},
	# Pulo e golpes no ar: "arco" = x do tronco (alinhado ao quadro 0) e y no chão da fileira,
	# preservando a altura desenhada do pulo; o avanço para a frente é feito no código.
	{"nome": "jump", "arquivo": "andread_jump.png", "colunas": 11, "linhas": 1, "quadros": 11, "ancora": "arco", "juntar": 6},
	{"nome": "air_kick", "arquivo": "andread_air_kick.png", "colunas": 12, "linhas": 1, "quadros": 12, "ancora": "arco", "juntar": 6},
	# Soco no ar: o quadro 1 do sheet está errado (fica de fora das animações).
	{"nome": "air_punch", "arquivo": "andread_air_punch.png", "colunas": 9, "linhas": 1, "quadros": 9, "ancora": "arco", "juntar": 6},
	# Agarrão, derrubar (poeira no fim), rir e levantar.
	{"nome": "grab", "arquivo": "andread_grab.png", "colunas": 8, "linhas": 1, "quadros": 8, "ancora": "pe_tras", "juntar": 6},
	{"nome": "takedown", "arquivo": "andread_takedown.png", "colunas": 9, "linhas": 1, "quadros": 9, "ancora": "pe_tras", "juntar": 60},
	{"nome": "taunt", "arquivo": "andread_taunt.png", "colunas": 9, "linhas": 1, "quadros": 9, "ancora": "pe_tras", "juntar": 6},
	# Levantar: 6 quadros só na parte esquerda do sheet; escala pelo quadro em pé (5).
	{"nome": "get_up", "arquivo": "andread_get_up.png", "colunas": 8, "linhas": 1, "quadros": 6, "ref": 5, "ancora": "pe_tras", "juntar": 6},
]

## Animações: nome, sheet, quadros, fps, loop.
## walk: o quadro 0 é quase uma pose parada (vira o idle); no ciclo fazia o passo "engasgar".
## Reações: o quadro 0 (guarda) fica de fora para a reação começar já no impacto.
const ANIMACOES := [
	["idle", "walk", [0], 1.0, true],
	["walk", "walk", [1, 2, 3, 4, 5, 6, 7], 10.0, true],
	["hit_head", "hit_head", [1, 2, 3, 4, 5, 6, 7], 16.0, false],
	["hit_body", "hit_body", [1, 2, 3, 4, 5, 6, 7], 16.0, false],
	["knockdown", "knockdown", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13], 13.0, false],
	# Bloqueio: 1..4 levanta e segura (fica no último), 5..7 abaixa.
	["block", "block", [1, 2, 3, 4], 18.0, false],
	["block_end", "block", [5, 6, 7], 14.0, false],
	# Golpes: quadros ativos (hitbox) definidos em resources/ataques/andread_*.tres.
	["punch", "punch", [0, 1, 2, 3, 4, 5, 6, 7], 13.0, false],
	["kick", "kick", [0, 1, 2, 3, 4, 5, 6, 7], 12.0, false],
	["jab", "jab", [0, 1, 2, 3, 4, 5], 14.0, false],
	["front_kick", "front_kick", [0, 1, 2, 3, 4, 5, 6, 7], 13.0, false],
	# Pulo simples (11 quadros): 0 e 10 são a guarda (ficam de fora); 1-2 agacha, 3-8 no ar, 9 aterrissa.
	["jump", "jump", [1, 2, 3, 4, 5, 6, 7, 8, 9], 13.0, false],
	["air_kick", "air_kick", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 13.0, false],
	# Soco no ar sem o quadro 1 (errado).
	["air_punch", "air_punch", [0, 2, 3, 4, 5, 6, 7, 8], 12.0, false],
	# Agarrão: 0-4 avança e pega; 5-7 volta (errou).
	["grab", "grab", [0, 1, 2, 3, 4], 14.0, false],
	["grab_end", "grab", [5, 6, 7], 12.0, false],
	["takedown", "takedown", [0, 1, 2, 3, 4, 5, 6, 7, 8], 12.0, false],
	["taunt", "taunt", [0, 1, 2, 3, 4, 5, 6, 7, 8], 8.0, false],
	["get_up", "get_up", [0, 1, 2, 3, 4, 5], 9.0, false],
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))
	var todos := {}
	for s: Dictionary in SHEETS:
		var q := _extrair(s)
		var esperado: int = s.get("quadros", s.colunas * s.linhas)
		if q.size() != esperado:
			push_error("%s: esperava %d quadros, achei %d" % [s.nome, esperado, q.size()])
			quit(1)
			return
		todos[s.nome] = q

	# escalas: walk pela altura mediana; os outros pela guarda (quadro 0)
	var alturas: Array = []
	for q: Dictionary in todos.walk:
		alturas.append(q.img.get_height())
	alturas.sort()
	var escalas := {"walk": ALTURA / float(alturas[alturas.size() / 2])}
	var parado: float = todos.walk[0].img.get_height() * escalas.walk
	for s: Dictionary in SHEETS:
		if s.nome != "walk":
			escalas[s.nome] = parado * FATOR_GUARDA / float(todos[s.nome][s.get("ref", 0)].img.get_height())

	var esq := 0.0
	var dir := 0.0
	var cima := 0.0
	for s: Dictionary in SHEETS:
		var e: float = escalas[s.nome]
		for q: Dictionary in todos[s.nome]:
			esq = maxf(esq, q.ancora.x * e)
			dir = maxf(dir, (q.img.get_width() - q.ancora.x) * e)
			cima = maxf(cima, q.ancora.y * e)
	var meia := int(ceil(maxf(esq, dir))) + 2
	var tela := Vector2i(meia * 2, int(ceil(cima)) + MARGEM_PES + 2)
	tela.y += tela.y % 2
	var pes := Vector2(meia, tela.y - MARGEM_PES)
	print("tela %s  pés em %s  offset do Sprite = (0, %d)" % [tela, pes, -int(pes.y - tela.y / 2)])

	for s: Dictionary in SHEETS:
		print("%-10s escala %.4f" % [s.nome, escalas[s.nome]])
		var i := 0
		for q: Dictionary in todos[s.nome]:
			_na_tela(q, escalas[s.nome], tela, pes).save_png(ProjectSettings.globalize_path(DESTINO + "%s_%d.png" % [s.nome, i]))
			i += 1
	_gravar_frames()
	print("ok")
	quit()


func _extrair(s: Dictionary) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGINAIS + s.arquivo))
	img.convert(Image.FORMAT_RGBA8)
	var colunas: int = s.colunas
	var linhas: int = s.linhas
	var w := img.get_width()
	var h := img.get_height()
	var cw := float(w) / colunas
	var ch := float(h) / linhas
	var dados := img.get_data()
	var lim := int(LIMIAR_ALFA * 255.0)

	var rotulo := PackedInt32Array()
	rotulo.resize(w * h)
	rotulo.fill(-1)
	var comps: Array = []
	var pilha := PackedInt32Array()
	for inicio in w * h:
		if dados[inicio * 4 + 3] <= lim or rotulo[inicio] != -1:
			continue
		var id := comps.size()
		var c := {"n": 0, "sx": 0.0, "sy": 0.0, "x0": w, "y0": h, "x1": 0, "y1": 0}
		rotulo[inicio] = id
		pilha.append(inicio)
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			var y := p / w
			c.n += 1
			c.sx += x
			c.sy += y
			c.x0 = mini(c.x0, x); c.x1 = maxi(c.x1, x)
			c.y0 = mini(c.y0, y); c.y1 = maxi(c.y1, y)
			for v in [p - 1, p + 1, p - w, p + w]:
				if v < 0 or v >= w * h:
					continue
				if (v == p - 1 and x == 0) or (v == p + 1 and x == w - 1):
					continue
				if dados[v * 4 + 3] > lim and rotulo[v] == -1:
					rotulo[v] = id
					pilha.append(v)
		comps.append(c)

	var cel_de := PackedInt32Array()
	var corpo := {}
	if s.has("quadros"):
		# Sheets de uma fileira com espaçamento irregular: os N maiores pedaços são os corpos
		# (em ordem de x) e cada pedaço menor vai para o corpo mais perto.
		var ordem: Array = range(comps.size())
		ordem.sort_custom(func(a: int, b: int) -> bool: return comps[a].n > comps[b].n)
		var corpos: Array = ordem.slice(0, s.quadros)
		corpos.sort_custom(func(a: int, b: int) -> bool: return comps[a].sx / comps[a].n < comps[b].sx / comps[b].n)
		for k in corpos.size():
			corpo[k] = corpos[k]
		for id in comps.size():
			var cx: float = comps[id].sx / comps[id].n
			var melhor := 0
			var dist := INF
			for k in corpos.size():
				var b: Dictionary = comps[corpos[k]]
				var d := maxf(0.0, maxf(b.x0 - cx, cx - b.x1))
				if d < dist:
					dist = d
					melhor = k
			cel_de.append(melhor)
		colunas = corpos.size()
		linhas = 1
	else:
		for id in comps.size():
			var c: Dictionary = comps[id]
			var cel := clampi(int(c.sy / c.n / ch), 0, linhas - 1) * colunas + clampi(int(c.sx / c.n / cw), 0, colunas - 1)
			cel_de.append(cel)
			if not corpo.has(cel) or comps[corpo[cel]].n < c.n:
				corpo[cel] = id
	var manter := PackedByteArray()
	manter.resize(comps.size())
	var caixas := {}
	for cel in corpo:
		var b: Dictionary = comps[corpo[cel]]
		caixas[cel] = Rect2i(b.x0, b.y0, b.x1 - b.x0 + 1, b.y1 - b.y0 + 1)
	var juntar: int = s.juntar
	for id in comps.size():
		var c: Dictionary = comps[id]
		var cel := cel_de[id]
		var caixa: Rect2i = caixas[cel]
		var r := Rect2i(c.x0, c.y0, c.x1 - c.x0 + 1, c.y1 - c.y0 + 1)
		if id == corpo[cel] or (c.n >= 6 and caixa.grow(juntar).intersects(r)):
			manter[id] = 1
	# caixa final = união dos pedaços mantidos
	for id in comps.size():
		if manter[id] == 1 and id != corpo[cel_de[id]]:
			var c: Dictionary = comps[id]
			caixas[cel_de[id]] = (caixas[cel_de[id]] as Rect2i).merge(Rect2i(c.x0, c.y0, c.x1 - c.x0 + 1, c.y1 - c.y0 + 1))

	# chão de cada fileira (âncora "celula"): o pé mais baixo da fileira
	var chao := {}
	for cel in caixas:
		var linha: int = cel / colunas
		chao[linha] = maxi(chao.get(linha, 0), (caixas[cel] as Rect2i).end.y)

	var quadros: Array = []
	for cel in colunas * linhas:
		if not caixas.has(cel):
			continue
		var caixa: Rect2i = caixas[cel]
		var q := Image.create_empty(caixa.size.x, caixa.size.y, false, Image.FORMAT_RGBA8)
		var tronco_soma := 0.0
		var tronco_n := 0
		var t0 := caixa.position.y + int(caixa.size.y * 0.2)
		var t1 := caixa.position.y + int(caixa.size.y * 0.4)
		var base_pes := caixa.end.y - maxi(4, int(caixa.size.y * 0.04))
		var pe_tras := caixa.end.x
		for y in range(caixa.position.y, caixa.end.y):
			for x in range(caixa.position.x, caixa.end.x):
				var id := rotulo[y * w + x]
				if id < 0 or manter[id] == 0 or cel_de[id] != cel:
					continue
				q.set_pixel(x - caixa.position.x, y - caixa.position.y, img.get_pixel(x, y))
				if y >= t0 and y <= t1:
					tronco_soma += x
					tronco_n += 1
				if y >= base_pes:
					pe_tras = mini(pe_tras, x)
		var tronco_x := tronco_soma / maxi(tronco_n, 1)
		var ancora: Vector2
		if s.ancora == "tronco":
			ancora = Vector2(tronco_x - caixa.position.x, caixa.size.y)
		elif s.ancora == "arco":
			# x do tronco, y no chão da fileira: a altura do pulo desenhada no sheet é preservada.
			ancora = Vector2(tronco_x - caixa.position.x, chao[cel / colunas] - caixa.position.y)
		elif s.ancora == "pe_tras":
			ancora = Vector2(pe_tras - caixa.position.x, caixa.size.y)  # ajustado abaixo
		else:
			var centro := (cel % colunas + 0.5) * cw
			ancora = Vector2(centro - caixa.position.x, chao[cel / colunas] - caixa.position.y)
		quadros.append({"img": q, "ancora": ancora, "tronco_rel": tronco_x - pe_tras})
	# pe_tras: todos os quadros deslocados como o quadro 0, para a guarda ficar alinhada ao idle
	var ref: int = s.get("ref", 0)
	if s.ancora == "pe_tras" and not quadros.is_empty():
		var desloc: float = quadros[ref].tronco_rel
		for q: Dictionary in quadros:
			q.ancora.x += desloc
	return quadros


func _na_tela(q: Dictionary, escala: float, tela: Vector2i, pes: Vector2) -> Image:
	var src := Vector2i(roundi(tela.x / escala), roundi(tela.y / escala))
	var base := Image.create_empty(src.x, src.y, false, Image.FORMAT_RGBA8)
	var destino := Vector2i((pes / escala - q.ancora).round())
	base.blit_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), destino)
	for y in src.y:
		for x in src.x:
			var c := base.get_pixel(x, y)
			if c.a > 0.0:
				base.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	while base.get_width() / 2 >= tela.x:
		base.resize(base.get_width() / 2, base.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	base.resize(tela.x, tela.y, Image.INTERPOLATE_BILINEAR)
	for y in tela.y:
		for x in tela.x:
			var c := base.get_pixel(x, y)
			if c.a >= LIMIAR_ALFA:
				base.set_pixel(x, y, Color(c.r / c.a, c.g / c.a, c.b / c.a, 1.0))
			else:
				base.set_pixel(x, y, Color(0, 0, 0, 0))
	return base


func _gravar_frames() -> void:
	var ids := {}
	var ext := ""
	var anims: Array[String] = []
	for a: Array in ANIMACOES:
		var quadros: Array[String] = []
		for i: int in a[2]:
			var arquivo := "%s_%d.png" % [a[1], i]
			if not ids.has(arquivo):
				ids[arquivo] = ids.size() + 1
				ext += '[ext_resource type="Texture2D" path="%s%s" id="%d"]\n' % [DESTINO, arquivo, ids[arquivo]]
			quadros.append('{\n"duration": 1.0,\n"texture": ExtResource("%d")\n}' % ids[arquivo])
		anims.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}' \
			% [", ".join(quadros), "true" if a[4] else "false", a[0], a[3]])
	var texto := '[gd_resource type="SpriteFrames" format=3]\n\n' + ext \
		+ "\n[resource]\nanimations = [" + ", ".join(anims) + "]\n"
	var f := FileAccess.open(FRAMES_TRES, FileAccess.WRITE)
	f.store_string(texto)
