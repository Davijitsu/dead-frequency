extends SceneTree
## Gera os quadros do Davi Silva a partir dos sheets em ferramentas/originais/davi/.
##
## Rodar (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_davi.gd"
## Depois rode processar_davi_reacoes.gd: este script reescreve davi_frames.tres e as
## animações de dano/queda/levantar/agarrar/derrubada (acrescentadas por ele) somem.
##
## Os sheets do Davi já têm transparência real (diferente dos da Akemi), então aqui não há
## remoção de xadrez: só separação dos quadros, escala, âncora nos pés e alfa binário.
##
## - Quadros vizinhos se encostam nos sheets: a separação é por componentes conectados
##   (cada pedaço vai para a célula onde está o seu centro).
## - Cada sheet foi desenhado numa escala diferente: ESCALA iguala o tamanho da cabeça.
## - Âncora: "celula" = centro da célula e linha do chão do sheet (golpes e guarda, os pés
##   ficam parados); "tronco" = centro do peito (walk/run); no pulo, a base do quadro (os pés).
## - Retoques manuais: igual à Akemi. Um PNG editado à mão em assets/characters/davi/ é copiado
##   para ferramentas/retoques/davi/ e preservado; arquivo em retoques/davi/ sempre vence.

const ORIGINAIS := "res://ferramentas/originais/davi/"
const DESTINO := "res://assets/characters/davi/"
const RETOQUES := "res://ferramentas/retoques/davi/"
const REGISTRO := "res://ferramentas/retoques/davi/_gerados.json"
const FRAMES_TRES := "res://assets/characters/davi/davi_frames.tres"
const MARGEM_PES := 8          # px entre os pés e a base da tela
const LIMIAR_ALFA := 0.5

const SHEETS := [
	{"nome": "combat_idle", "arquivo": "davi_combat_idle.webp", "n": 8, "escala": 0.46, "ancora": "celula"},
	{"nome": "walk", "arquivo": "davi_walk.webp", "n": 10, "escala": 0.5435, "ancora": "tronco"},
	{"nome": "run", "arquivo": "davi_run.webp", "n": 8, "escala": 0.58, "ancora": "tronco"},
	{"nome": "jab", "arquivo": "davi_soco_b.webp", "n": 8, "escala": 0.468, "ancora": "celula"},
	{"nome": "cross", "arquivo": "davi_soco_a.webp", "n": 8, "escala": 0.456, "ancora": "celula"},
	{"nome": "power_cross", "arquivo": "davi_soco_c.webp", "n": 8, "escala": 0.551, "ancora": "celula"},
	{"nome": "kick", "arquivo": "davi_kick.webp", "n": 8, "escala": 0.481, "ancora": "celula"},
	{"nome": "jump", "arquivo": "davi_jump.webp", "n": 8, "escala": 0.554, "ancora": "pes"},
]

## Animações do SpriteFrames: nome, quadros [sheet, índice], fps, loop.
const ANIMACOES := [
	["idle", "combat_idle", [0, 1, 2, 3, 4, 5, 6, 7], 7.0, true],
	["combat_idle", "combat_idle", [0, 1, 2, 3, 4, 5, 6, 7], 9.0, true],
	["walk", "walk", [1, 2, 3, 4, 5, 6, 7, 8, 9], 12.0, true],
	["run", "run", [0, 1, 2, 3, 4, 5, 6, 7], 14.0, true],
	["jab", "jab", [0, 1, 2, 3, 4, 5, 6, 7], 20.0, false],
	["cross", "cross", [0, 1, 2, 3, 4, 5, 6, 7], 20.0, false],
	["power_cross", "power_cross", [0, 1, 2, 3, 4, 5, 6, 7], 16.0, false],
	["kick", "kick", [0, 1, 2, 3, 4, 5, 6, 7], 15.0, false],
	["jump", "jump", [1, 2, 3, 4, 5, 6], 12.0, false],
	["landing", "jump", [7, 0], 14.0, false],
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RETOQUES))

	# 1) separa e mede todos os quadros (em pixels do jogo, relativos à âncora)
	var todos := {}   # nome -> Array de quadros
	var esq := 0.0
	var dir := 0.0
	var cima := 0.0
	for s: Dictionary in SHEETS:
		var quadros := _extrair(s)
		todos[s.nome] = quadros
		for q: Dictionary in quadros:
			esq = maxf(esq, q.ancora.x * s.escala)
			dir = maxf(dir, (q.img.get_width() - q.ancora.x) * s.escala)
			cima = maxf(cima, q.ancora.y * s.escala)
		print("%-12s %d quadros" % [s.nome, quadros.size()])

	# 2) tela comum: âncora (pés) no centro horizontal, MARGEM_PES acima da base
	var meia := int(ceil(maxf(esq, dir))) + 2
	var tela := Vector2i(meia * 2, int(ceil(cima)) + MARGEM_PES + 2)
	tela.y += tela.y % 2
	var pes := Vector2(meia, tela.y - MARGEM_PES)
	print("tela %s  pés em %s  offset do Sprite = (0, %d)" % [tela, pes, -int(pes.y - tela.y / 2)])

	# 3) grava, respeitando retoques
	var registro := _ler_registro()
	for s: Dictionary in SHEETS:
		var i := 0
		for q: Dictionary in todos[s.nome]:
			var arquivo := "%s_%d.png" % [s.nome, i]
			var img := _na_tela(q, s.escala, tela, pes)
			_gravar(arquivo, img, registro)
			i += 1
	_gravar_registro(registro)
	_gravar_frames()
	print("ok")
	quit()


