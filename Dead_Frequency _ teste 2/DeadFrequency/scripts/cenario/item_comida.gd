class_name ItemComida
extends Node2D
## Comida no chão (ex.: coxinha que sai da caixa quebrada).
## - Origem do nó = ponto do chão embaixo do prato (Y-sort).
## - Sai pulando de onde nasceu e cai a `deslocamento` dali.
## - O jogador pega apertando soco em cima dela; o inimigo pega ao chegar. Chama `comer(item)` em quem pegou
##   (Lutador → HP do jogador; Inimigo → vida dele). Toca o som de comer.
## - Depois de `tempo_para_inimigo` sem ninguém pegar, o inimigo pode vir buscar.
## - Some piscando depois de `tempo_total` (0 = nunca some).

signal comido(por: Node2D)

@export var textura: Texture2D = preload("res://assets/itens/coxinha.png")
## HP que devolve ao jogador (o HP máximo é 100). Nos beat 'em ups, comida pequena
## devolve por volta de 1/4 da barra.
@export var cura: int = 25
## Fração da vida máxima que devolve a um inimigo.
@export_range(0.0, 1.0, 0.01) var cura_inimigo: float = 0.25
## Segundos no chão até o inimigo ir buscar.
@export var tempo_para_inimigo: float = 4.0
@export var tempo_total: float = 0.0
@export var tempo_piscando: float = 2.0
## Distância para pegar (x, profundidade), em px.
@export var alcance: Vector2 = Vector2(42, 16)
@export var deslocamento: Vector2 = Vector2(0, 26)
@export var altura_pulo: float = 70.0
@export var som_comer: AudioStream = preload("res://assets/audio/cenario/comer.mp3")

var tempo_no_chao := 0.0
var pronto := false
var comido_por: Node2D
var _sprite: Sprite2D
var _brilho: Brilho
var _tempo_brilho := 0.0

@export_group("Brilho")
## Pisca/brilha para chamar a atenção do jogador.
@export var brilhar: bool = true
@export var periodo_brilho: float = 0.9
## Quanto o sprite clareia no pico do pulso.
@export var intensidade_brilho: float = 0.45


func _ready() -> void:
	add_to_group(&"itens")
	var sombra := SombraOval.new()
	sombra.tamanho = Vector2(52, 12)
	sombra.cor = Color(0.05, 0.02, 0, 0.4)
	add_child(sombra)
	_sprite = Sprite2D.new()
	_sprite.texture = textura
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if textura:
		_sprite.offset = Vector2(-textura.get_width() * 0.5, -textura.get_height() + 4.0)
	add_child(_sprite)
	_brilho = Brilho.new()
	_brilho.visible = brilhar
	add_child(_brilho)  # na frente: o halo (aditivo) clareia a coxinha
	_saltar()


## Pulo de quando sai da caixa: vai da posição atual até posição + deslocamento.
func _saltar() -> void:
	if deslocamento == Vector2.ZERO or altura_pulo <= 0.0:
		pronto = true
		return
	var inicio := position
	var fim := position + deslocamento
	var t := create_tween()
	t.tween_method(func(p: float) -> void:
		position = inicio.lerp(fim, p)
		_sprite.position.y = -4.0 * altura_pulo * p * (1.0 - p), 0.0, 1.0, 0.45)
	t.tween_property(_sprite, "position:y", -10.0, 0.08)
	t.tween_property(_sprite, "position:y", 0.0, 0.08)
	t.tween_callback(func() -> void: pronto = true)


func _process(delta: float) -> void:
	_tempo_brilho += delta
	if not brilhar or _sprite == null:
		return
	# Pulso de brilho (modulate acima de 1 clareia o sprite).
	var s := 0.5 + 0.5 * sin(_tempo_brilho * TAU / periodo_brilho)
	var k := 1.0 + intensidade_brilho * s
	_sprite.modulate = Color(k, k, k * 0.9)
	_brilho.position = _sprite.position
	_brilho.pulso = s
	_brilho.tempo = _tempo_brilho
	_brilho.queue_redraw()


