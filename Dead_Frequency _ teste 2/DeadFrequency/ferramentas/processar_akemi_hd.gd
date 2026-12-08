extends SceneTree
## Akemi HD: as folhas novas do ChatGPT (CHARACTER/AKEMI SATO/hd/novos, fundo magenta).
## Não mexe na Akemi antiga: grava os quadros em assets/characters/akemi_hd/ e um
## akemi_frames_hd.tres separado.
##
## As folhas não seguem todas a mesma grade nem o mesmo tamanho (algumas em 1 fileira,
## 2172x724 ou 1774x887), então o recorte é por figura: acha os n maiores pedaços da folha
## (um por quadro) e junta os pedacinhos soltos (fita, cabelo) à figura mais próxima.
##
## Só sprites novos. A etapa 8 (counter_chute, counter_hold, taunt) ainda não chegou: essas
## animações usam quadros novos de outras folhas (ver ANIMACOES).
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_hd.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_hd.gd -- tres

const PASTA_FOLHAS := "../../CHARACTER/AKEMI SATO/hd/novos/"   # relativo a res://
const DESTINO := "res://assets/characters/akemi_hd/"
const ANTIGO := "res://assets/characters/akemi/akemi_frames.tres"
const NOVO := "res://assets/characters/akemi/akemi_frames_hd.tres"
## Mesma altura de tela do Davi HD, mais larga (deitada ela é comprida). Na cena,
## Sprite.offset.y = -(PES.y - TELA.y / 2) = -142; PES.x no meio da tela.
const TELA := Vector2i(480, 300)
const PES := Vector2i(240, 292)
const ALFA := 0.5
## Na cena antiga o Sprite tinha offset.y = -110: os pés ficavam em y = altura/2 + 110 da tela antiga.
const OFFSET_ANTIGO := 110
## A Akemi HD fica um pouco maior que a antiga (pedido: "estava pequena").
const AUMENTO := 1.0864  # 1.12 e depois -3%

## Cada folha: grade (cols x fils), quadros e como achar a escala:
##   "ref": quadro em guarda cuja altura vira a altura da guarda atual da Akemi;
##   "escala_de": usa a escala de outra folha (mesmo tamanho de desenho);
##   "igualar": [outra folha, quadro dela, meu quadro] — mesma altura que aquele quadro.
## "pes": âncora na base de cada quadro (no ar: a altura vem da física do jogo).
const FOLHAS := {
	"combat_idle": {"cols": 4, "fils": 2, "n": 8, "ref": 0},
	"idle": {"cols": 4, "fils": 2, "n": 8, "escala_de": "combat_idle"},
	"walk": {"cols": 4, "fils": 2, "n": 8, "escala_de": "combat_idle"},
	"run": {"cols": 4, "fils": 2, "n": 8, "escala_de": "combat_idle"},
	"karate_jab": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"karate_punch": {"cols": 3, "fils": 2, "n": 6, "ref": 0},
	"karate_kick_1": {"cols": 3, "fils": 2, "n": 5, "ref": 0},
	"karate_kick_2": {"cols": 3, "fils": 1, "n": 3, "escala_de": "karate_kick_1"},
	"karate_kick_left_1": {"cols": 3, "fils": 2, "n": 5, "ref": 0},
	"karate_kick_left_2": {"cols": 3, "fils": 2, "n": 5, "ref": 4},
	"block": {"cols": 4, "fils": 1, "n": 4, "escala_de": "combat_idle"},
	"block_end": {"cols": 4, "fils": 1, "n": 3, "ref": 2},
	"jump": {"cols": 4, "fils": 2, "n": 8, "ref": 0, "pes": true},
	"flying_kick": {"cols": 4, "fils": 1, "n": 4, "igualar": ["jump", 3, 0], "pes": true},
	"flying_punch": {"cols": 4, "fils": 1, "n": 4, "igualar": ["jump", 3, 0], "pes": true},
	"hurt_head": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
	"hurt_body": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
	# "ajuste": escala a mais por quadro. Deitada, a folha da queda veio maior que a do levantar
	# (o corpo no chão media 373 px contra 248-274 px no levantar): iguala os dois.
	"fall_1": {"cols": 4, "fils": 1, "n": 4, "ref": 0, "ajuste": {2: 0.86, 3: 0.74}},
	"fall_2": {"cols": 3, "fils": 1, "n": 3, "escala_de": "fall_1", "ajuste": {0: 0.72, 1: 0.72, 2: 0.70}},
	"get_up_tired_2": {"cols": 4, "fils": 1, "n": 4, "ref": 3},
	"get_up_tired_1": {"cols": 4, "fils": 1, "n": 4, "escala_de": "get_up_tired_2"},
	"get_up_strong_1": {"cols": 5, "fils": 1, "n": 5, "ref": 4},
	"get_up_strong_2": {"cols": 4, "fils": 1, "n": 4, "ref": 3},
	"grab": {"cols": 4, "fils": 1, "n": 4, "ref": 0},
	"grab_hold": {"cols": 2, "fils": 1, "n": 2, "igualar": ["grab", 3, 0]},
	"grab_end": {"cols": 2, "fils": 1, "n": 2, "ref": 1},
	"throw": {"cols": 4, "fils": 2, "n": 8, "ref": 7},
	"counter_soco": {"cols": 5, "fils": 1, "n": 5, "ref": 0},
}

