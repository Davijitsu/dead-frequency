extends SceneTree
## Recorta as reações da Akemi (dano no rosto, dano no corpo, queda, levantar com muita
## energia e levantar cansada) e acrescenta as animações em akemi_frames.tres.
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_akemi_dano.gd"
##
## Os quadros antigos da Akemi (processar_sprites.gd) não são tocados. Estes ficam numa tela
## própria (mais larga, porque ela deitada ocupa mais espaço), alinhada com a tela antiga:
## com o Sprite centrado e offset (0, -110), o ponto dos pés fica 110 px abaixo do centro da
## textura em qualquer uma das duas — por isso as texturas podem ter larguras diferentes.
##
## Por quadro: só o maior pedaço (o corpo) e os pedaços perto dele (poeira, faíscas);
## âncora = x do centro de massa do corpo e y = chão da fileira (o pulinho desenhado no
## levantar com energia é preservado). Escala: o quadro em pé de cada sheet fica com ALTURA.

const ORIGINAIS := "res://ferramentas/originais/"
const DESTINO := "res://assets/characters/akemi/"
const FRAMES_TRES := "res://assets/characters/akemi/akemi_frames.tres"
## Altura da guarda da Akemi nos sheets HD (como block/grab/throw em processar_sprites.gd).
const ALTURA := 202.0
## Distância do ponto dos pés ao centro da textura (offset do Sprite da Akemi = -110).
const PES_ABAIXO_DO_CENTRO := 110
const MARGEM := 6
const LIMIAR_ALFA := 0.5
## Prefixo dos ids no .tres (para refazer: apaga os blocos com este prefixo antes).
const PREFIXO_ID := "rx_"

const SHEETS := [
	# 6 quadros: 0 guarda, 1-5 reação.
	{"nome": "hurt_head", "arquivo": "akemi_dano_rosto.png", "quadros": 6, "ref": 0, "juntar": 30},
	{"nome": "hurt_body", "arquivo": "akemi_dano_corpo.png", "quadros": 6, "ref": 0, "juntar": 30},
	# 8 quadros: 0 em pé, 1-5 caindo, 6-7 deitada.
	{"nome": "fall", "arquivo": "akemi_queda.png", "quadros": 8, "ref": 0, "juntar": 30},
	# 9 quadros: deitada → apoio → salto → guarda (com poeira).
	{"nome": "get_up_strong", "arquivo": "akemi_levanta_forte.png", "quadros": 9, "ref": 8, "juntar": 40},
	# 8 quadros: deitada → sentada → ajoelhada → em pé, devagar.
	{"nome": "get_up_tired", "arquivo": "akemi_levanta_cansada.png", "quadros": 8, "ref": 7, "juntar": 30},
]

## nome, sheet, quadros, fps, loop
const ANIMACOES := [
	["hurt_head", "hurt_head", [1, 2, 3, 4, 5], 16.0, false],
	["hurt_body", "hurt_body", [1, 2, 3, 4, 5], 16.0, false],
	["fall", "fall", [1, 2, 3, 4, 5, 6, 7], 12.0, false],
	["get_up_strong", "get_up_strong", [0, 1, 2, 3, 4, 5, 6, 7, 8], 13.0, false],
	["get_up_tired", "get_up_tired", [0, 1, 2, 3, 4, 5, 6, 7], 7.0, false],
]


