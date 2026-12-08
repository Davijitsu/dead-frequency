extends SceneTree
## Guardas da Akemi (CHARACTER/AKEMI SATO/hd/guardas, folhas já sem o texto): 16 poses de
## defesa, uma por animação "guarda_<nome>" (1 quadro), que o Lutador troca conforme o golpe
## que vem do oponente (ver _guarda_para() no lutador.gd).
## Mesmo recorte e tela do processar_akemi_hd.gd; cada pose fica com os pés no mesmo lugar
## do último quadro do "block" (meio da base dos pés), para a troca não escorregar.
##
## Uso (na pasta do projeto), em 2 passos, com um import no meio:
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_guardas.gd -- quadros
##   Godot_console.exe --headless --path . --import
##   Godot_console.exe --headless --path . -s res://ferramentas/processar_akemi_guardas.gd -- tres

const PASTA := "../../CHARACTER/AKEMI SATO/hd/guardas/"   # relativo a res://
const BASE := preload("res://ferramentas/processar_akemi_hd.gd")
const TRES := "res://assets/characters/akemi/akemi_frames_hd.tres"
const REF_PES := "res://assets/characters/akemi_hd/block_3.png"

## folha -> [quadro de referência da altura (guarda comum), nomes das 8 poses na ordem de leitura]
const FOLHAS := {
	"guardas": [0, ["soco_alta", "soco_media", "soco_baixa", "soco_cruzada",
			"chute_alta", "chute_media", "chute_baixa", "chute_lateral"]],
	"defesas": [4, ["jodan", "gedan", "soto_uke", "uchi_uke",
			"mae_geri", "yoko_geri", "kakato_geri", "ushiro_geri"]],
}
const GRADE := {"cols": 4, "fils": 2, "n": 8}


func _initialize() -> void:
	var modo := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "quadros"
	if modo == "tres":
		_montar_tres()
	else:
		_gerar_quadros()
	quit()


## x do meio da base dos pés (linhas opacas mais baixas) e y do chão.
func _pes(img: Image) -> Vector2:
	var u := img.get_used_rect()
	var faixa := maxi(4, roundi(u.size.y * 0.06))
	var x0 := INF
	var x1 := -INF
	for y in range(u.end.y - faixa, u.end.y):
		for x in range(u.position.x, u.end.x):
			if img.get_pixel(x, y).a > 0.5:
				x0 = minf(x0, x)
				x1 = maxf(x1, x)
	return Vector2((x0 + x1) * 0.5, u.end.y)


func _gerar_quadros() -> void:
	var b = BASE.new()
	var antigo: SpriteFrames = load(BASE.ANTIGO)
	var alvo: float = b._altura(b._img(antigo, &"combat_idle", 0)) * BASE.AUMENTO
	var ref := Image.load_from_file(ProjectSettings.globalize_path(REF_PES))
	ref.convert(Image.FORMAT_RGBA8)
	var pes_ref := _pes(ref)
	var pasta := ProjectSettings.globalize_path("res://").path_join(PASTA).simplify_path()
	for folha: String in FOLHAS:
		var img := Image.load_from_file(pasta.path_join(folha + ".png"))
		img.convert(Image.FORMAT_RGBA8)
		b._apagar_magenta(img)
		var c: Dictionary = b._recortar(img, GRADE)
		var e: float = alvo / b._altura(c.quadros[FOLHAS[folha][0]])
		var nomes: Array = FOLHAS[folha][1]
		for i in c.quadros.size():
			var q: Image = c.quadros[i]
			q.resize(maxi(1, roundi(q.get_width() * e)), maxi(1, roundi(q.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			b._limpar_alfa(q)
			var p := _pes(q)
			var tela := Image.create_empty(BASE.TELA.x, BASE.TELA.y, false, Image.FORMAT_RGBA8)
			tela.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i((pes_ref - p).round()))
			var u := tela.get_used_rect()
			if u.position.x <= 0 or u.position.y <= 0 or u.end.x >= BASE.TELA.x:
				push_warning("guarda_%s encostou na borda da tela %s" % [nomes[i], u])
			tela.save_png(ProjectSettings.globalize_path(BASE.DESTINO).path_join("guarda_%s.png" % nomes[i]))
		print("%-8s %d poses  escala %.3f" % [folha, c.quadros.size(), e])
	b.free()


func _montar_tres() -> void:
	var sf: SpriteFrames = load(TRES)
	for folha: String in FOLHAS:
		for nome: String in FOLHAS[folha][1]:
			var anim := StringName("guarda_" + nome)
			if not sf.has_animation(anim):
				sf.add_animation(anim)
			sf.set_animation_loop(anim, false)
			sf.set_animation_speed(anim, 12.0)
			sf.clear(anim)
			sf.add_frame(anim, load(BASE.DESTINO + "guarda_%s.png" % nome))
	var err := ResourceSaver.save(sf, TRES)
	print("ok: " + TRES if err == OK else "erro ao salvar: %d" % err)
