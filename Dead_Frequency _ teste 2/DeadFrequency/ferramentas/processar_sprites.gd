extends SceneTree
## Corta, limpa e alinha TODOS os sprite sheets da Akemi numa tela comum.
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_sprites.gd"
##
## Para cada quadro:
##  - remove o fundo (transparência real ou branco/cinza claro ligado à borda da célula);
##  - limpa franja clara, buracos internos e pontinhos soltos;
##  - escala (uma escala por sheet, nunca por quadro) com alfa binário;
##  - cola numa tela comum a TODAS as animações, com a âncora (pés no chão) sempre no mesmo pixel.
##
## Modos de âncora:
##  "pes"     -> base do desenho + centro do tronco (sheets antigos idle/walk, sem chão comum).
##  "celula"  -> ponto fixo da célula (ex.: 96,208): preserva o movimento desenhado pelo artista.
##  "quadril" -> quadros aéreos: X fixo da célula, Y = faixa (cinto) + altura do quadril em pé.
##               Remove a subida já desenhada no sheet; a altura do pulo vem do código.
## Saída: assets/characters/akemi/<anim>_<n>.png  +  TELA / ANCORA impressos no fim.
##
## Retoques manuais: quadros em ferramentas/retoques/ têm prioridade. Se um quadro de assets/
## foi editado à mão depois da última geração, ele é copiado para retoques/ automaticamente
## antes de ser substituído — editar direto em assets/ não perde o trabalho.

const ORIGINAIS := "res://ferramentas/originais/"
const DESTINO := "res://assets/characters/akemi/"
## Quadros corrigidos à mão. Um PNG aqui (mesmo nome e tamanho do quadro) SEMPRE substitui o gerado.
const RETOQUES := "res://ferramentas/retoques/"
## MD5 de cada PNG gerado, para perceber quando alguém editou um quadro direto em assets/.
const REGISTRO := "res://ferramentas/retoques/_gerados.json"
const MARGEM := 4

## Escala dos sheets pequenos (192x224): a guarda fica ~202 px, ~8% mais baixa que o idle em pé
## (proporção medida na guarda HD, que está na mesma família de escala do idle/walk).
const ESCALA_COMBATE := 1.30
## Altura do cinto acima do chão, em pé na guarda (célula 192x224): 208 - 142.
const QUADRIL_COMBATE := 66.0

