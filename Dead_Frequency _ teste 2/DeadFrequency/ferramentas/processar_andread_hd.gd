extends SceneTree
## Teste das folhas HD do Andread (ChatGPT, 1536x1024, fundo magenta, uma animação por imagem).
## Não mexe no Andread atual: grava os quadros em assets/characters/andread_hd/ e um
## andread_frames_hd.tres separado. Todas as animações usam só as folhas novas.
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_andread_hd.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_andread_hd.gd -- tres

const PASTA_FOLHAS := "../../CHARACTER/THUG ANDREAD/hd/"   # relativo a res://
const DESTINO := "res://assets/characters/andread_hd/"
const ANTIGO := "res://assets/characters/andread/andread_frames.tres"
const NOVO := "res://assets/characters/andread/andread_frames_hd.tres"
const TELA := Vector2i(458, 340)   # a mesma tela do Andread atual
const PES := Vector2i(229, 332)
const ALFA := 0.5

## Cada folha: grade, quadros, o quadro em pé que define a escala ("ref"; ou "escala_de" outra
## folha) e as fileiras só com quadros no ar ("no_ar"), que usam o chão medido nas outras.
## "alvo": altura em pé de referência — "walk" (mediana do walk atual) ou "guarda" (guarda atual).
const FOLHAS := {
	# walk: 7 quadros na folha atual; o walk novo (PROMPT_WALK) vem com 8 — troque n para 8.
	"walk": {"cols": 4, "fils": 2, "n": 7, "ref": -1, "alvo": "walk"},
	"jab": {"cols": 4, "fils": 2, "n": 6, "ref": 0},
	"punch": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"kick": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"front_kick": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"block": {"cols": 4, "fils": 2, "n": 4, "ref": 0},
	"block_end": {"cols": 4, "fils": 2, "n": 3, "ref": 2},
	"hit_head": {"cols": 4, "fils": 2, "n": 7, "ref": 0},
	"hit_body": {"cols": 4, "fils": 2, "n": 7, "ref": 0},
	"grab": {"cols": 4, "fils": 2, "n": 5, "ref": 0},
	"grab_end": {"cols": 4, "fils": 2, "n": 3, "ref": 2},
	"air_punch": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"get_up": {"cols": 3, "fils": 2, "n": 6, "ref": 5},
	"takedown_1": {"cols": 3, "fils": 2, "n": 5, "ref": 0},
	"taunt_1": {"cols": 4, "fils": 2, "n": 4, "ref": 3},
	"taunt_2": {"cols": 4, "fils": 2, "n": 5, "ref": 0},
	"jump_2": {"cols": 4, "fils": 1, "n": 4, "ref": 3},
	"jump_1": {"cols": 4, "fils": 2, "n": 5, "escala_de": "jump_2", "no_ar": [1]},
	"air_kick_2": {"cols": 3, "fils": 2, "n": 5, "ref": 4, "no_ar": [0]},
	"air_kick_1": {"cols": 3, "fils": 2, "n": 5, "escala_de": "air_kick_2", "no_ar": [1]},
}

## Animação no jogo: [folhas em ordem, quadros usados (índices na sequência juntada) ou [] = todos].
const ANIMACOES := {
	"idle": [["punch"], [0]],
	"walk": [["walk"], []],
	"jab": [["jab"], []],
	"punch": [["punch"], []],
	"kick": [["kick"], []],
	"front_kick": [["front_kick"], []],
	"block": [["block"], []],
	"block_end": [["block_end"], []],
	# Reações: sem o quadro 0 (guarda), como no Andread atual.
	"hit_head": [["hit_head"], [1, 2, 3, 4, 5, 6]],
	"hit_body": [["hit_body"], [1, 2, 3, 4, 5, 6]],
	# A folha "grab" é uma mão só esticada; o agarrão de 2 mãos está no começo do takedown_1.
	# 5 quadros: o jogo tenta pegar no quadro 3 (quadro_pega).
	"grab": [["takedown_1"], [0, 1, 1, 2, 2]],
	"grab_end": [["grab_end"], []],
	"air_punch": [["air_punch"], []],
	"get_up": [["get_up"], []],
	# Sem o quadro 0 (em pé), como no atual: começa agachando; 2-5 no ar, 6 aterrissa.
	"jump": [["jump_1", "jump_2"], [1, 2, 3, 4, 5, 6, 7, 8]],
	"air_kick": [["air_kick_1", "air_kick_2"], []],
	# Sem folha própria: montadas só com quadros das folhas novas.
	# taunt: estala os dedos (taunt_1) + chama para a briga (taunt_2), 9 quadros como o atual.
	"taunt": [["taunt_1", "taunt_2"], []],
	# takedown: agarra e derruba (takedown_1 0-4) e volta à guarda (get_up 4-5 = 9, 10);
	# o impacto é no quadro 6 (quadro_impacto_derrubar) = ajoelhado batendo no chão.
	"takedown": [["takedown_1", "get_up"], [0, 1, 2, 3, 3, 4, 4, 9, 10]],
	# knockdown: recua (hit_head 1-3), senta (get_up 1 = 8) e fica deitado (get_up 0 = 7), 13 quadros.
	"knockdown": [["hit_head", "get_up"], [1, 2, 3, 8, 7, 7, 7, 7, 7, 7, 7, 7, 7]],
}


func _initialize() -> void:
	var modo := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "quadros"
	if modo == "tres":
		_montar_tres()
	else:
		_gerar_quadros()
	quit()


# ---------------------------------------------------------------- passo 1: quadros