## Animação no jogo: [folhas em ordem, quadros usados (índices na sequência juntada) ou [] = todos].
const ANIMACOES := {
	"idle": [["idle"], []],
	"combat_idle": [["combat_idle"], []],
	"walk": [["walk"], []],
	"run": [["run"], []],
	"karate_jab": [["karate_jab"], []],
	"karate_punch": [["karate_punch"], []],
	"karate_kick": [["karate_kick_1", "karate_kick_2"], []],
	"karate_kick_left": [["karate_kick_left_1", "karate_kick_left_2"], []],
	"block": [["block"], []],
	"block_end": [["block_end"], []],
	# jump: 0 guarda, 1 agacha, 2 sai do chão, 3 subindo, 4 topo, 5 descendo, 6 aterrissa, 7 guarda.
	# O jogo usa o quadro 0 na preparação e 1..5 conforme a fase do voo.
	"jump": [["jump"], [1, 2, 3, 4, 5, 5]],
	"landing": [["jump"], [6, 7]],
	"flying_kick": [["flying_kick"], []],
	"flying_punch": [["flying_punch"], []],
	"hurt_head": [["hurt_head"], []],
	"hurt_body": [["hurt_body"], []],
	"fall": [["fall_1", "fall_2"], []],
	"get_up_tired": [["get_up_tired_1", "get_up_tired_2"], []],
	# A parte 2 recomeça do agachamento: usa a parte 1 até agachar (0-3) e o fim da parte 2 (6-8).
	"get_up_strong": [["get_up_strong_1", "get_up_strong_2"], [0, 1, 2, 3, 6, 7, 8]],
	"grab": [["grab"], []],
	"grab_hold": [["grab_hold"], []],
	"grab_end": [["grab_end"], []],
	"throw": [["throw"], []],
	"counter_soco": [["counter_soco"], []],
	# Etapa 8 ainda não gerada: só quadros novos, emprestados de outras folhas.
	# counter_hold: percebe o golpe na guarda.
	"counter_hold": [["combat_idle"], [0, 1]],
	# counter_chute: o chute alto da perna da frente (impacto no quadro 4, como o antigo).
	"counter_chute": [["karate_kick_left_1", "karate_kick_left_2"], []],
	# Provocações provisórias: relaxa na postura natural e volta para a guarda.
	"taunt_0": [["idle"], [0, 1, 2, 3, 4, 5, 6, 7]],
	"taunt_1": [["combat_idle"], [0, 1, 2, 3, 4, 5, 6]],
}