const SHEETS := [
	{"nome": "idle", "arquivo": "akemi_idle_sheet.webp", "colunas": 4, "linhas": 2,
		"escala": {"altura": 220.0}, "ancora": "pes"},
	{"nome": "walk", "arquivo": "akemi_walk_ciclo.png", "colunas": 8, "linhas": 1,  # montado por montar_walk_akemi.gd
		"escala": {"altura": 220.0}, "ancora": "pes"},
	# Na corrida um pé invade a célula vizinha: separa por pedaços conectados, não pela grade.
	{"nome": "run", "arquivo": "akemi_run.webp", "colunas": 8, "linhas": 1,
		"escala": {"fixa": 0.672}, "ancora": "celula", "ref": Vector2(140 + 125, 516), "componentes": true},  # +125 = margem da célula alargada
	{"nome": "combat_idle", "arquivo": "akemi_combat_idle.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208)},
	{"nome": "karate_punch", "arquivo": "akemi_karate_punch.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208)},
	# Soco de esquerda (sheet HD 2000x667 em linha, fundo branco); alterna com o karate_punch.
	{"nome": "karate_jab", "arquivo": "akemi_karate_jab_celulas.png", "colunas": 8, "linhas": 1,  # montado por montar_golpes_akemi.gd
		"escala": {"altura": 202.0}, "ancora": "pes"},
	# Chute de esquerda (sheet HD 5x2, 10 poses); alterna com o karate_kick.
	{"nome": "karate_kick_left", "arquivo": "akemi_karate_kick_esquerdo_celulas.png", "colunas": 10, "linhas": 1,  # montado por montar_golpes_akemi.gd
		"escala": {"altura": 202.0}, "ancora": "pes"},
	# Bloqueio (sheet HD 4x2, transparente): 0..3 levanta a guarda, 4..5 segura, 6..7 abaixa.
	{"nome": "block", "arquivo": "akemi_block.png", "colunas": 4, "linhas": 2,
		"escala": {"altura": 202.0}, "ancora": "pes"},
	# Agarrar (sheet HD 4x2, transparente): 0..3 estica os braços, 4..5 segura, 6..7 volta à guarda.
	{"nome": "grab", "arquivo": "akemi_grab.png", "colunas": 4, "linhas": 2,
		"escala": {"altura": 202.0}, "ancora": "pes"},
	# Arremesso (sheet HD 4x2): puxa, gira e joga o oponente no chão (impacto no 5).
	{"nome": "throw", "arquivo": "akemi_throw.png", "colunas": 4, "linhas": 2,
		"escala": {"altura": 202.0}, "ancora": "pes"},
	{"nome": "karate_kick", "arquivo": "akemi_karate_kick.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208)},
	# Pulo: 0 = agachar (chão), 1..5 = no ar, 6..7 = aterrissagem (chão).
	{"nome": "jump", "arquivo": "akemi_jump.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208),
		"aereos": [1, 2, 3, 4, 5]},
	{"nome": "flying_punch", "arquivo": "akemi_flying_punch.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208),
		"aereos": [1, 2, 3, 4, 5]},
	{"nome": "flying_kick", "arquivo": "akemi_flying_kick.png", "colunas": 8, "linhas": 1,
		"escala": {"fixa": ESCALA_COMBATE}, "ancora": "celula", "ref": Vector2(96, 208),
		"aereos": [1, 2, 3, 4, 5]},
]


func _initialize() -> void:
	var todos := []
	for sheet in SHEETS:
		var quadros := _extrair_quadros(sheet)
		var escala := 1.0
		if sheet.escala.has("fixa"):
			escala = sheet.escala.fixa
		else:
			var alturas := []
			for q in quadros:
				alturas.append(q.altura)
			alturas.sort()
			escala = sheet.escala.altura / float(alturas[alturas.size() / 2])
		print("%s: %d quadros, escala %.3f" % [sheet.nome, quadros.size(), escala])
		for i in quadros.size():
			var q: Dictionary = quadros[i]
			q["ancora"] = _ancora(sheet, i, q)
			var r := _reduzir(q, escala)
			r["nome"] = sheet.nome
			r["indice"] = i
			todos.append(r)

	# Tela comum: simétrica na horizontal (espelhamento), com espaço acima e abaixo da âncora.
	var meia := 0
	var acima := 0
	var abaixo := 0
	for q in todos:
		var img: Image = q.img
		var a: Vector2i = q.ancora
		meia = maxi(meia, maxi(a.x, img.get_width() - a.x))
		acima = maxi(acima, a.y)
		abaixo = maxi(abaixo, img.get_height() - a.y)
	var tela := Vector2i(meia * 2 + MARGEM * 2, acima + abaixo + MARGEM * 2)
	tela.y += tela.y % 2  # altura par: o offset do Sprite fica em pixel inteiro
	var ancora_tela := Vector2i(tela.x / 2, acima + MARGEM)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RETOQUES))
	var registro := _ler_registro()
	var protegidos := []
	for q in todos:
		var arquivo := "%s_%d.png" % [q.nome, q.indice]
		var destino: String = DESTINO + arquivo
		var retoque: String = RETOQUES + arquivo
		# Quadro editado à mão no jogo (difere do que o processador gerou da última vez):
		# guarda uma cópia em retoques/ antes de qualquer coisa.
		if FileAccess.file_exists(destino) and registro.has(arquivo) \
				and FileAccess.get_md5(destino) != registro[arquivo] and not FileAccess.file_exists(retoque):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(destino), ProjectSettings.globalize_path(retoque))
		# Retoque manual tem prioridade sobre o gerado.
		if FileAccess.file_exists(retoque):
			var r := Image.load_from_file(ProjectSettings.globalize_path(retoque))
			if r.get_size() == tela:
				r.save_png(destino)
				protegidos.append(arquivo)
				registro.erase(arquivo)
				continue
			push_warning("Retoque %s ignorado: tamanho %s, esperado %s" % [arquivo, r.get_size(), tela])
		var saida := Image.create_empty(tela.x, tela.y, false, Image.FORMAT_RGBA8)
		var img: Image = q.img
		saida.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), ancora_tela - (q.ancora as Vector2i))
		saida.save_png(destino)
		registro[arquivo] = FileAccess.get_md5(destino)
	_gravar_registro(registro)
	if not protegidos.is_empty():
		print("RETOQUES preservados (", protegidos.size(), "): ", ", ".join(protegidos))
	print("TELA ", tela.x, "x", tela.y, " ANCORA ", ancora_tela,
		"  -> offset do Sprite = (0, ", tela.y / 2.0 - ancora_tela.y, ")")
	quit()


