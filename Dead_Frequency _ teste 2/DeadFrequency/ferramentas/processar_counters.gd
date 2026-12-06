extends SceneTree
## Recorta os counters (parry perfeito + KI) da Akemi e do Davi e acrescenta no .tres:
##   counter_hold  — percebe o golpe e segura o braço/perna (enquanto o jogador escolhe)
##   counter_soco  — golpe único de soco (tecla de soco durante a pegada)
##   counter_chute — golpe único de chute (tecla de chute durante a pegada)
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_counters.gd"
##   Godot_console.exe --headless --path . --import      (importa os PNGs novos)
##
## Os sheets (ferramentas/originais/*_counter_*.webp) são UMA fileira com FUNDO BRANCO:
## o branco ligado à borda some (preenchimento), furos brancos grandes também, e a franja
## clara do antisserrilhado sai em 2 passes. O resto é igual a processar_taunts.gd: pedaços
## por célula, âncora = centro da célula e chão da fileira, escala pela altura do quadro 0
## (guarda) e tela com os pés PES_ABAIXO_DO_CENTRO abaixo do centro.
##
## Os quadros de impacto (quadros_ativos) de cada golpe estão em resources/ataques/*_counter_*.tres.

const MARGEM := 6
const LIMIAR_ALFA := 0.5
const PREFIXO_ID := "ct_"

const LUTADORES := [
	{
		"nome": "akemi",
		"destino": "res://assets/characters/akemi/",
		"frames": "res://assets/characters/akemi/akemi_frames.tres",
		"guarda": "res://assets/characters/akemi/combat_idle_0.png",
		"pes": 110,
		"franja_vermelha": false,
		"sheets": {
			# guarda > percebe > palma aberta segura > avança > empurra (2) > guarda (2)
			"counter_soco": {"arquivo": "res://ferramentas/originais/akemi_counter_soco.webp", "cortes": [250, 492, 740, 1010, 1249, 1500, 1750], "altura_ref": 202.0},
			# guarda (2) > gira com o joelho > prepara > chute alto (2) > recolhe > desce > guarda
			"counter_chute": {"arquivo": "res://ferramentas/originais/akemi_counter_chute.webp", "cortes": [173, 340, 509, 671, 836, 1007, 1185, 1375, 1528, 1679, 1843], "altura_ref": 202.0},
		},
		"animacoes": [
			["counter_hold", "counter_soco", [1, 2], 16.0],
			["counter_soco", "counter_soco", [3, 4, 5, 5, 6, 7], 18.0],
			["counter_chute", "counter_chute", [2, 3, 4, 5, 6, 7, 7, 8, 9, 10, 11], 22.0],
		],
	},
	{
		"nome": "davi",
		"destino": "res://assets/characters/davi/",
		"frames": "res://assets/characters/davi/davi_frames.tres",
		"guarda": "res://assets/characters/davi/combat_idle_0.png",
		"pes": 115,
		"franja_vermelha": true,
		"sheets": {
			# guarda > percebe > pega o braço > segura (2) > gira (3) > soco com brilho > volta (4)
			"counter_soco": {"arquivo": "res://ferramentas/originais/davi/davi_counter_soco.webp", "cortes": [140, 276, 428, 570, 720, 866, 1018, 1209, 1431, 1583, 1730, 1865], "altura_ref": 232.0},
			# guarda > percebe > pega a perna > segura (2) > gira (2) > joelho > chute com brilho > volta (4)
			"counter_chute": {"arquivo": "res://ferramentas/originais/davi/davi_counter_chute.webp", "cortes": [141, 279, 432, 593, 722, 870, 1035, 1206, 1465, 1612, 1735, 1861], "altura_ref": 232.0},
		},
		"animacoes": [
			["counter_hold", "counter_soco", [1, 2, 3, 4], 18.0],
			["counter_soco", "counter_soco", [5, 6, 7, 8, 8, 9, 10, 11, 12], 20.0],
			["counter_chute", "counter_chute", [5, 6, 7, 8, 8, 9, 10, 11, 12], 20.0],
		],
	},
]


func _initialize() -> void:
	for l: Dictionary in LUTADORES:
		if not _processar(l):
			quit(1)
			return
	print("ok")
	quit()