## Animações com quadros antigos: nenhuma (só sprites novos).
const DO_ANTIGO: Array[String] = []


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
	var alvo := _altura(_img(antigo, &"combat_idle", 0)) * AUMENTO
	print("altura alvo (guarda atual x %.2f): %.0f px" % [AUMENTO, alvo])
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
			escalas[nome] = alvo / _altura(cortes[nome].quadros[f.ref])
	for _volta in 2:
		for nome: String in FOLHAS:
			var f: Dictionary = FOLHAS[nome]
			if escalas.has(nome):
				continue
			if f.has("escala_de") and escalas.has(f.escala_de):
				escalas[nome] = escalas[f.escala_de]
			elif f.has("igualar") and escalas.has(f.igualar[0]):
				var outra: String = f.igualar[0]
				var h_outra := _altura(cortes[outra].quadros[f.igualar[1]]) * float(escalas[outra])
				escalas[nome] = h_outra / _altura(cortes[nome].quadros[f.igualar[2]])

	# 3) grava cada quadro na tela do jogo, pés no mesmo ponto
	#    ("-- quadros fall_1 fall_2" grava só essas folhas; as escalas continuam vindo de todas)
	var so := OS.get_cmdline_user_args().slice(1)
	for nome: String in FOLHAS:
		if not so.is_empty() and not nome in so:
			continue
		var c: Dictionary = cortes[nome]
		var e_folha: float = escalas[nome]
		var maior := 0
		for i in c.quadros.size():
			var q: Image = c.quadros[i]
			var ancora: Vector2 = c.ancoras[i]
			var e: float = e_folha * float((FOLHAS[nome] as Dictionary).get("ajuste", {}).get(i, 1.0))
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
		print("%-20s %d quadros  escala %.3f  alcance %d px" % [nome, c.quadros.size(), e_folha, maior])

	# 4) animações da etapa 8 que ainda não chegaram: quadros antigos na tela nova
	for anim: String in DO_ANTIGO:
		var vistos := {}
		for i in antigo.get_frame_count(anim):
			var t := antigo.get_frame_texture(anim, i)
			var arq := t.resource_path.get_file().get_basename()
			if vistos.has(arq):
				continue
			vistos[arq] = true
			var img := _img(antigo, anim, i)
			img.convert(Image.FORMAT_RGBA8)
			var pes_antigo := Vector2i(img.get_width() / 2, img.get_height() / 2 + OFFSET_ANTIGO)
			var tela := Image.create_empty(TELA.x, TELA.y, false, Image.FORMAT_RGBA8)
			tela.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), PES - pes_antigo)
			tela.save_png(ProjectSettings.globalize_path(DESTINO).path_join("antigo_%s.png" % arq))
		print("%-20s quadros antigos: %d" % [anim, vistos.size()])
	print("ok: quadros em ", DESTINO)


## Recorte por figura: os n maiores pedaços são os quadros; pedaços pequenos vão para a
## figura mais próxima. Ordem: fileira (pela altura do centro), depois da esquerda para a direita.
## Âncora: centro da célula da grade (x) e chão da fileira (y), ou a base do próprio quadro ("pes").
func _recortar(img: Image, f: Dictionary) -> Dictionary:
	var cols: int = f.cols
	var fils: int = f.fils
	var n: int = f.n
	var w := img.get_width()
	var h := img.get_height()
	var cw := w / float(cols)
	var ch := h / float(fils)
	var pedacos := _pedacos(img)   # [{rot, n, caixa}] + "rot" (rótulos por pixel)
	var lista: Array = pedacos.lista
	var ordem := range(lista.size())
	ordem.sort_custom(func(a, b): return lista[a].n > lista[b].n)
	var figuras: Array = ordem.slice(0, n)
	if figuras.size() < n:
		push_error("só %d figuras (esperava %d)" % [figuras.size(), n])
	# ordena as figuras na ordem de leitura
	var fil_de := func(id: int) -> int:
		return clampi(int((lista[id].caixa as Rect2i).get_center().y / ch), 0, fils - 1)
	figuras.sort_custom(func(a, b):
		var fa: int = fil_de.call(a)
		var fb: int = fil_de.call(b)
		return fa < fb if fa != fb else (lista[a].caixa as Rect2i).get_center().x < (lista[b].caixa as Rect2i).get_center().x)
	# dono de cada pedaço: a figura cuja caixa (com folga) está mais perto do centro dele
	var dono_pedaco := PackedInt32Array()
	dono_pedaco.resize(lista.size())
	dono_pedaco.fill(-1)
	for k in figuras.size():
		dono_pedaco[figuras[k]] = k
	for id in lista.size():
		if dono_pedaco[id] != -1 or lista[id].n < 12:
			continue
		var centro: Vector2 = Vector2((lista[id].caixa as Rect2i).get_center())
		var melhor := -1
		var dist := 1e9
		for k in figuras.size():
			var cx: Rect2i = lista[figuras[k]].caixa
			var d := _dist_caixa(cx, centro)
			if d < dist:
				dist = d
				melhor = k
		if dist < 60.0:
			dono_pedaco[id] = melhor
	# cada quadro: só os pixels da sua figura, na caixa que cobre a figura e os pedaços dela
	var caixas: Array[Rect2i] = []
	for k in figuras.size():
		caixas.append(lista[figuras[k]].caixa)
	for id in lista.size():
		if dono_pedaco[id] >= 0:
			caixas[dono_pedaco[id]] = caixas[dono_pedaco[id]].merge(lista[id].caixa)
	var rot: PackedInt32Array = pedacos.rot
	var quadros: Array[Image] = []
	var origens: Array[Vector2i] = []
	for k in figuras.size():
		var cx := caixas[k]
		var q := Image.create_empty(cx.size.x, cx.size.y, false, Image.FORMAT_RGBA8)
		for y in cx.size.y:
			for x in cx.size.x:
				var p := (cx.position.y + y) * w + cx.position.x + x
				if rot[p] >= 0 and dono_pedaco[rot[p]] == k:
					q.set_pixel(x, y, img.get_pixel(cx.position.x + x, cx.position.y + y))
		quadros.append(q)
		origens.append(cx.position)
	# chão de cada fileira = a base mais baixa das figuras dela
	var chao := PackedFloat32Array()
	chao.resize(fils)
	for k in figuras.size():
		var r: int = fil_de.call(figuras[k])
		chao[r] = maxf(chao[r], caixas[k].end.y)
	var ancoras: Array[Vector2] = []
	var por_fileira := {}
	for k in figuras.size():
		var r: int = fil_de.call(figuras[k])
		var col: int = por_fileira.get(r, 0)
		por_fileira[r] = col + 1
		var x := (col + 0.5) * cw
		var y: float = caixas[k].end.y if f.get("pes", false) else chao[r]
		ancoras.append(Vector2(x, y) - Vector2(origens[k]))
	return {"quadros": quadros, "ancoras": ancoras}