## Registro (nome -> MD5) dos PNGs que o processador gerou; serve para detectar edição manual.
func _ler_registro() -> Dictionary:
	if not FileAccess.file_exists(REGISTRO):
		return {}
	var dados = JSON.parse_string(FileAccess.get_file_as_string(REGISTRO))
	return dados if dados is Dictionary else {}


func _gravar_registro(registro: Dictionary) -> void:
	var f := FileAccess.open(REGISTRO, FileAccess.WRITE)
	f.store_string(JSON.stringify(registro, "\t", true))


## Âncora no espaço do recorte (bbox) do quadro, em pixels da imagem original.
func _ancora(sheet: Dictionary, i: int, q: Dictionary) -> Vector2:
	var origem: Vector2 = q.origem
	match sheet.ancora:
		"pes":
			return q.ancora_pes
		_:
			var ref: Vector2 = sheet.ref
			var y := ref.y
			if sheet.get("aereos", []).has(i) and q.cinto.y >= 0.0:
				y = q.cinto.y + QUADRIL_COMBATE
			return Vector2(ref.x, y) - origem


func _extrair_quadros(sheet: Dictionary) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGINAIS + sheet.arquivo))
	img.convert(Image.FORMAT_RGBA8)
	if sheet.get("componentes", false):
		img = _separar_por_componentes(img, sheet.colunas)
	var cw := img.get_width() / float(sheet.colunas)
	var ch := img.get_height() / float(sheet.linhas)
	var grade_com_borda: bool = sheet.ancora == "pes"  # sheets antigos têm linhas de grade
	var recuo := 3 if grade_com_borda else 0
	var lista := []
	for l in sheet.linhas:
		for c in sheet.colunas:
			var r := Rect2i(int(c * cw) + recuo, int(l * ch) + recuo, int(cw) - recuo * 2, int(ch) - recuo * 2)
			var q := _limpar(img.get_region(r))
			# origem do recorte em coordenadas da célula (sem o recuo)
			q.origem += Vector2(recuo, recuo)
			q.cinto += Vector2(recuo, recuo) if q.cinto.y >= 0.0 else Vector2.ZERO
			lista.append(q)
	return lista