func _processar(l: Dictionary) -> bool:
	var guarda := Image.load_from_file(ProjectSettings.globalize_path(l.guarda))
	guarda.convert(Image.FORMAT_RGBA8)
	var desloc_guarda: float = _medir(guarda).cx - guarda.get_width() / 2.0
	for nome: String in l.sheets:
		var s: Dictionary = l.sheets[nome]
		var img := Image.load_from_file(ProjectSettings.globalize_path(s.arquivo))
		img.convert(Image.FORMAT_RGBA8)
		_apagar_fundo_branco(img)
		if l.franja_vermelha:
			_tirar_franja_vermelha(img)
		var cortes: Array = s.cortes
		var colunas := cortes.size() + 1
		# Linha transparente em cada corte: o que encosta no quadro vizinho (rastro do golpe) se separa.
		for x: int in cortes:
			for y in img.get_height():
				img.set_pixel(x, y, Color(0, 0, 0, 0))
		var q := _extrair(img, cortes)
		if q.size() != colunas:
			push_error("%s/%s: esperava %d quadros, achei %d" % [l.nome, nome, colunas, q.size()])
			return false
		var e: float = s.altura_ref / float(q[0].img.get_height())
		var d: float = q[0].cx - q[0].ancora.x - desloc_guarda / e
		for f: Dictionary in q:
			f.ancora.x += d
		var meia := 0.0
		var acima := 0.0
		for f: Dictionary in q:
			meia = maxf(meia, maxf(f.ancora.x, f.img.get_width() - f.ancora.x) * e)
			acima = maxf(acima, f.ancora.y * e)
		var pes_c: int = l.pes
		var meia_i := int(ceil(meia)) + MARGEM
		var acima_i := maxi(int(ceil(acima)) + MARGEM, 2 * pes_c + MARGEM)
		var abaixo_i := acima_i - 2 * pes_c
		var tela := Vector2i(meia_i * 2, acima_i + abaixo_i)
		var pes := Vector2(meia_i, acima_i)
		print("%s/%s: escala %.4f, tela %s, pés em %s" % [l.nome, nome, e, tela, pes])
		for i in q.size():
			_na_tela(q[i], e, tela, pes).save_png(ProjectSettings.globalize_path(l.destino + "%s_%d.png" % [nome, i]))
	_gravar_frames(l)
	return true


## Fundo branco → transparente: branco/cinza claro ligado à borda, furos brancos grandes
## (entre braço e corpo) e 3 passes na franja clara colada ao fundo.
func _apagar_fundo_branco(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var n := w * h
	var dados := img.get_data()
	var cand := PackedByteArray()
	cand.resize(n)
	for i in n:
		var r := dados[i * 4]
		var g := dados[i * 4 + 1]
		var b := dados[i * 4 + 2]
		var mx := maxi(r, maxi(g, b))
		var mn := mini(r, mini(g, b))
		if dados[i * 4 + 3] < 128 or (mn >= 214 and mx - mn <= 16):
			cand[i] = 1
	var fundo := PackedByteArray()
	fundo.resize(n)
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
		if fundo[p] == 1 or cand[p] == 0:
			continue
		fundo[p] = 1
		var x := p % w
		if x > 0: fila.append(p - 1)
		if x < w - 1: fila.append(p + 1)
		if p >= w: fila.append(p - w)
		if p < n - w: fila.append(p + w)
	# Furos quase brancos de bom tamanho (entre o braço e o corpo).
	var visto := PackedByteArray()
	visto.resize(n)
	for s in n:
		if cand[s] == 0 or fundo[s] == 1 or visto[s] == 1:
			continue
		var reg := PackedInt32Array([s])
		visto[s] = 1
		var j := 0
		var soma := 0
		while j < reg.size():
			var p := reg[j]
			j += 1
			soma += mini(dados[p * 4], mini(dados[p * 4 + 1], dados[p * 4 + 2]))
			var x := p % w
			for v in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w, p + w]:
				if v >= 0 and v < n and cand[v] == 1 and fundo[v] == 0 and visto[v] == 0:
					visto[v] = 1
					reg.append(v)
		if reg.size() >= 30 and soma / float(reg.size()) >= 238.0:
			for p in reg:
				fundo[p] = 1
	for _passo in 3:
		var novos := PackedInt32Array()
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var p := y * w + x
				if fundo[p] == 1 or fundo[p - 1] + fundo[p + 1] + fundo[p - w] + fundo[p + w] == 0:
					continue
				var mx := maxi(dados[p * 4], maxi(dados[p * 4 + 1], dados[p * 4 + 2]))
				var mn := mini(dados[p * 4], mini(dados[p * 4 + 1], dados[p * 4 + 2]))
				if mn >= 185 and mx - mn <= 28:
					novos.append(p)
		for p in novos:
			fundo[p] = 1
	for i in n:
		if fundo[i] == 1:
			dados[i * 4 + 3] = 0
	img.set_data(w, h, false, Image.FORMAT_RGBA8, dados)


func _medir(img: Image) -> Dictionary:
	var y0 := img.get_height()
	var y1 := 0
	var sx := 0.0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > LIMIAR_ALFA:
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
				sx += x
				n += 1
	return {"altura": float(y1 - y0 + 1), "cx": sx / maxf(n, 1)}