func _dist_caixa(r: Rect2i, p: Vector2) -> float:
	var dx := maxf(0.0, maxf(r.position.x - p.x, p.x - r.end.x))
	var dy := maxf(0.0, maxf(r.position.y - p.y, p.y - r.end.y))
	return Vector2(dx, dy).length()


## Pedaços conectados (8 vizinhos) dos pixels opacos.
func _pedacos(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var opaco := PackedByteArray()
	opaco.resize(w * h)
	for y in h:
		for x in w:
			opaco[y * w + x] = 1 if img.get_pixel(x, y).a >= ALFA else 0
	var rot := PackedInt32Array()
	rot.resize(w * h)
	rot.fill(-1)
	var lista: Array = []
	var pilha := PackedInt32Array()
	for s in w * h:
		if opaco[s] == 0 or rot[s] != -1:
			continue
		var id := lista.size()
		rot[s] = id
		pilha.append(s)
		var cont := 0
		var x0 := w
		var y0 := h
		var x1 := 0
		var y1 := 0
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			cont += 1
			var px := p % w
			var py := p / w
			x0 = mini(x0, px)
			y0 = mini(y0, py)
			x1 = maxi(x1, px)
			y1 = maxi(y1, py)
			for dy in [-1, 0, 1]:
				var ny: int = py + dy
				if ny < 0 or ny >= h:
					continue
				for dx in [-1, 0, 1]:
					var nx: int = px + dx
					if nx < 0 or nx >= w:
						continue
					var v := ny * w + nx
					if opaco[v] == 1 and rot[v] == -1:
						rot[v] = id
						pilha.append(v)
		lista.append({"n": cont, "caixa": Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)})
	return {"lista": lista, "rot": rot}


func _img(sf: SpriteFrames, anim: StringName, i: int) -> Image:
	var img := sf.get_frame_texture(anim, i).get_image()
	if img.is_compressed():
		img.decompress()
	return img


func _altura(img: Image) -> float:
	return float(img.get_used_rect().size.y)


# ---------------------------------------------------------------- passo 2: .tres

func _montar_tres() -> void:
	var antigo: SpriteFrames = load(ANTIGO)
	var sf: SpriteFrames = antigo.duplicate()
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
		print("%-18s %d quadros" % [anim, sf.get_frame_count(anim)])
	for anim: String in DO_ANTIGO:
		var duracoes: Array = []
		var arqs: Array = []
		for i in antigo.get_frame_count(anim):
			arqs.append(antigo.get_frame_texture(anim, i).resource_path.get_file().get_basename())
			duracoes.append(antigo.get_frame_duration(anim, i))
		sf.clear(anim)
		for i in arqs.size():
			sf.add_frame(anim, load(DESTINO + "antigo_%s.png" % arqs[i]), duracoes[i])
		print("%-18s %d quadros (antigos)" % [anim, sf.get_frame_count(anim)])
	# Confere: nenhuma textura fora da pasta nova.
	for anim in sf.get_animation_names():
		for i in sf.get_frame_count(anim):
			if not sf.get_frame_texture(anim, i).resource_path.begins_with(DESTINO):
				push_error("textura antiga em %s %d" % [anim, i])
	var err := ResourceSaver.save(sf, NOVO)
	print("ok: " + NOVO if err == OK else "erro ao salvar: %d" % err)


# ---------------------------------------------------------------- fundo

## Magenta (e o rosa do antisserrilhado com ele) → transparente. Com tolerância: o magenta
## gerado não é exatamente #FF00FF.
func _apagar_magenta(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m := minf(c.r, c.b) - c.g
			if m > 0.40 and absf(c.r - c.b) < 0.40:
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