## Sheet de 1 linha cujos desenhos invadem a célula vizinha: cada pedaço opaco vai para a
## célula onde fica o seu centro. Devolve um sheet novo com células mais largas (sem cortes).
func _separar_por_componentes(img: Image, colunas: int) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var cw := w / float(colunas)
	var pad := int(cw * 0.5)
	var nova_cw := int(cw) + pad * 2
	var saida := Image.create_empty(nova_cw * colunas, h, false, Image.FORMAT_RGBA8)
	var d := img.get_data()
	var rot := PackedInt32Array()
	rot.resize(w * h)
	var atual := 0
	for s in w * h:
		if d[s * 4 + 3] < 128 or rot[s] != 0:
			continue
		atual += 1
		var comp := PackedInt32Array([s])
		rot[s] = atual
		var j := 0
		var soma_x := 0.0
		while j < comp.size():
			var p := comp[j]
			j += 1
			var x := p % w
			soma_x += x
			var viz := []
			if x > 0: viz.append(p - 1)
			if x < w - 1: viz.append(p + 1)
			if p >= w: viz.append(p - w)
			if p < w * h - w: viz.append(p + w)
			for v in viz:
				if d[v * 4 + 3] >= 128 and rot[v] == 0:
					rot[v] = atual
					comp.append(v)
		var celula := clampi(int((soma_x / comp.size()) / cw), 0, colunas - 1)
		var desloc := celula * nova_cw + pad - int(celula * cw)
		for p in comp:
			var x := p % w + desloc
			if x >= celula * nova_cw and x < (celula + 1) * nova_cw:
				saida.set_pixel(x, p / w, img.get_pixel(p % w, p / w))
	return saida


