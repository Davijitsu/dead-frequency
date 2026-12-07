extends SceneTree
## Gera o pacote de referências para pedir sprites novos ao ChatGPT, a partir dos sprites
## que já estão no jogo (mesma escala e mesmo alinhamento de pés do jogo):
##   00_lineup.png          — Akemi, Davi e o personagem em guarda, lado a lado, escala real
##   01_identidade.png      — a guarda do personagem ampliada 2x (a "cara oficial" dele)
##   02_poses.png           — poses-chave que já existem (só para consulta)
##   <anim>.png             — cada animação: quadros únicos em ordem, células iguais,
##                            pés na mesma linha, fundo magenta, em 1 ou 2 fileiras
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s res://ferramentas/gerar_referencias.gd -- andread
##
## Saída: <raiz do repositório>/CHARACTER/REFERENCIAS_CHATGPT/<NOME>/

const FUNDO := Color(1, 0, 1)  # magenta: não existe nas roupas de ninguém
const MARGEM := 14
## Grade: até 4 quadros numa fileira; mais que isso, 2 fileiras (8 quadros = 4x2). Assim a
## folha fica perto de 3:2, o formato largo que o gerador de imagens entrega (1536x1024),
## e cada quadro sai grande.
func _colunas(n: int) -> int:
	return n if n <= 4 else ceili(n / 2.0)
const ALFA := 0.5

const PERSONAGENS := {
	"andread": {
		"pasta": "ANDREAD",
		"frames": "res://assets/characters/andread/andread_frames.tres",
		"guarda": ["idle", 0],
		# poses-chave da folha de modelo: [animação, quadro único]
		"poses": [["idle", 0], ["walk", 2], ["punch", 4], ["kick", 4], ["block", 3],
			["hit_head", 2], ["knockdown", 8], ["taunt", 4]],
	},
	"davi": {
		"pasta": "DAVI",
		"frames": "res://assets/characters/davi/davi_frames.tres",
		"guarda": ["combat_idle", 0],
		"poses": [["combat_idle", 0], ["walk", 2], ["jab", 3], ["cross", 3], ["kick", 4],
			["block", 2], ["hurt_head", 2], ["fall", 4]],
	},
	"akemi": {
		"pasta": "AKEMI",
		"frames": "res://assets/characters/akemi/akemi_frames.tres",
		"guarda": ["combat_idle", 0],
		"poses": [["combat_idle", 0], ["walk", 2], ["karate_punch", 3], ["karate_kick", 4],
			["block", 2], ["hurt_head", 2], ["flying_kick", 3], ["fall", 4]],
	},
}

