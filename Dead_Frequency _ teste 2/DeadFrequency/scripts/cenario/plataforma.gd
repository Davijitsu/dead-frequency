class_name Plataforma
extends StaticBody2D
## Objeto do cenário em que dá para subir pulando (ex.: banco).
## - A colisão no chão (filho CollisionPolygon2D "Colisao") bloqueia quem está no piso.
## - Quem pula acima de `altura_topo` passa por cima dela e, ao cair com os pés dentro
##   da área da colisão, fica em pé lá em cima (ver Lutador._atualizar_plataformas).

## Altura do assento/topo acima do piso, em px na escala 1.0 (a perspectiva do lutador aplica a escala).
@export var altura_topo: float = 66.0
## Área (no chão) onde dá para ficar em pé em cima. Vazio = usa o polígono do filho "Colisao".
@export var area_topo: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	add_to_group(&"plataformas")
	if area_topo.is_empty():
		var c := get_node_or_null(^"Colisao") as CollisionPolygon2D
		if c:
			area_topo = c.polygon


## Os pés (ponto no piso, coordenadas globais) estão dentro da área do topo?
func contem(ponto_global: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(to_local(ponto_global), area_topo)
