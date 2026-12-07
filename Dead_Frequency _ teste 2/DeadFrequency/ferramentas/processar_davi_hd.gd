extends SceneTree
## Davi HD: as folhas novas do ChatGPT (CHARACTER/DAVI SILVA/hd/DAVI_HD/sheets, fundo magenta).
## Não mexe no Davi antigo: grava os quadros em assets/characters/davi_hd/ e um davi_frames_hd.tres
## separado. Todas as animações usam só as folhas novas; counter_hold.png (segurando o braço do
## oponente) fica de fora de propósito — o counter_hold do jogo usa a guarda alta (block).
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_davi_hd.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_davi_hd.gd -- tres

const PASTA_FOLHAS := "../../CHARACTER/DAVI SILVA/hd/DAVI_HD/sheets/"   # relativo a res://
const DESTINO := "res://assets/characters/davi_hd/"
const ANTIGO := "res://assets/characters/davi/davi_frames.tres"
const NOVO := "res://assets/characters/davi/davi_frames_hd.tres"
## Tela maior que a antiga (236x246): os socos novos são mais longos. Na cena, Sprite.offset.y
## = -(PES.y - TELA.y / 2) = -142 deixa os pés na origem do personagem.
const TELA := Vector2i(400, 300)
const PES := Vector2i(200, 292)
const ALFA := 0.5

## Cada folha: grade, quadros e como achar a escala:
##   "ref": quadro em pé (guarda) cuja altura vira a altura da guarda atual do Davi;
##   "escala_de": usa a escala de outra folha do mesmo formato;
##   "igualar": [outra folha, quadro dela, meu quadro] — mesma altura que aquele quadro.
## "pes": âncora na base de cada quadro (pulo: a altura vem da física do jogo).
const FOLHAS := {
	"combat_idle": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"idle": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"walk": {"cols": 4, "fils": 2, "n": 8, "ref": -1},
	"run": {"cols": 4, "fils": 2, "n": 8, "escala_de": "walk"},
	"jab": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"cross": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"power_cross": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"kick": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"kick_left": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"block": {"cols": 4, "fils": 1, "n": 4, "ref": 0},
	"block_end": {"cols": 4, "fils": 1, "n": 3, "ref": 2},
	"block_hits": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"hurt_head": {"cols": 7, "fils": 1, "n": 7, "ref": 0},
	"hurt_body": {"cols": 7, "fils": 1, "n": 7, "ref": 0},
	"jump_1": {"cols": 5, "fils": 1, "n": 5, "ref": 0, "pes": true},
	"jump_2": {"cols": 4, "fils": 1, "n": 4, "ref": 3, "pes": true},
	"grab": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
	"grab_hold": {"cols": 4, "fils": 1, "n": 4, "escala_de": "grab"},
	"grab_end": {"cols": 3, "fils": 1, "n": 3, "ref": 2},
	"throw_1": {"cols": 6, "fils": 1, "n": 6, "ref": 0},
	"throw_2": {"cols": 6, "fils": 1, "n": 6, "ref": 5},
	"fall_1": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
	"fall_2": {"cols": 4, "fils": 1, "n": 4, "escala_de": "fall_1"},
	"get_up_tired_2": {"cols": 3, "fils": 2, "n": 5, "ref": 4},
	"get_up_tired_1": {"cols": 6, "fils": 1, "n": 6, "igualar": ["get_up_tired_2", 1, 5]},
	"get_up_strong_1": {"cols": 3, "fils": 2, "n": 5, "ref": 4},
	"get_up_strong_2": {"cols": 3, "fils": 2, "n": 5, "ref": 4},
	"counter_soco": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"counter_chute": {"cols": 6, "fils": 1, "n": 6, "ref": 0},
	"taunt_a": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
	"taunt_b": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
}