## Remove o fundo. Devolve {img (recortada), altura, origem, ancora_pes, cinto} — origem e cinto na célula.
func _limpar(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var dados := img.get_data()
	var n := w * h
	var fundo := PackedByteArray()
	fundo.resize(n)

	var candidato := PackedByteArray()
	candidato.resize(n)
	for i in n:
		var r := dados[i * 4]
		var g := dados[i * 4 + 1]
		var b := dados[i * 4 + 2]
		var a := dados[i * 4 + 3]
		var mx := maxi(r, maxi(g, b))
		var mn := mini(r, mini(g, b))
		if a < 128 or (mn >= 212 and mx - mn <= 14):
			candidato[i] = 1

	# Flood fill a partir da borda da célula.
	var fila := PackedInt32Array()
	for x in w:
		fila.append(x)
		fila.append((h - 1) * w + x)
	for y in h:
		fila.append(y * w)
		fila.append(y * w + w - 1)
	var k := 0
	while k < fila.size():
		var p := fila[k]
		k += 1
		if fundo[p] == 1 or candidato[p] == 0:
			continue
		fundo[p] = 1
		var x := p % w
		var y := p / w
		if x > 0: fila.append(p - 1)
		if x < w - 1: fila.append(p + 1)
		if y > 0: fila.append(p - w)
		if y < h - 1: fila.append(p + w)

	# Buracos internos quase brancos (entre braço e corpo, no cabelo) ou transparentes.
	var visto := PackedByteArray()
	visto.resize(n)
	for s in n:
		if candidato[s] == 0 or fundo[s] == 1 or visto[s] == 1:
			continue
		var reg := PackedInt32Array([s])
		visto[s] = 1
		var j := 0
		var soma_min := 0
		var transp := 0
		while j < reg.size():
			var p := reg[j]
			j += 1
			soma_min += mini(dados[p * 4], mini(dados[p * 4 + 1], dados[p * 4 + 2]))
			if dados[p * 4 + 3] < 128:
				transp += 1
			var x := p % w
			var viz := []
			if x > 0: viz.append(p - 1)
			if x < w - 1: viz.append(p + 1)
			if p >= w: viz.append(p - w)
			if p < n - w: viz.append(p + w)
			for v in viz:
				if candidato[v] == 1 and fundo[v] == 0 and visto[v] == 0:
					visto[v] = 1
					reg.append(v)
		var quase_branco := reg.size() >= 12 and soma_min / float(reg.size()) >= 232.0
		# Furinhos claros cercados de escuro (fundo aparecendo entre fios de cabelo).
		var furo_no_escuro := soma_min / float(reg.size()) >= 200.0 and _vizinhanca_escura(dados, reg, w, h, fundo)
		if quase_branco or furo_no_escuro or transp * 2 >= reg.size():
			for p in reg:
				fundo[p] = 1

	# Franja clara (antisserrilhado com o fundo branco) colada ao fundo: 3 passes.
	for _passo in 3:
		var novos := PackedInt32Array()
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var p := y * w + x
				if fundo[p] == 1:
					continue
				if fundo[p - 1] + fundo[p + 1] + fundo[p - w] + fundo[p + w] == 0:
					continue
				var r := dados[p * 4]
				var g := dados[p * 4 + 1]
				var b := dados[p * 4 + 2]
				var mx := maxi(r, maxi(g, b))
				var mn := mini(r, mini(g, b))
				if dados[p * 4 + 3] < 200 or (mn >= 190 and mx - mn <= 22) or _mais_claro_que_vizinhos(dados, p, w, fundo, 45.0):
					novos.append(p)
		for p in novos:
			fundo[p] = 1

	# Pontinhos soltos: componentes opacos pequenos (proporcional ao tamanho da célula).
	var minimo := maxi(8, int(n / 2000.0))
	var rotulo := PackedInt32Array()
	rotulo.resize(n)
	var atual := 0
	for s in n:
		if fundo[s] == 1 or rotulo[s] != 0:
			continue
		atual += 1
		var comp := PackedInt32Array([s])
		rotulo[s] = atual
		var j := 0
		while j < comp.size():
			var p := comp[j]
			j += 1
			var x := p % w
			var vizinhos := []
			if x > 0: vizinhos.append(p - 1)
			if x < w - 1: vizinhos.append(p + 1)
			if p >= w: vizinhos.append(p - w)
			if p < n - w: vizinhos.append(p + w)
			for v in vizinhos:
				if fundo[v] == 0 and rotulo[v] == 0:
					rotulo[v] = atual
					comp.append(v)
		if comp.size() < minimo:
			for p in comp:
				fundo[p] = 1

	# Alfa binário + caixa.
	var x0 := w
	var y0 := h
	var x1 := -1
	var y1 := -1
	for i in n:
		if fundo[i] == 1:
			dados[i * 4] = 0
			dados[i * 4 + 1] = 0
			dados[i * 4 + 2] = 0
			dados[i * 4 + 3] = 0
		else:
			dados[i * 4 + 3] = 255
			var x := i % w
			var y := i / w
			x0 = mini(x0, x); x1 = maxi(x1, x)
			y0 = mini(y0, y); y1 = maxi(y1, y)

	# Cinto (faixa preta): centróide dos pixels quase pretos abaixo do 1/4 superior.
	var cx := 0.0
	var cy := 0.0
	var cn := 0
	var lim := y0 + int((y1 - y0) * 0.25)
	for y in range(lim, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := y * w + x
			if fundo[p] == 1:
				continue
			var r := dados[p * 4]
			var g := dados[p * 4 + 1]
			var b := dados[p * 4 + 2]
			var mx := maxi(r, maxi(g, b))
			var mn := mini(r, mini(g, b))
			if mx < 70 and mx - mn < 21:
				cx += x; cy += y; cn += 1
	var cinto := Vector2(cx / cn, cy / cn) if cn >= 20 else Vector2(-1, -1)

	var limpa := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, dados)
	var caixa := Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)
	var recorte := limpa.get_region(caixa)

	# Âncora "pes": x = centro do tronco (30%-55% da altura), y = base.
	var rd := recorte.get_data()
	var rw := recorte.get_width()
	var rh := recorte.get_height()
	var soma := 0.0
	var cont := 0
	for y in range(int(rh * 0.30), int(rh * 0.55)):
		for x in rw:
			if rd[(y * rw + x) * 4 + 3] > 0:
				soma += x
				cont += 1
	return {
		"img": recorte,
		"altura": rh,
		"origem": Vector2(x0, y0),
		"ancora_pes": Vector2(soma / maxf(cont, 1), rh),
		"cinto": cinto,
	}


func _lum(d: PackedByteArray, p: int) -> float:
	return 0.299 * d[p * 4] + 0.587 * d[p * 4 + 1] + 0.114 * d[p * 4 + 2]