## Os outros personagens do lineup (o próprio personagem fica de fora e entra por último).
const GUARDAS_LINEUP := [
	["res://assets/characters/akemi/akemi_frames.tres", "combat_idle"],
	["res://assets/characters/davi/davi_frames.tres", "combat_idle"],
	["res://assets/characters/andread/andread_frames.tres", "idle"],
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var nome := args[0] if not args.is_empty() else "andread"
	if not PERSONAGENS.has(nome):
		push_error("personagem desconhecido: " + nome)
		quit(1)
		return
	var p: Dictionary = PERSONAGENS[nome]
	var saida := ProjectSettings.globalize_path("res://").path_join("../../CHARACTER/REFERENCIAS_CHATGPT").simplify_path().path_join(p.pasta)
	DirAccess.make_dir_recursive_absolute(saida)
	var sf: SpriteFrames = load(p.frames)

	var n := 0
	for anim in sf.get_animation_names():
		var quadros := _unicos(sf, anim)
		_tira(quadros).save_png(saida.path_join("%s.png" % anim))
		print("%-10s %2d quadros únicos" % [anim, quadros.size()])
		n += 1

	var poses: Array[Image] = []
	for pose: Array in p.poses:
		var q := _unicos(sf, pose[0])
		poses.append(q[mini(pose[1], q.size() - 1)])
	_tira(poses, 8).save_png(saida.path_join("02_poses.png"))
	var ident := _tira(_unicos(sf, p.guarda[0]).slice(p.guarda[1], p.guarda[1] + 1))
	ident.resize(ident.get_width() * 2, ident.get_height() * 2, Image.INTERPOLATE_NEAREST)
	ident.save_png(saida.path_join("01_identidade.png"))

	var guardas: Array[Image] = []
	for g: Array in GUARDAS_LINEUP:
		if g[0] == p.frames:
			continue
		guardas.append(_pes_no_centro(_unicos(load(g[0]), g[1])[0], load(g[0])))
	guardas.append(_pes_no_centro(_unicos(sf, p.guarda[0])[p.guarda[1]], sf))
	_lineup(guardas).save_png(saida.path_join("00_lineup.png"))
	print("ok: %d animações em %s" % [n, saida])
	quit()


## Quadros únicos da animação, na ordem em que aparecem.
func _unicos(sf: SpriteFrames, anim: StringName) -> Array[Image]:
	var vistos := {}
	var lista: Array[Image] = []
	for i in sf.get_frame_count(anim):
		var t := sf.get_frame_texture(anim, i)
		if vistos.has(t.resource_path):
			continue
		vistos[t.resource_path] = true
		var img := t.get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		lista.append(img)
	return lista


## Caixa dos pixels visíveis de todos os quadros juntos (as telas têm o mesmo tamanho e
## a mesma âncora, então cortar todos igual mantém os pés alinhados).
func _caixa(quadros: Array[Image]) -> Rect2i:
	var r := Rect2i()
	for img in quadros:
		var u := img.get_used_rect()
		if u.size == Vector2i.ZERO:
			continue
		r = u if r.size == Vector2i.ZERO else r.merge(u)
	return r.grow(MARGEM).intersection(Rect2i(Vector2i.ZERO, quadros[0].get_size()))


func _tira(quadros: Array[Image], colunas := 0) -> Image:
	if colunas <= 0:
		colunas = _colunas(quadros.size())
	quadros = _mesma_tela(quadros)
	var c := _caixa(quadros)
	var cols := mini(colunas, quadros.size())
	var fils := ceili(quadros.size() / float(cols))
	var img := Image.create_empty(c.size.x * cols, c.size.y * fils, false, Image.FORMAT_RGBA8)
	img.fill(FUNDO)
	for i in quadros.size():
		var destino := Vector2i((i % cols) * c.size.x, (i / cols) * c.size.y)
		_colar(img, quadros[i], c, destino)
	return img


## Quadros de animações diferentes podem ter telas de tamanhos diferentes (folha de poses):
## põe todos numa tela do maior tamanho, centrados e com a base embaixo (pés alinhados).
func _mesma_tela(quadros: Array[Image]) -> Array[Image]:
	var t := Vector2i.ZERO
	var iguais := true
	for img in quadros:
		iguais = iguais and img.get_size() == quadros[0].get_size()
		t = t.max(img.get_size())
	if iguais:
		return quadros
	var lista: Array[Image] = []
	for img in quadros:
		var nova := Image.create_empty(t.x, t.y, false, Image.FORMAT_RGBA8)
		nova.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()),
			Vector2i((t.x - img.get_width()) / 2, t.y - img.get_height()))
		lista.append(nova)
	return lista


## Cola só os pixels opacos (sem meio-termo com o magenta, para o recorte voltar limpo).
func _colar(base: Image, q: Image, origem: Rect2i, destino: Vector2i) -> void:
	for y in origem.size.y:
		for x in origem.size.x:
			var cor := q.get_pixel(origem.position.x + x, origem.position.y + y)
			if cor.a >= ALFA:
				base.set_pixel(destino.x + x, destino.y + y, Color(cor.r, cor.g, cor.b, 1.0))


## Guarda recortada com a posição dos pés anotada (para alinhar personagens de telas diferentes).
func _pes_no_centro(img: Image, sf: SpriteFrames) -> Image:
	var u := img.get_used_rect()
	var r := img.get_region(u)
	r.set_meta(&"pes_y", u.end.y)
	return r


func _lineup(guardas: Array[Image]) -> Image:
	var largura := MARGEM
	var altura := 0
	for g in guardas:
		largura += g.get_width() + MARGEM * 3
		altura = maxi(altura, g.get_height())
	var img := Image.create_empty(largura, altura + MARGEM * 2, false, Image.FORMAT_RGBA8)
	img.fill(FUNDO)
	var x := MARGEM * 2
	for g in guardas:
		_colar(img, g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(x, altura + MARGEM - g.get_height()))
		x += g.get_width() + MARGEM * 3
	return img
