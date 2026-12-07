extends SceneTree
## Recorta uma animação gerada no ChatGPT (fundo magenta, grade de células iguais) e grava
## os quadros na tela do personagem no jogo: mesmo tamanho de tela, pés no mesmo ponto e
## a mesma altura da guarda atual. Não mexe no .tres (para comparar antes de trocar).
##
## Uso:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_chatgpt.gd -- \
##       <imagem> <colunas> <fileiras> <quadros> <pasta de saída> <prefixo> [personagem]
## personagem: andread (padrão). Ex.: ... -- "C:/.../novos/walk.webp" 4 2 7 "C:/.../preview" walk

const ALFA := 0.5
const PERSONAGENS := {
	# tela do jogo, onde ficam os pés nela, e o quadro cuja altura vira a referência
	"andread": {"tela": Vector2i(458, 340), "pes": Vector2i(229, 332),
		"ref": "res://assets/characters/andread/andread_frames.tres", "ref_anim": "idle"},
}


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 6:
		push_error("uso: <imagem> <colunas> <fileiras> <quadros> <saída> <prefixo> [personagem]")
		quit(1)
		return
	var p: Dictionary = PERSONAGENS[a[6] if a.size() > 6 else "andread"]
	var img := Image.load_from_file(a[0])
	img.convert(Image.FORMAT_RGBA8)
	_apagar_magenta(img)
	var cols := int(a[1])
	var fils := int(a[2])
	var n := int(a[3])
	var cw := img.get_width() / float(cols)
	var ch := img.get_height() / float(fils)
	# Altura de referência: a guarda que está no jogo.
	var sf: SpriteFrames = load(p.ref)
	var ref_img := sf.get_frame_texture(p.ref_anim, 0).get_image()
	ref_img.decompress()
	var alt_ref := float(ref_img.get_used_rect().size.y)
	var quadros: Array[Image] = []
	var chao := PackedInt32Array()
	chao.resize(fils)
	# Cada pedaço (pixels ligados) vai para o quadro da célula onde está o centro dele: o pé
	# que passa da divisa continua no quadro certo e não aparece cortado no vizinho.
	var dono := _donos(img, cols, fils, cw, ch)
	var folga := int(cw * 0.35)
	for i in n:
		var cel := Rect2i(int((i % cols) * cw) - folga, int((i / cols) * ch), int(cw) + 2 * folga, int(ch))
		var q := _quadro(img, dono, i, cel)
		quadros.append(q)
		chao[i / cols] = maxi(chao[i / cols], q.get_used_rect().end.y)
	var e := alt_ref / float(quadros[0].get_used_rect().size.y)
	print("escala %.3f (altura do jogo %d px)" % [e, alt_ref])
	DirAccess.make_dir_recursive_absolute(a[4])
	for i in n:
		var q := quadros[i]
		# Âncora: centro da célula e chão da fileira.
		var ancora := Vector2(cw / 2.0 + folga, chao[i / cols])
		var w := roundi(q.get_width() * e)
		var h := roundi(q.get_height() * e)
		q.resize(w, h, Image.INTERPOLATE_LANCZOS)
		_limpar_alfa(q)
		var tela := Image.create_empty(p.tela.x, p.tela.y, false, Image.FORMAT_RGBA8)
		var destino := Vector2i((Vector2(p.pes) - ancora * e).round())
		tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), destino)
		tela.save_png(a[4].path_join("%s_%d.png" % [a[5], i]))
	print("ok: %d quadros em %s" % [n, a[4]])
	quit()


## Magenta (e o rosa do antisserrilhado com ele) → transparente.
func _apagar_magenta(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m := minf(c.r, c.b) - c.g  # quanto o pixel é "magenta"
			if m > 0.45 and absf(c.r - c.b) < 0.35:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	# Franja rosada colada ao fundo: 2 passes.
	for _p in 2:
		var apagar: Array[Vector2i] = []
		for y in range(1, img.get_height() - 1):
			for x in range(1, img.get_width() - 1):
				var c := img.get_pixel(x, y)
				if c.a < ALFA or minf(c.r, c.b) - c.g < 0.18:
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if img.get_pixelv(Vector2i(x, y) + d).a < ALFA:
						apagar.append(Vector2i(x, y))
						break
		for v in apagar:
			img.set_pixelv(v, Color(0, 0, 0, 0))


func _limpar_alfa(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= ALFA else Color(0, 0, 0, 0))


## Para cada pixel visível, o quadro (célula) dono dele: o da célula onde fica o centro do
## pedaço de pixels ligados a que ele pertence. Pedaços minúsculos (sujeira) ficam sem dono.
func _donos(img: Image, cols: int, fils: int, cw: float, ch: float) -> PackedInt32Array:
	var w := img.get_width()
	var h := img.get_height()
	var rot := PackedInt32Array()
	rot.resize(w * h)
	rot.fill(-1)
	var dono_do_pedaco := PackedInt32Array()
	var pilha := PackedInt32Array()
	var membros := PackedInt32Array()
	for s in w * h:
		if rot[s] != -1 or img.get_pixel(s % w, s / w).a < ALFA:
			continue
		var id := dono_do_pedaco.size()
		rot[s] = id
		pilha.append(s)
		membros.clear()
		var sx := 0.0
		var sy := 0.0
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			membros.append(p)
			var x := p % w
			sx += x
			sy += p / w
			for v in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w, p + w]:
				if v >= 0 and v < w * h and rot[v] == -1 and img.get_pixel(v % w, v / w).a >= ALFA:
					rot[v] = id
					pilha.append(v)
		var c := membros.size()
		var cel := -1
		if c >= 30:
			cel = clampi(int(sy / c / ch), 0, fils - 1) * cols + clampi(int(sx / c / cw), 0, cols - 1)
		dono_do_pedaco.append(cel)
	var dono := PackedInt32Array()
	dono.resize(w * h)
	for p in w * h:
		dono[p] = dono_do_pedaco[rot[p]] if rot[p] >= 0 else -1
	return dono


## O quadro i recortado na região `r` (pode passar da célula), só com os pixels dele.
func _quadro(img: Image, dono: PackedInt32Array, i: int, r: Rect2i) -> Image:
	var w := img.get_width()
	var q := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for y in r.size.y:
		for x in r.size.x:
			var gx := r.position.x + x
			var gy := r.position.y + y
			if gx < 0 or gy < 0 or gx >= w or gy >= img.get_height():
				continue
			if dono[gy * w + gx] == i:
				q.set_pixel(x, y, img.get_pixel(gx, gy))
	return q