# ------------------------------------------------------------------ separação dos quadros

func _extrair(s: Dictionary) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGINAIS + s.arquivo))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var n: int = s.n
	var cw: float = float(w) / n
	var dados := img.get_data()

	# máscara (alfa acima do limiar; o fundo esfumaçado do kick tem alfa baixo)
	var mascara := PackedByteArray()
	mascara.resize(w * h)
	var lim := int(LIMIAR_ALFA * 255.0)
	for p in w * h:
		mascara[p] = 1 if dados[p * 4 + 3] > lim else 0

	# componentes conectados (8 vizinhos)
	var rotulo := PackedInt32Array()
	rotulo.resize(w * h)
	rotulo.fill(-1)
	var comps: Array = []   # {n, soma_x, x0, x1}
	var pilha := PackedInt32Array()
	for inicio in w * h:
		if mascara[inicio] == 0 or rotulo[inicio] != -1:
			continue
		var id := comps.size()
		var c := {"n": 0, "soma_x": 0.0, "x0": w, "x1": 0}
		rotulo[inicio] = id
		pilha.append(inicio)
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			var y := p / w
			c.n += 1
			c.soma_x += x
			c.x0 = mini(c.x0, x)
			c.x1 = maxi(c.x1, x)
			for dy in [-1, 0, 1]:
				var yy: int = y + dy
				if yy < 0 or yy >= h:
					continue
				for dx in [-1, 0, 1]:
					var xx: int = x + dx
					if xx < 0 or xx >= w:
						continue
					var v := yy * w + xx
					if mascara[v] == 1 and rotulo[v] == -1:
						rotulo[v] = id
						pilha.append(v)
		comps.append(c)

	# cada componente vai para a célula do seu centro; um componente gigante que atravessa
	# células (dois corpos encostados) é dividido pela coluna.
	var celula_do_comp := PackedInt32Array()
	var cortes := {}   # id do componente -> colunas de corte (onde os corpos menos se tocam)
	for id in comps.size():
		var c: Dictionary = comps[id]
		if c.n >= 40 and c.x1 - c.x0 > cw * 1.35:
			var colunas := PackedInt32Array()
			colunas.resize(w)
			for p in w * h:
				if rotulo[p] == id:
					colunas[p % w] += 1
			var lista := PackedInt32Array()
			for b in range(1, n):
				var borda := int(b * cw)
				if borda <= c.x0 or borda >= c.x1:
					continue
				var melhor := borda
				for x in range(maxi(c.x0, int(borda - cw * 0.45)), mini(c.x1, int(borda + cw * 0.45))):
					if colunas[x] < colunas[melhor]:
						melhor = x
				lista.append(melhor)
			cortes[id] = lista
	for c: Dictionary in comps:
		if c.n < 40:
			celula_do_comp.append(-2)  # sujeira
		elif c.x1 - c.x0 > cw * 1.35:
			celula_do_comp.append(-1)  # dividir por coluna
			print("  %s: componente largo dividido (x %d..%d)" % [s.nome, c.x0, c.x1])
		else:
			celula_do_comp.append(clampi(int(c.soma_x / c.n / cw), 0, s.n - 1))

	# caixas de cada quadro
	var caixa := []
	for i in s.n:
		caixa.append(Rect2i())
	var celula_px := PackedInt32Array()
	celula_px.resize(w * h)
	celula_px.fill(-1)
	for p in w * h:
		var id := rotulo[p]
		if id < 0:
			continue
		var cel := celula_do_comp[id]
		if cel == -2:
			continue
		if cel == -1:
			# célula da esquerda do primeiro corte + quantos cortes ficam à esquerda do pixel
			var lista: PackedInt32Array = cortes[id]
			var x := p % w
			cel = clampi(int(comps[id].x0 / cw), 0, n - 1)
			for corte in lista:
				if x >= corte:
					cel += 1
			cel = mini(cel, n - 1)
		celula_px[p] = cel
		var pt := Rect2i(p % w, p / w, 1, 1)
		caixa[cel] = pt if caixa[cel].size == Vector2i.ZERO else caixa[cel].merge(pt)

	# linha do chão do sheet = base mais baixa entre os quadros
	var chao := 0
	for r: Rect2i in caixa:
		chao = maxi(chao, r.end.y)

	var quadros := []
	for i in s.n:
		var r: Rect2i = caixa[i]
		var q := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
		for y in r.size.y:
			for x in r.size.x:
				var p := (r.position.y + y) * w + r.position.x + x
				if celula_px[p] == i:
					q.set_pixel(x, y, img.get_pixel(r.position.x + x, r.position.y + y))
		var ancora := Vector2.ZERO
		match s.ancora:
			"celula":
				ancora = Vector2((i + 0.5) * cw - r.position.x, chao - r.position.y)
			"tronco":
				ancora = Vector2(_centro_tronco(q), chao - r.position.y)
			"pes":
				ancora = Vector2((i + 0.5) * cw - r.position.x, r.size.y)
		quadros.append({"img": q, "ancora": ancora})
	return quadros


