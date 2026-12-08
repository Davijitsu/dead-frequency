extends SceneTree
## Barras do HUD do "ANDREAD II" e do "ANDREAD III": a do Andread com o nome empurrado para a
## esquerda e os "I" desenhados no mesmo estilo (traço de 8 px, sombra de 2 px), com as cores
## da haste do D.
## Uso: Godot_console.exe --headless --path . -s res://ferramentas/gerar_barras_andread.gd

const ORIGEM := "res://assets/ui/hud/inimigos/andread/"
const FIM_DO_NOME := 742  # última coluna da sombra do "D"


func _initialize() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGEM + "andread_bar_base.png"))
	img.convert(Image.FORMAT_RGBA8)
	_gerar(img, "andread ii", 2)
	_gerar(img, "andread iii", 3)
	print("ok")
	quit()


func _gerar(img: Image, id: String, letras_i: int) -> void:
	var deslocar := 16 + 14 * letras_i
	var novo := img.duplicate() as Image
	var sombra := img.get_pixel(584, 22)
	for y in range(16, 54):
		var fundo := img.get_pixel(560, y)
		for x in range(520, 750):
			novo.set_pixel(x, y, fundo)
		for x in range(570, 752):
			var c := img.get_pixel(x, y)
			if not c.is_equal_approx(fundo):
				novo.set_pixel(x - deslocar, y, c)
	for k in letras_i:
		var inicio := FIM_DO_NOME - deslocar + 10 + 14 * k
		for y in range(20, 48):
			for i in 8:
				novo.set_pixel(inicio + i, y, img.get_pixel(722 + i, y))
			if y >= 22:
				novo.set_pixel(inicio + 8, y, sombra)
				novo.set_pixel(inicio + 9, y, sombra)
		for y in [48, 49]:
			for i in range(2, 10):
				novo.set_pixel(inicio + i, y, sombra)
	var destino := "res://assets/ui/hud/inimigos/%s/" % id
	var pasta := ProjectSettings.globalize_path(destino)
	DirAccess.make_dir_recursive_absolute(pasta)
	novo.save_png(pasta + id + "_bar_base.png")
	DirAccess.copy_absolute(ProjectSettings.globalize_path(ORIGEM + "andread_hp_fill.png"), pasta + id + "_hp_fill.png")
	var m := FileAccess.get_file_as_string(ORIGEM + "andread_bar_manifest.json")
	m = m.replace("andread_bar_base.png", id + "_bar_base.png").replace("andread_hp_fill.png", id + "_hp_fill.png")
	var f := FileAccess.open(destino + id + "_bar_manifest.json", FileAccess.WRITE)
	f.store_string(m)
	f.close()
	var z := novo.get_region(Rect2i(440, 0, 330, 60))
	z.resize(1320, 240, Image.INTERPOLATE_NEAREST)
	z.save_png("C:/Users/ilust/AppData/Local/Temp/claude/s/350053942870/scratchpad/placa_%d.png" % letras_i)
