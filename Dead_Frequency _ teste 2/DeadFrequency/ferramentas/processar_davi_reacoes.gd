extends SceneTree
## Recorta as reações e o agarrão do Davi Silva e acrescenta as animações em davi_frames.tres:
## dano no rosto, dano no corpo, queda, levantar cansado, levantar com energia,
## agarrar (estica, segura, solta) e derrubada (arremesso).
##
## Uso (na pasta do projeto) — rodar DEPOIS de processar_davi.gd, que reescreve o .tres:
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_davi_reacoes.gd"
##
## Os sheets (ferramentas/originais/davi/davi_*.png) têm células de 1024 px numa fileira só.
## Os quadros antigos do Davi não são tocados: estes ficam numa tela própria (mais larga,
## porque ele deitado ocupa mais espaço), alinhada com a antiga — com o Sprite centrado e
## offset (0, -115), o ponto dos pés fica 115 px abaixo do centro em qualquer uma das duas.
##
## Por quadro: os pedaços cujo centro cai na célula. Âncora = centro da célula e chão da
## fileira (preserva o movimento desenhado), deslocada para que a guarda de cada sheet fique
## no mesmo lugar da guarda do jogo (combat_idle_0.png). Escala: a guarda de cada sheet fica
## com a altura da guarda do jogo.

const ORIGINAIS := "res://ferramentas/originais/davi/"
const DESTINO := "res://assets/characters/davi/"
const FRAMES_TRES := "res://assets/characters/davi/davi_frames.tres"
const GUARDA_JOGO := "res://assets/characters/davi/combat_idle_0.png"
const PES_ABAIXO_DO_CENTRO := 115
const MARGEM := 6
const LIMIAR_ALFA := 0.5
## Os sheets são enormes (1024 px por célula): reduz antes de separar (mais rápido).
const PRE_REDUCAO := 0.5
const PREFIXO_ID := "rx_"

## quadros = células; ref = quadro em guarda (escala e alinhamento).
const SHEETS := [
	{"nome": "hurt_head", "arquivo": "davi_dano_rosto.png", "quadros": 10, "ref": 0},
	{"nome": "hurt_body", "arquivo": "davi_dano_corpo.png", "quadros": 10, "ref": 0},
	{"nome": "fall", "arquivo": "davi_caindo.png", "quadros": 10, "ref": 0},
	{"nome": "get_up_tired", "arquivo": "davi_levanta_cansado.png", "quadros": 11, "ref": 10},
	{"nome": "get_up_strong", "arquivo": "davi_levanta_forte.png", "quadros": 10, "ref": 9},
	{"nome": "grab", "arquivo": "davi_agarrao.png", "quadros": 12, "ref": 0},
	{"nome": "throw", "arquivo": "davi_derrubada.png", "quadros": 13, "ref": 0},
]

## nome, sheet, quadros, fps, loop
const ANIMACOES := [
	["hurt_head", "hurt_head", [3, 4, 5, 6, 7, 8, 9], 20.0, false],
	["hurt_body", "hurt_body", [3, 4, 5, 6, 7, 8, 9], 20.0, false],
	["fall", "fall", [1, 2, 3, 4, 5, 6, 7, 8, 9], 13.0, false],
	["get_up_tired", "get_up_tired", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 8.0, false],
	["get_up_strong", "get_up_strong", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], 13.0, false],
	# Agarrar: 1..5 estica os braços; 6..7 segurando; 8..11 volta à guarda.
	["grab", "grab", [1, 2, 3, 4, 5], 18.0, false],
	["grab_hold", "grab", [6, 7], 5.0, true],
	["grab_end", "grab", [8, 9, 10, 11], 14.0, false],
	# Derrubada: puxa, gira e bate o oponente no chão (impacto no índice 7 = quadro 8 do sheet).
	["throw", "throw", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], 13.0, false],
	# Bloqueio (I): a guarda alta do combat_idle (o Davi não tem sheet próprio de defesa).
	["block", "combat_idle", [0], 24.0, false],
	["block_end", "combat_idle", [0], 16.0, false],
]