## Centro horizontal do peito (faixa entre 18% e 42% da altura do quadro).
func _centro_tronco(q: Image) -> float:
	var soma := 0.0
	var n := 0
	for y in range(int(q.get_height() * 0.18), int(q.get_height() * 0.42)):
		for x in q.get_width():
			if q.get_pixel(x, y).a > LIMIAR_ALFA:
				soma += x
				n += 1
	return soma / maxf(n, 1)


# ------------------------------------------------------------------ escala e tela

## Coloca o quadro numa tela de origem proporcional e reduz para a tela do jogo
## (alfa pré-multiplicado na redução, alfa binário no fim: borda dura sem franja).
func _na_tela(q: Dictionary, escala: float, tela: Vector2i, pes: Vector2) -> Image:
	var src := Vector2i(roundi(tela.x / escala), roundi(tela.y / escala))
	var base := Image.create_empty(src.x, src.y, false, Image.FORMAT_RGBA8)
	var destino := Vector2i((pes / escala - q.ancora).round())
	base.blit_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), destino)
	# pré-multiplica
	for y in src.y:
		for x in src.x:
			var c := base.get_pixel(x, y)
			if c.a > 0.0:
				base.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	# reduz em etapas (meia escala por vez) para não perder detalhe, depois ajusta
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


# ------------------------------------------------------------------ gravação e retoques

func _gravar(arquivo: String, img: Image, registro: Dictionary) -> void:
	var destino: String = DESTINO + arquivo
	var retoque: String = RETOQUES + arquivo
	if FileAccess.file_exists(destino) and registro.has(arquivo) \
			and FileAccess.get_md5(destino) != registro[arquivo] and not FileAccess.file_exists(retoque):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(destino), ProjectSettings.globalize_path(retoque))
		print("  retoque manual preservado: ", arquivo)
	if FileAccess.file_exists(retoque):
		var r := Image.load_from_file(ProjectSettings.globalize_path(retoque))
		r.save_png(ProjectSettings.globalize_path(destino))
	else:
		img.save_png(ProjectSettings.globalize_path(destino))
	registro[arquivo] = FileAccess.get_md5(destino)


func _ler_registro() -> Dictionary:
	if not FileAccess.file_exists(REGISTRO):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(REGISTRO))
	return d if d is Dictionary else {}


func _gravar_registro(registro: Dictionary) -> void:
	var f := FileAccess.open(REGISTRO, FileAccess.WRITE)
	f.store_string(JSON.stringify(registro, "\t", true))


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
