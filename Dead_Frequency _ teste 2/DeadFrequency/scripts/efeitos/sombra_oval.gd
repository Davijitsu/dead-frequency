@tool
class_name SombraOval
extends Node2D
## Sombra oval desenhada por código, centralizada na origem do nó (pés da personagem).
## No modo "pixelado" ela é desenhada linha a linha para combinar com a pixel art.

## Largura e altura da sombra, em pixels.
@export var tamanho: Vector2 = Vector2(30, 10):
	set(valor):
		tamanho = valor
		queue_redraw()

## Cor e transparência da sombra.
@export var cor: Color = Color(0, 0, 0, 0.35):
	set(valor):
		cor = valor
		queue_redraw()

## Desenha em degraus de 1 px (bordas duras, estilo pixel art).
@export var pixelado: bool = true:
	set(valor):
		pixelado = valor
		queue_redraw()


func _draw() -> void:
	var rx := tamanho.x * 0.5
	var ry := tamanho.y * 0.5
	if rx <= 0.0 or ry <= 0.0:
		return

	if pixelado:
		var linhas := int(ceil(ry))
		for y in range(-linhas, linhas):
			var yc := y + 0.5
			var t := 1.0 - (yc * yc) / (ry * ry)
			if t <= 0.0:
				continue
			var meia := roundf(rx * sqrt(t))
			if meia > 0.0:
				draw_rect(Rect2(-meia, y, meia * 2.0, 1.0), cor)
	else:
		var pontos := PackedVector2Array()
		for i in 32:
			var a := TAU * i / 32.0
			pontos.append(Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pontos, cor)