func _initialize() -> void:
	# Guarda do jogo: altura e deslocamento do centro de massa em relação aos pés.
	var guarda := Image.load_from_file(ProjectSettings.globalize_path(GUARDA_JOGO))
	guarda.convert(Image.FORMAT_RGBA8)
	var g := _medir(guarda)
	var altura_guarda: float = g.altura
	var desloc_guarda: float = g.cx - guarda.get_width() / 2.0
	print("guarda do jogo: altura %.0f, centro %+.1f px dos pés" % [altura_guarda, desloc_guarda])

	var todos := {}
	var escalas := {}
	for s: Dictionary in SHEETS:
		var q := _extrair(s)
		if q.size() != s.quadros:
			push_error("%s: esperava %d quadros, achei %d" % [s.nome, s.quadros, q.size()])
			quit(1)
			return
		var ref: Dictionary = q[s.ref]
		var e := altura_guarda / float(ref.img.get_height())
		# desloca as âncoras para a guarda ficar onde está a do jogo
		var d: float = ref.cx - ref.ancora.x - desloc_guarda / e
		for f: Dictionary in q:
			f.ancora.x += d
		todos[s.nome] = q
		escalas[s.nome] = e

	var meia := 0.0
	var acima := 0.0
	for s: Dictionary in SHEETS:
		var e: float = escalas[s.nome]
		for f: Dictionary in todos[s.nome]:
			meia = maxf(meia, maxf(f.ancora.x, f.img.get_width() - f.ancora.x) * e)
			acima = maxf(acima, f.ancora.y * e)
	var meia_i := int(ceil(meia)) + MARGEM
	var acima_i := maxi(int(ceil(acima)) + MARGEM, 2 * PES_ABAIXO_DO_CENTRO + MARGEM)
	var abaixo_i := acima_i - 2 * PES_ABAIXO_DO_CENTRO
	var tela := Vector2i(meia_i * 2, acima_i + abaixo_i)
	var pes := Vector2(meia_i, acima_i)
	print("tela %s  pés em %s (centro + %d)" % [tela, pes, int(pes.y - tela.y / 2)])

	for s: Dictionary in SHEETS:
		print("%-14s escala %.4f" % [s.nome, escalas[s.nome]])
		var i := 0
		for f: Dictionary in todos[s.nome]:
			_na_tela(f, escalas[s.nome], tela, pes).save_png(ProjectSettings.globalize_path(DESTINO + "%s_%d.png" % [s.nome, i]))
			i += 1
	_gravar_frames()
	print("ok")
	quit()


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


func _extrair(s: Dictionary) -> Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGINAIS + s.arquivo))
	img.convert(Image.FORMAT_RGBA8)
	img.resize(roundi(img.get_width() * PRE_REDUCAO), roundi(img.get_height() * PRE_REDUCAO), Image.INTERPOLATE_BILINEAR)
	var w := img.get_width()
	var h := img.get_height()
	var n: int = s.quadros
	var cw := float(w) / n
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
		var c := {"n": 0, "sx": 0.0}
		rotulo[inicio] = id
		pilha.append(inicio)
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			c.n += 1
			c.sx += x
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
		cel_de.append(-1 if c.n < 20 else clampi(int(c.sx / c.n / cw), 0, n - 1))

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
	var chao := 0
	for r: Rect2i in caixas:
		chao = maxi(chao, r.end.y)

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
		quadros.append({"img": q, "cx": cx, "ancora": Vector2((i + 0.5) * cw - r.position.x, chao - r.position.y)})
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


## Acrescenta (ou refaz) as animações no davi_frames.tres, sem tocar no resto.
func _gravar_frames() -> void:
	var texto := FileAccess.get_file_as_string(FRAMES_TRES)
	var re_ext := RegEx.create_from_string('\\[ext_resource [^\\n]*id="' + PREFIXO_ID + '[^"]*"\\]\\n')
	texto = re_ext.sub(texto, "", true)
	for a: Array in ANIMACOES:
		var re_anim := RegEx.create_from_string(', \\{\\n"frames": \\[[^\\]]*\\],\\n"loop": (true|false),\\n"name": &"' + a[0] + '",\\n"speed": [0-9.]+\\n\\}')
		texto = re_anim.sub(texto, "", true)
	var ext := ""
	var anims := ""
	var feitos := {}
	for a: Array in ANIMACOES:
		var quadros: Array[String] = []
		for i: int in a[2]:
			var id := "%s%s_%d" % [PREFIXO_ID, a[1], i]
			if not feitos.has(id):
				feitos[id] = true
				ext += '[ext_resource type="Texture2D" path="%s%s_%d.png" id="%s"]\n' % [DESTINO, a[1], i, id]
			quadros.append('{\n"duration": 1.0,\n"texture": ExtResource("%s")\n}' % id)
		anims += ', {\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}' \
			% [", ".join(quadros), "true" if a[4] else "false", a[0], a[3]]
	var i_res := texto.find("\n[resource]")
	texto = texto.substr(0, i_res) + "\n" + ext.strip_edges(false, true) + texto.substr(i_res)
	var i_fim := texto.rfind("}]")
	texto = texto.substr(0, i_fim + 1) + anims + texto.substr(i_fim + 1)
	var f := FileAccess.open(FRAMES_TRES, FileAccess.WRITE)
	f.store_string(texto)