func _initialize() -> void:
	var todos := {}
	var escalas := {}
	for s: Dictionary in SHEETS:
		var q := _extrair(s)
		if q.size() != s.quadros:
			push_error("%s: esperava %d quadros, achei %d" % [s.nome, s.quadros, q.size()])
			quit(1)
			return
		todos[s.nome] = q
		escalas[s.nome] = ALTURA / float(q[s.ref].img.get_height())

	# Tela: largura simétrica em volta dos pés; altura com acima - abaixo = 2 * PES_ABAIXO_DO_CENTRO.
	var meia := 0.0
	var acima := 0.0
	for s: Dictionary in SHEETS:
		var e: float = escalas[s.nome]
		for q: Dictionary in todos[s.nome]:
			meia = maxf(meia, maxf(q.ancora.x, q.img.get_width() - q.ancora.x) * e)
			acima = maxf(acima, q.ancora.y * e)
	var meia_i := int(ceil(meia)) + MARGEM
	var acima_i := maxi(int(ceil(acima)) + MARGEM, 2 * PES_ABAIXO_DO_CENTRO + MARGEM)
	var abaixo_i := acima_i - 2 * PES_ABAIXO_DO_CENTRO
	var tela := Vector2i(meia_i * 2, acima_i + abaixo_i)
	var pes := Vector2(meia_i, acima_i)
	print("tela %s  pés em %s (centro + %d)" % [tela, pes, int(pes.y - tela.y / 2)])

	for s: Dictionary in SHEETS:
		print("%-14s escala %.4f" % [s.nome, escalas[s.nome]])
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
	var w := img.get_width()
	var h := img.get_height()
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
		var c := {"n": 0, "sx": 0.0, "x0": w, "y0": h, "x1": 0, "y1": 0}
		rotulo[inicio] = id
		pilha.append(inicio)
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			var y := p / w
			c.n += 1
			c.sx += x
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

	# Os N maiores pedaços são os corpos (em ordem de x); os outros vão para o corpo mais perto.
	var ordem: Array = range(comps.size())
	ordem.sort_custom(func(a: int, b: int) -> bool: return comps[a].n > comps[b].n)
	var corpos: Array = ordem.slice(0, s.quadros)
	corpos.sort_custom(func(a: int, b: int) -> bool: return comps[a].sx / comps[a].n < comps[b].sx / comps[b].n)
	var dono := PackedInt32Array()
	dono.resize(comps.size())
	dono.fill(-1)
	var caixas: Array = []
	for k in corpos.size():
		var b: Dictionary = comps[corpos[k]]
		caixas.append(Rect2i(b.x0, b.y0, b.x1 - b.x0 + 1, b.y1 - b.y0 + 1))
	for id in comps.size():
		var c: Dictionary = comps[id]
		if c.n < 6 and not corpos.has(id):
			continue
		var r := Rect2i(c.x0, c.y0, c.x1 - c.x0 + 1, c.y1 - c.y0 + 1)
		var cx: float = c.sx / c.n
		var melhor := -1
		var dist := INF
		for k in corpos.size():
			var cb: Rect2i = caixas[k]
			var d := maxf(0.0, maxf(cb.position.x - cx, cx - cb.end.x))
			if d < dist:
				dist = d
				melhor = k
		if corpos.has(id) or (caixas[melhor] as Rect2i).grow(s.juntar).intersects(r):
			dono[id] = melhor
	var finais: Array = caixas.duplicate()
	for id in comps.size():
		if dono[id] >= 0:
			var c: Dictionary = comps[id]
			finais[dono[id]] = (finais[dono[id]] as Rect2i).merge(Rect2i(c.x0, c.y0, c.x1 - c.x0 + 1, c.y1 - c.y0 + 1))
	var chao := 0
	for cb: Rect2i in caixas:
		chao = maxi(chao, cb.end.y)

	var quadros: Array = []
	for k in corpos.size():
		var caixa: Rect2i = finais[k]
		var q := Image.create_empty(caixa.size.x, caixa.size.y, false, Image.FORMAT_RGBA8)
		for y in range(caixa.position.y, caixa.end.y):
			for x in range(caixa.position.x, caixa.end.x):
				var id := rotulo[y * w + x]
				if id >= 0 and dono[id] == k:
					q.set_pixel(x - caixa.position.x, y - caixa.position.y, img.get_pixel(x, y))
		var corpo: Dictionary = comps[corpos[k]]
		var cx: float = corpo.sx / corpo.n
		quadros.append({"img": q, "ancora": Vector2(cx - caixa.position.x, chao - caixa.position.y)})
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


## Acrescenta (ou refaz) as animações no akemi_frames.tres editado à mão, sem tocar no resto.
func _gravar_frames() -> void:
	var texto := FileAccess.get_file_as_string(FRAMES_TRES)
	# Refazer: tira o que este script pôs antes.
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
