extends SceneTree
## Monta ferramentas/originais/akemi_walk_ciclo.png (fundo branco, 8 células em linha)
## a partir do sheet em linha akemi_walk_8_linha.webp, na ordem certa do ciclo:
##   passo 1 (perna de perto passa na frente): contato, desce, passagem, alcance
##   passo 2 (perna de trás passa atrás):      contato, desce, passagem, alcance
## O sheet só tem um quadro de alcance (o 4º), então ele é usado nos dois passos.
## Rodar: godot --headless -s ferramentas/montar_walk_akemi.gd  e depois processar_sprites.gd
const PASTA := "res://ferramentas/originais/"
const ORDEM := [0, 1, 2, 3, 4, 5, 6, 3]
const COLUNAS := 8

func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(PASTA + "akemi_walk_8_linha.webp"))
	src.convert(Image.FORMAT_RGBA8)
	var cw := src.get_width() / COLUNAS
	var h := src.get_height()
	var out := Image.create_empty(cw * ORDEM.size(), h, false, Image.FORMAT_RGBA8)
	out.fill(Color.WHITE)
	for i in ORDEM.size():
		var cel := src.get_region(Rect2i(int(ORDEM[i]) * cw, 0, cw, h))
		out.blend_rect(cel, Rect2i(Vector2i.ZERO, cel.get_size()), Vector2i(i * cw, 0))
	out.save_png(ProjectSettings.globalize_path(PASTA + "akemi_walk_ciclo.png"))
	print("akemi_walk_ciclo.png: ordem ", ORDEM)
	quit()
