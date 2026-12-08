extends SceneTree
## Golpes novos da Akemi (CHARACTER/AKEMI SATO/hd/novos_golpes): soco reverso (gyaku-zuki),
## chute frontal de estalo e soco no chão. Usa o mesmo recorte, escala e tela do
## processar_akemi_hd.gd e só troca/acrescenta estas animações no akemi_frames_hd.tres:
##   karate_punch     <- reverse_punch (6 quadros)   soco 1, alterna com o karate_jab
##   karate_kick_left <- kick_snap (6 quadros)       chute 2, alterna com o karate_kick
##   ground_punch     <- ground_punch (6 quadros)    soco no oponente caído
##   ground_punch_jump <- jump_ground_punch (6)      pula e soca o oponente caído (alterna)
##   anti_air_kick    <- anti_air_kick (6 quadros)   chute alto em quem ataca pelo ar
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_golpes.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_golpes.gd -- tres

const PASTA := "../../CHARACTER/AKEMI SATO/hd/novos_golpes/"   # relativo a res://
const BASE := preload("res://ferramentas/processar_akemi_hd.gd")
const TRES := "res://assets/characters/akemi/akemi_frames_hd.tres"

## folha -> [animação no jogo, fps]
const FOLHAS := {
	"reverse_punch": [&"karate_punch", -1.0],      # -1: mantém o fps atual
	"kick_snap": [&"karate_kick_left", 14.0],
	"ground_punch": [&"ground_punch", 14.0],
	"jump_ground_punch": [&"ground_punch_jump", 12.0],   # pulo e soco no oponente caído
	"anti_air_kick": [&"anti_air_kick", 14.0],          # chute alto contra ataque aéreo
}
const GRADE := {"cols": 3, "fils": 2, "n": 6, "ref": 0}


func _initialize() -> void:
	var modo := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "quadros"
	if modo == "tres":
		_montar_tres()
	else:
		_gerar_quadros()
	quit()


func _gerar_quadros() -> void:
	var b = BASE.new()
	var antigo: SpriteFrames = load(BASE.ANTIGO)
	var alvo: float = b._altura(b._img(antigo, &"combat_idle", 0)) * BASE.AUMENTO
	var pasta := ProjectSettings.globalize_path("res://").path_join(PASTA).simplify_path()
	for nome: String in FOLHAS:
		var arquivo := pasta.path_join(nome + ".webp")
		if not FileAccess.file_exists(arquivo):
			arquivo = pasta.path_join(nome + ".png")
		var img := Image.load_from_file(arquivo)
		img.convert(Image.FORMAT_RGBA8)
		b._apagar_magenta(img)
		var c: Dictionary = b._recortar(img, GRADE)
		var e: float = alvo / b._altura(c.quadros[GRADE.ref])
		var maior := 0
		for i in c.quadros.size():
			var q: Image = c.quadros[i]
			var ancora: Vector2 = c.ancoras[i]
			q.resize(maxi(1, roundi(q.get_width() * e)), maxi(1, roundi(q.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			b._limpar_alfa(q)
			var tela := Image.create_empty(BASE.TELA.x, BASE.TELA.y, false, Image.FORMAT_RGBA8)
			tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i((Vector2(BASE.PES) - ancora * e).round()))
			var u := tela.get_used_rect()
			if u.position.x <= 0 or u.position.y <= 0 or u.end.x >= BASE.TELA.x:
				push_warning("%s_%d encostou na borda da tela %s" % [nome, i, u])
			maior = maxi(maior, u.end.x - BASE.PES.x)
			tela.save_png(ProjectSettings.globalize_path(BASE.DESTINO).path_join("%s_%d.png" % [nome, i]))
		print("%-14s %d quadros  escala %.3f  alcance %d px" % [nome, c.quadros.size(), e, maior])
	b.free()


func _montar_tres() -> void:
	var sf: SpriteFrames = load(TRES)
	for nome: String in FOLHAS:
		var anim: StringName = FOLHAS[nome][0]
		var fps: float = FOLHAS[nome][1]
		if not sf.has_animation(anim):
			sf.add_animation(anim)
			sf.set_animation_loop(anim, false)
		if fps > 0.0:
			sf.set_animation_speed(anim, fps)
		sf.clear(anim)
		for i in GRADE.n:
			sf.add_frame(anim, load(BASE.DESTINO + "%s_%d.png" % [nome, i]))
		print("%-16s %d quadros  %.0f fps" % [anim, sf.get_frame_count(anim), sf.get_animation_speed(anim)])
	var err := ResourceSaver.save(sf, TRES)
	print("ok: " + TRES if err == OK else "erro ao salvar: %d" % err)
