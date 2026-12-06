extends SceneTree
## Recorta as provocações (taunt, tecla Y) da Akemi e do Davi e acrescenta as animações
## taunt_0 (fileira de cima do sheet) e taunt_1 (fileira de baixo) no .tres de cada um.
## Ao provocar, o Lutador sorteia uma das duas.
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_taunts.gd"
##   Godot_console.exe --headless --path . --import      (importa os PNGs novos)
##
## Os sheets (ferramentas/originais/akemi_taunt.webp e davi/davi_taunt.webp) têm FUNDO PRETO
## opaco: o fundo é apagado por preenchimento a partir das bordas (só o preto ligado à borda
## some, o contorno escuro do desenho fica). Depois, como em processar_davi_reacoes.gd:
## pedaços por célula, âncora = centro da célula e chão da fileira, escala pela altura do
## quadro de referência, e uma tela própria com os pés PES_ABAIXO_DO_CENTRO abaixo do centro.

const MARGEM := 6
const LIMIAR_ALFA := 0.5
## Fundo: pixel com todos os canais abaixo disto, ligado à borda da imagem, vira transparente.
const LIMIAR_FUNDO := 0.075
const PREFIXO_ID := "tt_"

const LUTADORES := [
	{
		"nome": "akemi",
		"sheet": "res://ferramentas/originais/akemi_taunt.webp",
		"destino": "res://assets/characters/akemi/",
		"frames": "res://assets/characters/akemi/akemi_frames.tres",
		"guarda": "res://assets/characters/akemi/combat_idle_0.png",
		"pes": 110,
		"colunas": 4, "fileiras": 2,
		# Quadro 0 está em guarda: fica com a altura da guarda do jogo.
		"ref": 0, "altura_ref": 202.0,
		"franja_vermelha": false,
		# fileira de cima: guarda > mão na cintura > palma para cima > chama com a mão (2x)
		# fileira de baixo: inclina e chama > sorriso > chama > volta à guarda
		"animacoes": [
			["taunt_0", [0, 1, 2, 3, 2, 3, 3, 0], 8.0],
			["taunt_1", [4, 5, 4, 5, 6, 6, 7], 8.0],
		],
	},
	{
		"nome": "davi",
		"sheet": "res://ferramentas/originais/davi/davi_taunt.webp",
		"destino": "res://assets/characters/davi/",
		"frames": "res://assets/characters/davi/davi_frames.tres",
		"guarda": "res://assets/characters/davi/combat_idle_0.png",
		"pes": 115,
		"colunas": 5, "fileiras": 2,
		# Quadro 0 em pé (mãos na cintura): um pouco mais alto que a guarda (232).
		"ref": 0, "altura_ref": 236.0,
		"franja_vermelha": true,
		# fileira de cima: mãos na cintura > abre os braços > "vem" > aponta e ri
		# fileira de baixo: mão no peito > dispensa com a mão > se inclina rindo > braços cruzados > dá de ombros
		"animacoes": [
			["taunt_0", [0, 1, 2, 2, 3, 4, 4, 0], 8.0],
			["taunt_1", [5, 6, 6, 7, 8, 8, 9], 8.0],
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

	var img := Image.load_from_file(ProjectSettings.globalize_path(l.sheet))
	img.convert(Image.FORMAT_RGBA8)
	_apagar_fundo(img)
	if l.franja_vermelha:
		_tirar_franja_vermelha(img)
	var n: int = l.colunas * l.fileiras
	var q := _extrair(img, l.colunas, l.fileiras)
	if q.size() != n:
		push_error("%s: esperava %d quadros, achei %d" % [l.nome, n, q.size()])
		return false
	var ref: Dictionary = q[l.ref]
	var e: float = l.altura_ref / float(ref.img.get_height())
	# Cada fileira alinhada pelo seu primeiro quadro (o desenho pode estar deslocado na célula).
	for f in l.fileiras:
		var primeiro: Dictionary = q[f * l.colunas]
		var d: float = primeiro.cx - primeiro.ancora.x - desloc_guarda / e
		for c in l.colunas:
			q[f * l.colunas + c].ancora.x += d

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
	print("%s: escala %.4f, tela %s, pés em %s" % [l.nome, e, tela, pes])
	for i in q.size():
		_na_tela(q[i], e, tela, pes).save_png(ProjectSettings.globalize_path(l.destino + "taunt_%d.png" % i))
	_gravar_frames(l)
	return true


## Fundo preto ligado à borda → transparente (preenchimento a partir das bordas).
func _apagar_fundo(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var visto := PackedByteArray()
	visto.resize(w * h)
	var pilha := PackedInt32Array()
	for x in w:
		pilha.append(x)
		pilha.append((h - 1) * w + x)
	for y in h:
		pilha.append(y * w)
		pilha.append(y * w + w - 1)
	while not pilha.is_empty():
		var p := pilha[pilha.size() - 1]
		pilha.remove_at(pilha.size() - 1)
		if visto[p]:
			continue
		visto[p] = 1
		var x := p % w
		var y := p / w
		var c := img.get_pixel(x, y)
		if maxf(c.r, maxf(c.g, c.b)) > LIMIAR_FUNDO:
			continue
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		if x > 0: pilha.append(p - 1)
		if x < w - 1: pilha.append(p + 1)
		if y > 0: pilha.append(p - w)
		if y < h - 1: pilha.append(p + w)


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
func _extrair(img: Image, colunas: int, fileiras: int) -> Array:
	var w := img.get_width()
	var h := img.get_height()
	var n := colunas * fileiras
	var cw := float(w) / colunas
	var ch := float(h) / fileiras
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
			var col := clampi(int(c.sx / c.n / cw), 0, colunas - 1)
			var fil := clampi(int(c.sy / c.n / ch), 0, fileiras - 1)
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
		quadros.append({"img": q, "cx": cx, "ancora": Vector2((i % colunas + 0.5) * cw - r.position.x, chao_fil[i / colunas] - r.position.y)})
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


## Acrescenta (ou refaz) taunt_0 / taunt_1 no .tres, sem tocar no resto.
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
		for i: int in a[1]:
			var id := "%staunt_%d" % [PREFIXO_ID, i]
			if not feitos.has(id):
				feitos[id] = true
				ext += '[ext_resource type="Texture2D" path="%staunt_%d.png" id="%s"]\n' % [l.destino, i, id]
			quadros.append('{\n"duration": 1.0,\n"texture": ExtResource("%s")\n}' % id)
		anims += ', {\n"frames": [%s],\n"loop": false,\n"name": &"%s",\n"speed": %.1f\n}' \
			% [", ".join(quadros), a[0], a[2]]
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
