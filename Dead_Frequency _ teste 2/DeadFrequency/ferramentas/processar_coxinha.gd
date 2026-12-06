extends SceneTree
## Gera o sprite da coxinha (item de comida) a partir da arte original:
## corta a transparência em volta, reduz para LARGURA px e deixa o alfa binário.
## Uso: Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_coxinha.gd"

const ORIGEM := "res://ferramentas/originais/cenario/coxinha.png"
const DESTINO := "res://assets/itens/coxinha.png"
const LARGURA := 58


func _initialize() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGEM))
	img.convert(Image.FORMAT_RGBA8)
	img = img.get_region(img.get_used_rect())
	var altura := int(round(img.get_height() * float(LARGURA) / img.get_width()))
	img.resize(LARGURA, altura, Image.INTERPOLATE_LANCZOS)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= 0.5 else Color(0, 0, 0, 0))
	img.save_png(ProjectSettings.globalize_path(DESTINO))
	print("coxinha: %dx%d" % [img.get_width(), img.get_height()])
	quit()