## Pixel claro (borda) bem mais claro que a média dos vizinhos opacos: resto de fundo branco.
## Borda do quimono tem vizinhos também claros, então é preservada.
func _mais_claro_que_vizinhos(d: PackedByteArray, p: int, w: int, fundo: PackedByteArray, margem: float) -> bool:
	var l := _lum(d, p)
	if l < 150.0:
		return false
	var soma := 0.0
	var n := 0
	for o in [-w - 1, -w, -w + 1, -1, 1, w - 1, w, w + 1]:
		var q: int = p + o
		if q < 0 or q >= fundo.size() or fundo[q] == 1:
			continue
		soma += _lum(d, q)
		n += 1
	return n >= 2 and l - soma / n > margem


## Média da borda externa de uma região é escura (cabelo, contorno)?
func _vizinhanca_escura(d: PackedByteArray, reg: PackedInt32Array, w: int, h: int, fundo: PackedByteArray) -> bool:
	var dentro := {}
	for p in reg:
		dentro[p] = true
	var soma := 0.0
	var n := 0
	for p in reg:
		var x := p % w
		for q in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w, p + w]:
			if q < 0 or q >= w * h or dentro.has(q) or fundo[q] == 1 or d[q * 4 + 3] < 128:
				continue
			soma += _lum(d, q)
			n += 1
	return n > 0 and soma / n < 110.0


## Escala com alfa pré-multiplicado (sem halo) e alfa binário. Âncora vem no espaço do recorte.
func _reduzir(q: Dictionary, escala: float) -> Dictionary:
	var img: Image = (q.img as Image).duplicate()
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	for i in w * h:
		var a := d[i * 4 + 3] / 255.0
		d[i * 4] = int(d[i * 4] * a)
		d[i * 4 + 1] = int(d[i * 4 + 1] * a)
		d[i * 4 + 2] = int(d[i * 4 + 2] * a)
	img = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)
	var nw := maxi(1, roundi(w * escala))
	var nh := maxi(1, roundi(h * escala))
	# Bilinear também na ampliação: o cúbico cria "anel" claro nas bordas.
	var modo := Image.INTERPOLATE_BILINEAR if escala > 0.5 else Image.INTERPOLATE_TRILINEAR
	img.resize(nw, nh, modo)
	d = img.get_data()
	for i in nw * nh:
		var a := d[i * 4 + 3]
		if a >= 128:
			var f := 255.0 / a
			d[i * 4] = mini(255, int(d[i * 4] * f))
			d[i * 4 + 1] = mini(255, int(d[i * 4 + 1] * f))
			d[i * 4 + 2] = mini(255, int(d[i * 4 + 2] * f))
			d[i * 4 + 3] = 255
		else:
			d[i * 4] = 0; d[i * 4 + 1] = 0; d[i * 4 + 2] = 0; d[i * 4 + 3] = 0
	# Limpeza final da borda já no tamanho do jogo (2 passes).
	for _passo in 2:
		var vazio := PackedByteArray()
		vazio.resize(nw * nh)
		for i in nw * nh:
			vazio[i] = 1 if d[i * 4 + 3] == 0 else 0
		var tirar := PackedInt32Array()
		for y in range(1, nh - 1):
			for x in range(1, nw - 1):
				var p := y * nw + x
				if vazio[p] == 1 or vazio[p - 1] + vazio[p + 1] + vazio[p - nw] + vazio[p + nw] == 0:
					continue
				var mx := maxi(d[p * 4], maxi(d[p * 4 + 1], d[p * 4 + 2]))
				var mn := mini(d[p * 4], mini(d[p * 4 + 1], d[p * 4 + 2]))
				if (mn >= 205 and mx - mn <= 24) or _mais_claro_que_vizinhos(d, p, nw, vazio, 40.0):
					tirar.append(p)
		for p in tirar:
			d[p * 4] = 0; d[p * 4 + 1] = 0; d[p * 4 + 2] = 0; d[p * 4 + 3] = 0
	img = Image.create_from_data(nw, nh, false, Image.FORMAT_RGBA8, d)
	var anc: Vector2 = q.ancora
	return {"img": img, "ancora": Vector2i(roundi(anc.x * escala), roundi(anc.y * escala))}