func _physics_process(delta: float) -> void:
	if not pronto or comido_por:
		return
	tempo_no_chao += delta
	if tempo_total > 0.0:
		var resta := tempo_total - tempo_no_chao
		if resta <= 0.0:
			queue_free()
		elif resta < tempo_piscando:
			visible = int(resta * 10.0) % 2 == 0


## O inimigo pode vir buscar (passou tempo e ninguém pegou).
func disponivel_para_inimigo() -> bool:
	return pronto and comido_por == null and tempo_no_chao >= tempo_para_inimigo


## O jogador pega apertando soco em cima dela (Lutador._pegar_comida).
func pode_ser_pego_por(quem: Node2D) -> bool:
	return pronto and comido_por == null and _alcanca(quem)


func _alcanca(quem: Node2D) -> bool:
	var d := quem.global_position - global_position
	return absf(d.x) <= alcance.x and absf(d.y) <= alcance.y


## Quem pegou come: cura, toca o som e o item some.
func comer_por(quem: Node2D) -> void:
	if comido_por or not pronto:
		return
	comido_por = quem
	if quem.has_method(&"comer"):
		quem.comer(self)
	comido.emit(quem)
	_tocar_som()
	_mostrar_texto(quem)
	queue_free()


## O som fica na cena (o item some na hora).
func _tocar_som() -> void:
	if som_comer == null or get_parent() == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = som_comer
	get_parent().add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _mostrar_texto(quem: Node2D) -> void:
	if get_parent() == null:
		return
	var l := Label.new()
	l.text = "+%d" % (cura if quem is Lutador else roundi(cura_inimigo * 100.0))
	l.add_theme_font_size_override(&"font_size", 22)
	l.add_theme_color_override(&"font_color", Color(0.45, 1.0, 0.4) if quem is Lutador else Color(1.0, 0.45, 0.35))
	l.add_theme_color_override(&"font_outline_color", Color.BLACK)
	l.add_theme_constant_override(&"outline_size", 6)
	l.z_index = 100
	l.position = global_position + Vector2(-20, -110)
	get_parent().add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 40.0, 0.8)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	t.tween_callback(l.queue_free)


## Halo dourado atrás da comida + estrelinhas que piscam em volta.
class Brilho extends Node2D:
	var pulso := 0.0
	var tempo := 0.0
	## Posições das estrelinhas (relativas ao pé do prato) e defasagem de cada uma.
	const ESTRELAS := [Vector2(-22, -50), Vector2(20, -38), Vector2(4, -66), Vector2(-14, -22), Vector2(24, -58)]

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		show_behind_parent = false
		z_index = 0

	func _draw() -> void:
		# Halo: círculos concêntricos bem transparentes (somados = brilho suave).
		var centro := Vector2(0, -28)
		var raio := 30.0 + 6.0 * pulso
		for i in 6:
			var f := float(i) / 6.0
			draw_circle(centro, raio * (1.0 - f * 0.8), Color(1.0, 0.7, 0.2, 0.05 + 0.04 * pulso))
		# Estrelinhas: cada uma acende e apaga na sua vez.
		for i in ESTRELAS.size():
			var fase := fmod(tempo * 1.3 + i * 0.37, 1.0)
			if fase > 0.45:
				continue
			var a := sin(fase / 0.45 * PI)
			_estrela(ESTRELAS[i], 3.0 + 4.0 * a, Color(1.0, 0.95, 0.7, a))

	func _estrela(p: Vector2, r: float, c: Color) -> void:
		var fino := maxf(1.0, r * 0.25)
		draw_rect(Rect2(p.x - r, p.y - fino * 0.5, r * 2.0, fino), c)
		draw_rect(Rect2(p.x - fino * 0.5, p.y - r, fino, r * 2.0), c)
		draw_rect(Rect2(p.x - fino, p.y - fino, fino * 2.0, fino * 2.0), c)
