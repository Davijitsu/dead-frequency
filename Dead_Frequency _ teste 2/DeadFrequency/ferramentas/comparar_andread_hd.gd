extends SceneTree
## Compara o Andread atual com o HD: uma imagem por animação, atual em cima e HD embaixo,
## na escala do jogo, com a linha do chão. Saída: CHARACTER/THUG ANDREAD/hd/comparacao/.
## Uso: Godot_console.exe --headless --path . -s res://ferramentas/comparar_andread_hd.gd

const ANTIGO := "res://assets/characters/andread/andread_frames.tres"
const NOVO := "res://assets/characters/andread/andread_frames_hd.tres"
const FUNDO := Color(0.22, 0.22, 0.26)
const CHAO := Color(0.9, 0.8, 0.2)
const PES_Y := 332


func _initialize() -> void:
	var a: SpriteFrames = load(ANTIGO)
	var b: SpriteFrames = load(NOVO)
	var saida := ProjectSettings.globalize_path("res://").path_join("../../CHARACTER/THUG ANDREAD/hd/comparacao").simplify_path()
	DirAccess.make_dir_recursive_absolute(saida)
	for anim in b.get_animation_names():
		var la := _quadros(a, anim)
		var lb := _quadros(b, anim)
		var caixa := Rect2i()
		for img in la + lb:
			var u := img.get_used_rect()
			if u.size != Vector2i.ZERO:
				caixa = u if caixa.size == Vector2i.ZERO else caixa.merge(u)
		caixa = caixa.grow(6).intersection(Rect2i(Vector2i.ZERO, la[0].get_size()))
		caixa = caixa.merge(Rect2i(caixa.position.x, caixa.position.y, 1, PES_Y + 3 - caixa.position.y))
		var n := maxi(la.size(), lb.size())
		var img := Image.create_empty(caixa.size.x * n, caixa.size.y * 2 + 4, false, Image.FORMAT_RGBA8)
		img.fill(FUNDO)
		for fila in 2:
			var lista: Array[Image] = la if fila == 0 else lb
			var y0 := fila * (caixa.size.y + 4)
			img.fill_rect(Rect2i(0, y0 + PES_Y - caixa.position.y, img.get_width(), 1), CHAO)
			for i in lista.size():
				img.blend_rect(lista[i], caixa, Vector2i(i * caixa.size.x, y0))
		img.save_png(saida.path_join("%s.png" % anim))
		print("%-11s atual %2d | hd %2d" % [anim, la.size(), lb.size()])
	quit()


func _quadros(sf: SpriteFrames, anim: StringName) -> Array[Image]:
	var lista: Array[Image] = []
	for i in sf.get_frame_count(anim):
		var img := sf.get_frame_texture(anim, i).get_image()
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		lista.append(img)
	return lista