## Pedaços (componentes) por célula do sheet. Igual a processar_davi_reacoes.gd.
## Pedaços por quadro. Os quadros não têm espaçamento igual: `cortes` são os x que separam
## um quadro do próximo (cada pedaço vai para o quadro do seu centro); a âncora x é o meio
## do intervalo e a y é o chão (o pé mais baixo do sheet).
func _extrair(img: Image, cortes: Array) -> Array:
	var colunas := cortes.size() + 1
	var fileiras := 1
	var limites: Array = [0.0] + cortes + [float(img.get_width())]
	var w := img.get_width()
	var h := img.get_height()
	var n := colunas * fileiras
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
		var c := {"n": 0, "sx": 0.0, "sy": 0.0}
		rotulo[inicio] = id
		pilha.append(inicio)
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			c.n += 1
			c.sx += x
			c.sy += p / w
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
	for c: Dictionary in comps:
		if c.n < 20:
			cel_de.append(-1)
		else:
			var col := cortes.bsearch(c.sx / c.n)
			var fil := 0
			cel_de.append(fil * colunas + col)
	var caixas: Array = []
	var somas: Array = []
	for i in n:
		caixas.append(Rect2i())
		somas.append([0.0, 0])
	for p in w * h:
		var id := rotulo[p]
		if id < 0 or cel_de[id] < 0:
			continue
		var cel := cel_de[id]
		var pt := Rect2i(p % w, p / w, 1, 1)
		caixas[cel] = pt if (caixas[cel] as Rect2i).size == Vector2i.ZERO else (caixas[cel] as Rect2i).merge(pt)
		somas[cel][0] += p % w
		somas[cel][1] += 1
	var chao_fil := PackedInt32Array()
	chao_fil.resize(fileiras)
	for i in n:
		chao_fil[i / colunas] = maxi(chao_fil[i / colunas], (caixas[i] as Rect2i).end.y)
	var quadros: Array = []
	for i in n:
		var r: Rect2i = caixas[i]
		if r.size == Vector2i.ZERO:
			continue
		var q := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
		for y in r.size.y:
			for x in r.size.x:
				var p := (r.position.y + y) * w + r.position.x + x
				var id := rotulo[p]
				if id >= 0 and cel_de[id] == i:
					q.set_pixel(x, y, img.get_pixel(r.position.x + x, r.position.y + y))
		var cx: float = somas[i][0] / maxf(somas[i][1], 1) - r.position.x
		quadros.append({"img": q, "cx": cx, "ancora": Vector2((limites[i] + limites[i + 1]) / 2.0 - r.position.x, chao_fil[i / colunas] - r.position.y)})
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


## Acrescenta (ou refaz) counter_hold / counter_soco / counter_chute no .tres, sem tocar no resto.
func _gravar_frames(l: Dictionary) -> void:
	var texto := FileAccess.get_file_as_string(l.frames)
	var re_ext := RegEx.create_from_string('\\[ext_resource [^\\n]*id="' + PREFIXO_ID + '[^"]*"\\]\\n')
	texto = re_ext.sub(texto, "", true)
	for a: Array in l.animacoes:
		var re_anim := RegEx.create_from_string(', \\{\\n"frames": \\[[^\\]]*\\],\\n"loop": (true|false),\\n"name": &"' + a[0] + '",\\n"speed": [0-9.]+\\n\\}')
		texto = re_anim.sub(texto, "", true)
	var ext := ""
	var anims := ""
	var feitos := {}
	for a: Array in l.animacoes:
		var quadros: Array[String] = []
		for i: int in a[2]:
			var id := "%s%s_%d" % [PREFIXO_ID, a[1], i]
			if not feitos.has(id):
				feitos[id] = true
				ext += '[ext_resource type="Texture2D" path="%s%s_%d.png" id="%s"]\n' % [l.destino, a[1], i, id]
			quadros.append('{\n"duration": 1.0,\n"texture": ExtResource("%s")\n}' % id)
		anims += ', {\n"frames": [%s],\n"loop": false,\n"name": &"%s",\n"speed": %.1f\n}' \
			% [", ".join(quadros), a[0], a[3]]
	var i_res := texto.find("\n[resource]")
	texto = texto.substr(0, i_res) + "\n" + ext.strip_edges(false, true) + texto.substr(i_res)
	var i_fim := texto.rfind("}]")
	texto = texto.substr(0, i_fim + 1) + anims + texto.substr(i_fim + 1)
	var f := FileAccess.open(l.frames, FileAccess.WRITE)
	f.store_string(texto)


## Apaga a franja vermelha (brilho) em volta do desenho. Igual a processar_davi_reacoes.gd.
func _tirar_franja_vermelha(img: Image, camadas: int = 8) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for k in camadas:
		var apagar: Array[Vector2i] = []
		for y in h:
			for x in w:
				var c := img.get_pixel(x, y)
				if c.a < 0.5 or not (c.r > 0.4 and c.r > c.g * 2.2 and c.r > c.b * 2.2):
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var v := Vector2i(x, y) + d
					if v.x < 0 or v.y < 0 or v.x >= w or v.y >= h or img.get_pixelv(v).a < 0.5:
						apagar.append(Vector2i(x, y))
						break
		if apagar.is_empty():
			break
		for p in apagar:
			img.set_pixelv(p, Color(0, 0, 0, 0))
