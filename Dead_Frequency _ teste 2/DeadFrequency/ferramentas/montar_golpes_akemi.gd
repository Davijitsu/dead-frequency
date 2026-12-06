extends SceneTree
## Separa as poses de sheets HD em que um pedaço do golpe (punho, pé) invade a célula vizinha.
## Cada pose é achada por pedaços conectados e copiada inteira para uma célula larga, numa
## tira em linha com fundo branco (ferramentas/originais/<destino>), pronta para o processar_sprites.gd.
##   - akemi_karate_jab.webp            (8 em linha)  -> akemi_karate_jab_celulas.png
##   - akemi_karate_kick_esquerdo.webp  (5x2)         -> akemi_karate_kick_esquerdo_celulas.png
## Rodar: godot --headless --path . -s ferramentas/montar_golpes_akemi.gd   (depois processar_sprites.gd)

const PASTA := "res://ferramentas/originais/"
const SHEETS := [
	{"origem": "akemi_karate_jab.webp", "destino": "akemi_karate_jab_celulas.png", "colunas": 8, "linhas": 1, "cel": 400},
	{"origem": "akemi_karate_kick_esquerdo.webp", "destino": "akemi_karate_kick_esquerdo_celulas.png", "colunas": 5, "linhas": 2, "cel": 520},
]
## Pedaço com mais pixels que isto é o corpo de uma pose; os menores (fios de cabelo) vão para a célula onde estão.
const MIN_CORPO := 5000


func _initialize() -> void:
	for s in SHEETS:
		_montar(s)
	quit()


func _e_figura(img: Image, x: int, y: int) -> bool:
	var c := img.get_pixel(x, y)
	return c.a >= 0.5 and (c.r + c.g + c.b) < 2.85


func _montar(s: Dictionary) -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(PASTA + s.origem))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var colunas: int = s.colunas
	var linhas: int = s.linhas
	var cel: int = s.cel
	var cw := w / colunas
	var ch := h / linhas
	var mascara := PackedByteArray()
	mascara.resize(w * h)
	for y in h:
		for x in w:
			mascara[y * w + x] = 1 if _e_figura(img, x, y) else 0

	# Pedaços conectados (vizinhança de 4).
	var rotulo := PackedInt32Array()
	rotulo.resize(w * h)
	rotulo.fill(-1)
	var fila := PackedInt32Array()
	fila.resize(w * h)
	var tamanhos := []
	var centros := []
	for i in w * h:
		if rotulo[i] != -1 or mascara[i] == 0:
			continue
		var id := tamanhos.size()
		var ini := 0
		var fim := 1
		fila[0] = i
		rotulo[i] = id
		var sx := 0.0
		var sy := 0.0
		while ini < fim:
			var p := fila[ini]
			ini += 1
			var x := p % w
			var y := p / w
			sx += x
			sy += y
			for v in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w if y > 0 else -1, p + w if y < h - 1 else -1]:
				if v >= 0 and rotulo[v] == -1 and mascara[v] == 1:
					rotulo[v] = id
					fila[fim] = v
					fim += 1
		tamanhos.append(fim)
		centros.append(Vector2(sx / fim, sy / fim))

	# Poses = pedaços grandes, em ordem de leitura (linha, depois x).
	var corpos := []
	for id in tamanhos.size():
		if tamanhos[id] > MIN_CORPO:
			corpos.append(id)
	corpos.sort_custom(func(a, b):
		var la := int(centros[a].y / ch)
		var lb := int(centros[b].y / ch)
		return la < lb if la != lb else centros[a].x < centros[b].x)
	print("%s: %d pedaços, %d poses (esperado %d)" % [s.origem, tamanhos.size(), corpos.size(), colunas * linhas])

	var pose_de := []
	for id in tamanhos.size():
		var k := corpos.find(id)
		if k == -1:
			k = clampi(int(centros[id].y / ch), 0, linhas - 1) * colunas + clampi(int(centros[id].x / cw), 0, colunas - 1)
		pose_de.append(k)

	var total := colunas * linhas
	var out := Image.create_empty(cel * total, ch, false, Image.FORMAT_RGBA8)
	out.fill(Color.WHITE)
	for y in h:
		for x in w:
			var id := rotulo[y * w + x]
			if id == -1:
				continue
			var k: int = pose_de[id]
			var col := k % colunas
			var lin := k / colunas
			var nx := k * cel + (x - col * cw) + (cel - cw) / 2
			var ny := y - lin * ch
			if nx >= k * cel and nx < (k + 1) * cel and ny >= 0 and ny < ch:
				var c := img.get_pixel(x, y)
				out.set_pixel(nx, ny, Color.WHITE.lerp(Color(c.r, c.g, c.b, 1.0), c.a))
	out.save_png(ProjectSettings.globalize_path(PASTA + s.destino))