## Animação no jogo: [folhas em ordem, quadros usados (índices na sequência juntada) ou [] = todos].
const ANIMACOES := {
	"idle": [["idle"], []],
	"combat_idle": [["combat_idle"], []],
	"walk": [["walk"], []],
	"run": [["run"], []],
	"jab": [["jab"], []],
	"cross": [["cross"], []],
	"power_cross": [["power_cross"], []],
	"kick": [["kick"], []],
	"kick_left": [["kick_left"], []],
	"block": [["block"], []],
	"block_end": [["block_end"], []],
	# block_hits: 0-2 guarda alta recebendo soco; 3-7 checagem de chute com o joelho.
	"block_soco_0": [["block_hits"], [0, 1, 2, 0]],
	"block_soco_1": [["block_hits"], [1, 2, 0, 1]],
	"block_soco_2": [["block_hits"], [2, 0, 1, 2]],
	"block_chute_0": [["block_hits"], [3, 4, 6, 7]],
	"block_chute_1": [["block_hits"], [3, 5, 6, 7]],
	"block_chute_2": [["block_hits"], [3, 4, 5, 7]],
	"block_chute_3": [["block_hits"], [3, 6, 5, 7]],
	"block_chute_4": [["block_hits"], [4, 5, 6, 7]],
	"hurt_head": [["hurt_head"], []],
	"hurt_body": [["hurt_body"], []],
	# jump_1 0-4 (0 em pé, 2 agachado, 3 saindo do chão, 4 subindo), jump_2 0-3 = 5-8
	# (5 encolhido no topo, 6 descendo, 7 aterrissa agachado, 8 guarda).
	# O jogo usa o quadro 0 na preparação e 1..5 conforme a fase do voo.
	"jump": [["jump_1", "jump_2"], [2, 3, 4, 5, 6, 6]],
	"landing": [["jump_1", "jump_2"], [7, 8]],
	"grab": [["grab"], []],
	"grab_hold": [["grab_hold"], []],
	"grab_end": [["grab_end"], []],
	"throw": [["throw_1", "throw_2"], []],
	"fall": [["fall_1", "fall_2"], []],
	"get_up_tired": [["get_up_tired_1", "get_up_tired_2"], []],
	"get_up_strong": [["get_up_strong_1", "get_up_strong_2"], []],
	# Sem a folha counter_hold: percebe o golpe fechando a guarda alta.
	"counter_hold": [["block"], [1, 2, 3, 3]],
	"counter_soco": [["counter_soco"], []],
	"counter_chute": [["counter_chute"], []],
	"taunt_0": [["taunt_a"], []],
	"taunt_1": [["taunt_b"], []],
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
	var alvo := _altura(_img(antigo, &"combat_idle", 0))
	print("altura alvo (guarda atual): %.0f px" % alvo)
	var pasta := ProjectSettings.globalize_path("res://").path_join(PASTA_FOLHAS).simplify_path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))

	# 1) recorta todas as folhas
	var cortes := {}
	for nome: String in FOLHAS:
		var f: Dictionary = FOLHAS[nome]
		var img := Image.load_from_file(pasta.path_join(nome + ".png"))
		if img == null:
			push_error("faltou a folha " + nome)
			continue
		img.convert(Image.FORMAT_RGBA8)
		_apagar_magenta(img)
		cortes[nome] = _recortar(img, f)

	# 2) escala de cada folha
	var escalas := {}
	for nome: String in FOLHAS:
		var f: Dictionary = FOLHAS[nome]
		if f.has("ref"):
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
			escalas[nome] = alvo / h
	for nome: String in FOLHAS:
		var f: Dictionary = FOLHAS[nome]
		if f.has("escala_de"):
			escalas[nome] = escalas[f.escala_de]
		elif f.has("igualar"):
			var outra: String = f.igualar[0]
			var h_outra := _altura(cortes[outra].quadros[f.igualar[1]]) * float(escalas[outra])
			escalas[nome] = h_outra / _altura(cortes[nome].quadros[f.igualar[2]])

	# 3) grava cada quadro na tela do jogo, pés no mesmo ponto
	for nome: String in FOLHAS:
		var c: Dictionary = cortes[nome]
		var e: float = escalas[nome]
		var maior := 0
		for i in c.quadros.size():
			var q: Image = c.quadros[i]
			var ancora: Vector2 = c.ancoras[i]
			q.resize(maxi(1, roundi(q.get_width() * e)), maxi(1, roundi(q.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			_limpar_alfa(q)
			var tela := Image.create_empty(TELA.x, TELA.y, false, Image.FORMAT_RGBA8)
			var destino := Vector2i((Vector2(PES) - ancora * e).round())
			tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), destino)
			var u := tela.get_used_rect()
			if u.position.x <= 0 or u.position.y <= 0 or u.end.x >= TELA.x:
				push_warning("%s_%d encostou na borda da tela %s" % [nome, i, u])
			maior = maxi(maior, u.end.x - PES.x)
			tela.save_png(ProjectSettings.globalize_path(DESTINO).path_join("%s_%d.png" % [nome, i]))
		print("%-16s %d quadros  escala %.3f  alcance %d px" % [nome, c.quadros.size(), e, maior])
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
	var ancoras: Array[Vector2] = []
	for i in n:
		var y: float = quadros[i].get_used_rect().end.y if f.get("pes", false) else chao[i / cols]
		ancoras.append(Vector2(cw / 2.0 + folga, y))
	return {"quadros": quadros, "ancoras": ancoras}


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
		if not sf.has_animation(anim):
			sf.add_animation(anim)
		sf.clear(anim)
		for i: int in usar:
			sf.add_frame(anim, texturas[i])
		print("%-14s %d quadros" % [anim, sf.get_frame_count(anim)])
	# Confere: nenhuma textura antiga sobrou.
	for anim in sf.get_animation_names():
		for i in sf.get_frame_count(anim):
			if not sf.get_frame_texture(anim, i).resource_path.begins_with(DESTINO):
				push_error("textura antiga em %s %d" % [anim, i])
	var err := ResourceSaver.save(sf, NOVO)
	print("ok: " + NOVO if err == OK else "erro ao salvar: %d" % err)


# ---------------------------------------------------------------- recorte (igual ao processar_andread_hd.gd)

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
