extends SceneTree
## Gera assets/backgrounds/academia_saco_pendurado.png a partir do saco original
## (ferramentas/originais/cenario/academia_saco.webp), para o saco pendurado no meio do piso:
##   - o saco fica ESCALA vezes maior (está mais perto da câmera que a parede do fundo);
##   - a corrente é esticada até ALTURA_CORRENTE px para continuar chegando ao teto.
## O topo da imagem é o ponto onde a corrente prende no teto (pivô do balanço).
## Rodar: godot --headless --path . -s ferramentas/montar_saco.gd

const ORIGEM := "res://ferramentas/originais/cenario/academia_saco.webp"
const DESTINO := "res://assets/backgrounds/academia_saco_pendurado.png"
## Recorte do saco no original (960x540) e linha onde a corrente acaba (relativa ao recorte).
const RECORTE := Rect2i(447, 39, 49, 264)
const FIM_CORRENTE := 122
const ESCALA := 1.15
const ALTURA_CORRENTE := 162


func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(ORIGEM))
	src.convert(Image.FORMAT_RGBA8)
	var saco := src.get_region(RECORTE)
	var largura := roundi(RECORTE.size.x * ESCALA)

	var corrente := saco.get_region(Rect2i(0, 0, RECORTE.size.x, FIM_CORRENTE))
	corrente.resize(largura, ALTURA_CORRENTE, Image.INTERPOLATE_NEAREST)

	var corpo := saco.get_region(Rect2i(0, FIM_CORRENTE, RECORTE.size.x, RECORTE.size.y - FIM_CORRENTE))
	_redimensionar_premultiplicado(corpo, largura, roundi(corpo.get_height() * ESCALA))

	var out := Image.create_empty(largura, ALTURA_CORRENTE + corpo.get_height(), false, Image.FORMAT_RGBA8)
	out.blit_rect(corrente, Rect2i(Vector2i.ZERO, corrente.get_size()), Vector2i.ZERO)
	out.blend_rect(corpo, Rect2i(Vector2i.ZERO, corpo.get_size()), Vector2i(0, ALTURA_CORRENTE))
	out.save_png(ProjectSettings.globalize_path(DESTINO))
	print("%s %s (pivô x = %.1f)" % [DESTINO, out.get_size(), (471 - RECORTE.position.x) * ESCALA])
	quit()


## Lanczos sem halo escuro nas bordas transparentes.
func _redimensionar_premultiplicado(img: Image, w: int, h: int) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.004:
				img.set_pixel(x, y, Color(clampf(c.r / c.a, 0, 1), clampf(c.g / c.a, 0, 1), clampf(c.b / c.a, 0, 1), c.a))
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
