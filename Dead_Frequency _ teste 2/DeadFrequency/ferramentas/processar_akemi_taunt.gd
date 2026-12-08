extends SceneTree
## Provocação (taunt) da Akemi: CHARACTER/AKEMI SATO/Taunt de artista marcial em pixel art.png
## (4x2, fundo preto): guarda, mão na cintura, chama com a mão ("vem!"), se inclina chamando,
## volta para a guarda. Substitui os taunt_0/taunt_1 provisórios (quadros do idle) do
## akemi_frames_hd.tres por duas provocações com estes quadros (ver ORDENS).
## Rode depois do processar_akemi_hd.gd (o "tres" dele recria os provisórios).
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_taunt.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_taunt.gd -- tres

const FOLHA := "../../CHARACTER/AKEMI SATO/Taunt de artista marcial em pixel art.png"   # relativo a res://
const BASE := preload("res://ferramentas/processar_akemi_hd.gd")
const TRES := "res://assets/characters/akemi/akemi_frames_hd.tres"
const GRADE := {"cols": 4, "fils": 2, "n": 8, "ref": 0}
## Duas provocações (o jogo sorteia): taunt_0 de pé, mão na cintura, chama com a mão;
## taunt_1 se inclina para a frente e chama. As duas terminam na guarda.
const ORDENS := {&"taunt_0": [0, 1, 2, 3, 4, 3, 4, 7], &"taunt_1": [0, 1, 4, 5, 6, 5, 6, 7]}
const FPS := 8.0
## Fundo: preto ligado à borda da folha (o contorno escuro dela não encosta na borda).
const PRETO := 0.035


func _initialize() -> void:
	var modo := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "quadros"
	if modo == "tres":
		_montar_tres()
	else:
		_gerar_quadros()
	quit()


func _apagar_fundo_preto(img: Image) -> void:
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
		var p: int = pilha[pilha.size() - 1]
		pilha.resize(pilha.size() - 1)
		if visto[p]:
			continue
		visto[p] = 1
		var x := p % w
		var y := p / w
		var c := img.get_pixel(x, y)
		if maxf(c.r, maxf(c.g, c.b)) > PRETO:
			continue
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		if x > 0: pilha.append(p - 1)
		if x < w - 1: pilha.append(p + 1)
		if y > 0: pilha.append(p - w)
		if y < h - 1: pilha.append(p + w)


func _gerar_quadros() -> void:
	var b = BASE.new()
	var antigo: SpriteFrames = load(BASE.ANTIGO)
	var alvo: float = b._altura(b._img(antigo, &"combat_idle", 0)) * BASE.AUMENTO
	var arquivo := ProjectSettings.globalize_path("res://").path_join(FOLHA).simplify_path()
	var img := Image.load_from_file(arquivo)
	img.convert(Image.FORMAT_RGBA8)
	_apagar_fundo_preto(img)
	var c: Dictionary = b._recortar(img, GRADE)
	var e: float = alvo / b._altura(c.quadros[GRADE.ref])
	for i in c.quadros.size():
		var q: Image = c.quadros[i]
		var ancora: Vector2 = c.ancoras[i]
		q.resize(maxi(1, roundi(q.get_width() * e)), maxi(1, roundi(q.get_height() * e)), Image.INTERPOLATE_LANCZOS)
		b._limpar_alfa(q)
		var tela := Image.create_empty(BASE.TELA.x, BASE.TELA.y, false, Image.FORMAT_RGBA8)
		tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i((Vector2(BASE.PES) - ancora * e).round()))
		var u := tela.get_used_rect()
		if u.position.x <= 0 or u.position.y <= 0 or u.end.x >= BASE.TELA.x:
			push_warning("taunt_%d encostou na borda da tela %s" % [i, u])
		tela.save_png(ProjectSettings.globalize_path(BASE.DESTINO).path_join("taunt_%d.png" % i))
	print("taunt  %d quadros  escala %.3f" % [c.quadros.size(), e])
	b.free()


func _montar_tres() -> void:
	var sf: SpriteFrames = load(TRES)
	for anim in sf.get_animation_names():
		if str(anim).begins_with("taunt_"):
			sf.remove_animation(anim)
	for anim: StringName in ORDENS:
		sf.add_animation(anim)
		sf.set_animation_loop(anim, false)
		sf.set_animation_speed(anim, FPS)
		for i: int in ORDENS[anim]:
			sf.add_frame(anim, load(BASE.DESTINO + "taunt_%d.png" % i))
		print("%s  %d quadros  %.0f fps" % [anim, sf.get_frame_count(anim), FPS])
	var err := ResourceSaver.save(sf, TRES)
	print("ok" if err == OK else "erro %d" % err)
