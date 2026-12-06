extends SceneTree
## Recorta a sequência de quebra da caixa (sheet 6x2 em ferramentas/originais/cenario/caixa_quebra.png)
## em 12 quadros com a mesma tela, sem os números das células e sem as linhas da grade,
## já na escala da caixa na academia (ela é fixa, então a perspectiva entra aqui).
## Uso: Godot_console.exe --headless --path . -s res://ferramentas/processar_caixa.gd

const ORIGEM := "res://ferramentas/originais/cenario/caixa_quebra.png"
const DESTINO := "res://assets/backgrounds/caixa/caixa_%02d.png"
const COLUNAS := 6
const LINHAS := 2
## Recorte dentro de cada célula (fora dele: número da célula e linhas da grade).
const RECORTE := Rect2i(20, 55, 322, 260)
## Escala final (tamanho na tela na profundidade em que a caixa fica).
const ESCALA := 0.45


func _initialize() -> void:
	var img := Image.load_from_file(ORIGEM)
	img.convert(Image.FORMAT_RGBA8)
	var cw := img.get_width() / float(COLUNAS)
	var ch := img.get_height() / float(LINHAS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/backgrounds/caixa"))
	var w := int(round(RECORTE.size.x * ESCALA))
	var h := int(round(RECORTE.size.y * ESCALA))
	for i in COLUNAS * LINHAS:
		var cx := int((i % COLUNAS) * cw)
		var cy := int((i / COLUNAS) * ch)
		var q := img.get_region(Rect2i(cx + RECORTE.position.x, cy + RECORTE.position.y, RECORTE.size.x, RECORTE.size.y))
		# Fundo quase transparente (ruído) vira transparente de verdade.
		for y in q.get_height():
			for x in q.get_width():
				if q.get_pixel(x, y).a < 0.15:
					q.set_pixel(x, y, Color(0, 0, 0, 0))
		q.resize(w, h, Image.INTERPOLATE_LANCZOS)
		q.save_png(DESTINO % (i + 1))
	print("caixa: %d quadros de %dx%d" % [COLUNAS * LINHAS, w, h])
	quit()