func _gerar_quadros() -> void:
	var antigo: SpriteFrames = load(ANTIGO)
	var alvo := {"walk": _mediana_walk(antigo), "guarda": _altura(_img(antigo, &"punch", 0))}
	print("altura alvo: walk %.0f px, guarda %.0f px" % [alvo.walk, alvo.guarda])
	var pasta := ProjectSettings.globalize_path("res://").path_join(PASTA_FOLHAS).simplify_path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))

	# 1) recorta todas as folhas
	var cortes := {}
	for nome: String in FOLHAS:
		var f: Dictionary = FOLHAS[nome]
		var img := Image.load_from_file(pasta.path_join(nome + ".webp"))
		if img == null:
			push_error("faltou a folha " + nome)
			continue
		img.convert(Image.FORMAT_RGBA8)
		_apagar_magenta(img)
		cortes[nome] = _recortar(img, f)
		print("%-11s %d quadros" % [nome, cortes[nome].quadros.size()])

	# 2) escala de cada folha pela altura em pé
	var escalas := {}
	for nome: String in FOLHAS:
		var f: Dictionary = FOLHAS[nome]
		if f.has("escala_de"):
			continue
		var q: Array = cortes[nome].quadros
		var h: float
		if f.ref < 0:
			var hs: Array = []
			for i in q.size():
				hs.append(_altura(q[i]))
			hs.sort()
			h = hs[hs.size() / 2]
		else:
			h = _altura(q[f.ref])
		escalas[nome] = alvo[f.get("alvo", "guarda")] / h
	for nome: String in FOLHAS:
		if FOLHAS[nome].has("escala_de"):
			escalas[nome] = escalas[FOLHAS[nome].escala_de]

	# 3) grava cada quadro na tela do jogo, pés no mesmo ponto
	var galeria: Array[Image] = []
	for nome: String in FOLHAS:
		var c: Dictionary = cortes[nome]
		var e: float = escalas[nome]
		for i in c.quadros.size():
			var q: Image = c.quadros[i]
			var ancora: Vector2 = c.ancoras[i]
			q.resize(maxi(1, roundi(q.get_width() * e)), maxi(1, roundi(q.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			_limpar_alfa(q)
			var tela := Image.create_empty(TELA.x, TELA.y, false, Image.FORMAT_RGBA8)
			var destino := Vector2i((Vector2(PES) - ancora * e).round())
			tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), destino)
			tela.save_png(ProjectSettings.globalize_path(DESTINO).path_join("%s_%d.png" % [nome, i]))
			if i == 0 or (nome == "punch" and i == 4) or (nome == "kick" and i == 3):
				galeria.append(tela)
		print("%-11s escala %.3f" % [nome, e])
	print("ok: quadros em ", DESTINO)


func _recortar(img: Image, f: Dictionary) -> Dictionary:
	var cols: int = f.cols
	var fils: int = f.fils
	var n: int = f.n
	var cw := img.get_width() / float(cols)
	var ch := img.get_height() / float(fils)
	var dono := _donos(img, cols, fils, cw, ch)
	var folga := int(cw * 0.35)
	var quadros: Array[Image] = []
	var chao := PackedFloat32Array()  # chão de cada fileira, medido do topo da fileira
	chao.resize(fils)
	for i in n:
		var cel := Rect2i(int((i % cols) * cw) - folga, int((i / cols) * ch), int(cw) + 2 * folga, int(ch))
		var q := _quadro(img, dono, i, cel)
		quadros.append(q)
		chao[i / cols] = maxf(chao[i / cols], q.get_used_rect().end.y)
	# fileiras só com quadros no ar: usam o chão das outras fileiras
	var no_ar: Array = f.get("no_ar", [])
	var chao_ref := 0.0
	for r in fils:
		if r not in no_ar:
			chao_ref = maxf(chao_ref, chao[r])
	var ancoras: Array[Vector2] = []
	for i in n:
		var r := i / cols
		ancoras.append(Vector2(cw / 2.0 + folga, chao_ref if r in no_ar else chao[r]))
	return {"quadros": quadros, "ancoras": ancoras}


func _mediana_walk(sf: SpriteFrames) -> float:
	var hs: Array = []
	for i in sf.get_frame_count(&"walk"):
		hs.append(_altura(_img(sf, &"walk", i)))
	hs.sort()
	return hs[hs.size() / 2]


func _img(sf: SpriteFrames, anim: StringName, i: int) -> Image:
	var img := sf.get_frame_texture(anim, i).get_image()
	if img.is_compressed():
		img.decompress()
	return img


func _altura(img: Image) -> float:
	return float(img.get_used_rect().size.y)


# ---------------------------------------------------------------- passo 2: .tres

func _montar_tres() -> void:
	var sf: SpriteFrames = (load(ANTIGO) as SpriteFrames).duplicate()
	for anim: String in ANIMACOES:
		var def: Array = ANIMACOES[anim]
		var texturas: Array[Texture2D] = []
		for folha: String in def[0]:
			for i in FOLHAS[folha].n:
				texturas.append(load(DESTINO + "%s_%d.png" % [folha, i]))
		var usar: Array = def[1] if not def[1].is_empty() else range(texturas.size())
		sf.clear(anim)
		for i: int in usar:
			sf.add_frame(anim, texturas[i])
		print("%-11s %d quadros" % [anim, sf.get_frame_count(anim)])
	var err := ResourceSaver.save(sf, NOVO)
	print("ok: " + NOVO if err == OK else "erro ao salvar: %d" % err)


# ---------------------------------------------------------------- recorte (igual ao processar_chatgpt.gd)

## Magenta (e o rosa do antisserrilhado com ele) → transparente.
func _apagar_magenta(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m := minf(c.r, c.b) - c.g
			if m > 0.45 and absf(c.r - c.b) < 0.35:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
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
