class_name HUD
extends CanvasLayer
## HUD V2: moldura do lutador (Akemi: hud_base.png 2172 × 208; Davi: davi/hud_base.png 2172 × 364) fixo no topo da tela, preenchimentos das
## barras recortados da esquerda para a direita e números desenhados com digits.png.
## Coordenadas e escalas vêm de assets/ui/hud/hud_manifest.json, no espaço nativo 2172 × 208;
## o conjunto inteiro é reduzido proporcionalmente para a largura da tela (nearest-neighbor).
## Só observa um EstadoCombate (fonte única de HP, parry, KI, score, combo e tempo).

const PASTA := "res://assets/ui/hud/"
const MANIFESTO := PASTA + "hud_manifest.json"
const LARGURA_TELA := 960.0

## digits.png: caracteres de 5 × 7 px, passo de 6 px; índice 10 = dois-pontos.
const DIGITO_L := 5
const DIGITO_A := 7
const DIGITO_PASSO := 6
const DOIS_PONTOS := 10

## Largura do HUD na tela (px); a altura segue a proporção do hud_base.png.
@export var largura: float = LARGURA_TELA
## Arcade: mostra o relógio em segundos com 2 dígitos ("99") em vez de MM:SS.
@export var tempo_em_segundos: bool = false
## Duração da interpolação visual das barras (s). O valor lógico muda na hora.
@export var duracao_interpolacao: float = 0.12
## Lutador em jogo: escolhe a moldura (assets/ui/hud/<primeiro nome>/, ex.: "DAVI SILVA" → davi/).
## Sem pasta própria (ou vazio), usa a moldura padrão (Akemi).
@export var lutador: String = ""

var estado: EstadoCombate
var manifesto: Dictionary = {}
## Pasta da moldura em uso (a padrão ou a do lutador).
var pasta := PASTA

var _desenho: Control
var _base: Texture2D
var _digitos: Texture2D
var _barras := {}          # chave -> {textura, rect: Rect2i, max}
var _visual := {}          # chave -> valor desenhado (interpolado)
var _tweens := {}
var _relogio := 0.0
## Último relógio desenhado e se havia pulso: só redesenha quando algo visível muda.
var _tempo_desenhado := ""
var _pulsava := false
var _aviso_parry: Label
var _mensagem: Label
var _tween_parry: Tween

## Barra de vida do inimigo em luta: arte própria de cada inimigo em
## assets/ui/hud/inimigos/<nome>/<nome>_bar_manifest.json (base com retrato e nome +
## preenchimento). Fica à direita, logo abaixo do HUD, na mesma escala de pixel do HUD.
const PASTA_INIMIGOS := "res://assets/ui/hud/inimigos/"
const MARGEM_INIMIGO := 6.0
var _painel_inimigo: Control
var _barra_inimigo := {}        # base, fill, rect, direcao, tamanho
var _nome_atual := ""
var _vida_inimigo := 0.0        # desenhada (interpolada)
var _vida_inimigo_max := 1.0
var _tween_inimigo: Tween
var _escala := 1.0
var _altura_hud := 0.0


func _ready() -> void:
	layer = 10
	pasta = pasta_do_lutador(lutador)
	manifesto = _ler_manifesto()
	_base = _textura(manifesto.get("base", ""))
	_digitos = _textura(manifesto.get("digits", ""))
	var barras: Dictionary = manifesto.get("bars", {})
	for chave in barras:
		var b: Dictionary = barras[chave]
		var r: Array = b.get("rect", [0, 0, 0, 0])
		_barras[chave] = {
			"textura": _textura(b.get("file", "")),
			"rect": Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])),
			"max": float(b.get("max", 100)),
		}
		_visual[chave] = 0.0

	var tamanho := _tamanho_nativo()
	var escala := largura / tamanho.x
	_desenho = Control.new()
	_desenho.name = "HUDV2"
	_desenho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desenho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_desenho.size = tamanho
	_desenho.scale = Vector2(escala, escala)
	_desenho.draw.connect(_desenhar)
	add_child(_desenho)

	var altura := tamanho.y * escala
	_aviso_parry = EstiloUI.label("PERFECT PARRY", EstiloUI.titulo(), 16, Color(0.6, 0.8, 1.0))
	EstiloUI.contorno(_aviso_parry, 4)
	_aviso_parry.position = Vector2(150, altura + 2)
	_aviso_parry.modulate.a = 0.0
	add_child(_aviso_parry)

	_mensagem = EstiloUI.label("", EstiloUI.titulo(), 48, EstiloUI.CREME)
	EstiloUI.contorno(_mensagem, 8)
	_mensagem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mensagem.position = Vector2(0, 220)
	_mensagem.size = Vector2(LARGURA_TELA, 70)
	_mensagem.visible = false
	add_child(_mensagem)

	_escala = escala
	_altura_hud = altura
	_painel_inimigo = Control.new()
	_painel_inimigo.name = "BarraInimigo"
	_painel_inimigo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel_inimigo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_painel_inimigo.scale = Vector2(escala, escala)
	_painel_inimigo.visible = false
	_painel_inimigo.draw.connect(_desenhar_barra_inimigo)
	add_child(_painel_inimigo)


## Liga o HUD a um estado (pode trocar depois).
func observar(novo: EstadoCombate) -> void:
	if estado:
		estado.mudou.disconnect(_atualizar)
		estado.parry_perfeito_feito.disconnect(_mostrar_parry)
		estado.derrota.disconnect(_mostrar_derrota)
		estado.tempo_esgotado.disconnect(_mostrar_tempo_esgotado)
		estado.bonus_concedido.disconnect(_mostrar_bonus)
	estado = novo
	estado.mudou.connect(_atualizar)
	estado.parry_perfeito_feito.connect(_mostrar_parry)
	estado.derrota.connect(_mostrar_derrota)
	estado.tempo_esgotado.connect(_mostrar_tempo_esgotado)
	estado.bonus_concedido.connect(_mostrar_bonus)
	_atualizar(true)


## Valores lógicos atuais de cada barra.
func _valores() -> Dictionary:
	return {"hp": estado.hp, "parry": estado.parry, "ki": estado.ki}


func _atualizar(instantaneo: bool = false) -> void:
	if estado == null:
		return
	var valores := _valores()
	for chave in _barras:
		var alvo := float(valores.get(chave, 0))
		if _tweens.has(chave):
			(_tweens[chave] as Tween).kill()
			_tweens.erase(chave)
		if instantaneo or duracao_interpolacao <= 0.0 or not is_inside_tree() or _visual[chave] == alvo:
			_visual[chave] = alvo
		else:
			var t := create_tween()
			t.tween_method(_definir_visual.bind(chave), _visual[chave], alvo, duracao_interpolacao)
			_tweens[chave] = t
	if not estado.encerrado and not estado.bonus_ja_concedido:
		_mensagem.visible = false
	_desenho.queue_redraw()


func _definir_visual(v: float, chave: String) -> void:
	_visual[chave] = v
	_desenho.queue_redraw()


## Pixels visíveis do preenchimento (0 = vazio, largura do rect = cheio).
static func calcular_corte(largura_rect: int, valor: float, maximo: float) -> int:
	var p := clampf(valor / maximo, 0.0, 1.0) if maximo > 0.0 else 0.0
	return roundi(largura_rect * p)


func corte(chave: String) -> int:
	var b: Dictionary = _barras[chave]
	return HUD.calcular_corte((b.rect as Rect2i).size.x, _visual[chave], b.max)


## Textos dinâmicos (vazio = não desenhar).
func texto_tempo() -> String:
	if estado == null or not estado.tem_relogio():
		return ""   # história / treinamento: sem limite, dígitos ocultos
	var arcade := estado.modo == EstadoCombate.Modo.ARCADE
	var s: int = ceili(estado.tempo) if arcade else floori(estado.tempo)
	if arcade and tempo_em_segundos:
		return "%02d" % clampi(s, 0, 99)
	s = clampi(s, 0, 5999)
	return "%02d:%02d" % [s / 60, s % 60]


func texto_score() -> String:
	return "%08d" % clampi(estado.score, 0, 99999999) if estado else ""


func texto_combo() -> String:
	return "%02d" % clampi(estado.combo, 0, 99) if estado else ""


# --------------------------------------------------------------------------- desenho

func _desenhar() -> void:
	if _base:
		_desenho.draw_texture(_base, Vector2.ZERO)
	if estado == null:
		return
	var onda := (sin(_relogio * TAU * 1.2) + 1.0) / 2.0
	for chave in _barras:
		var b: Dictionary = _barras[chave]
		var tex: Texture2D = b.textura
		var r: Rect2i = b.rect
		var n := corte(chave)
		if tex == null or n <= 0:
			continue
		var cor := Color.WHITE
		if chave == "hp" and estado.hp_critico():
			cor = Color.WHITE.lerp(Color(1, 0.7, 0.7), onda)   # HP crítico: pulso suave
		elif chave == "ki" and estado.ki_maximo():
			cor = Color.WHITE.lerp(Color(1.15, 1.1, 0.95), onda)  # KI máximo: brilho leve
		_desenho.draw_texture_rect_region(tex, Rect2(r.position.x, r.position.y, n, r.size.y),
				Rect2(0, 0, n, r.size.y), cor)
	var cor_tempo := Color(1, 0.45, 0.4) if estado.tempo_critico() else Color.WHITE
	_numero("time", texto_tempo(), cor_tempo)
	_numero("score", texto_score())
	_numero("combo", texto_combo())


func _numero(chave: String, texto: String, cor: Color = Color.WHITE) -> void:
	var n: Dictionary = manifesto.get("numbers", {}).get(chave, {})
	if _digitos == null or n.is_empty() or texto == "":
		return
	var s := int(n.get("scale", 1))
	var centro: Array = n.get("center", [0, 0])
	var esquerda := roundi(float(centro[0]) - (texto.length() * DIGITO_PASSO - 1) * s / 2.0)
	var topo := roundi(float(centro[1]) - DIGITO_A * s / 2.0)
	for i in texto.length():
		var c := texto[i]
		var indice := DOIS_PONTOS if c == ":" else int(c)
		_desenho.draw_texture_rect_region(_digitos,
				Rect2(esquerda + i * DIGITO_PASSO * s, topo, DIGITO_L * s, DIGITO_A * s),
				Rect2(indice * DIGITO_PASSO, 0, DIGITO_L, DIGITO_A), cor)


func _process(delta: float) -> void:
	if estado == null:
		return
	_relogio += delta
	# Pulso (HP crítico / KI máximo) anima todo quadro; fora isso, o relógio só muda
	# uma vez por segundo, então não há por que redesenhar o HUD inteiro a cada quadro.
	var pulsando := estado.hp_critico() or estado.ki_maximo()
	var t := texto_tempo() if estado.tem_relogio() else ""
	if pulsando or _pulsava or t != _tempo_desenhado:
		_tempo_desenhado = t
		_desenho.queue_redraw()
	_pulsava = pulsando


# --------------------------------------------------------------------------- inimigo

## Mostra / atualiza a barra do inimigo em luta. `nome` escolhe a arte
## (assets/ui/hud/inimigos/<nome>/); o nome já vem desenhado nela.
func mostrar_inimigo(nome: String, vida: int, vida_max: int, instantaneo: bool = false) -> void:
	if nome != _nome_atual:
		_carregar_barra_inimigo(nome)
		instantaneo = true
	_vida_inimigo_max = maxf(vida_max, 1)
	_painel_inimigo.visible = not _barra_inimigo.is_empty()
	if _tween_inimigo:
		_tween_inimigo.kill()
	if instantaneo or duracao_interpolacao <= 0.0:
		_vida_inimigo = vida
		_painel_inimigo.queue_redraw()
	else:
		_tween_inimigo = create_tween()
		_tween_inimigo.tween_method(_definir_vida_inimigo, _vida_inimigo, float(vida), duracao_interpolacao)


func _definir_vida_inimigo(v: float) -> void:
	_vida_inimigo = v
	_painel_inimigo.queue_redraw()


func esconder_inimigo() -> void:
	_painel_inimigo.visible = false


## Pixels visíveis do preenchimento do inimigo (espaço da arte).
func vida_inimigo_px() -> int:
	if _barra_inimigo.is_empty():
		return 0
	return HUD.calcular_corte((_barra_inimigo.rect as Rect2i).size.x, _vida_inimigo, _vida_inimigo_max)


func _carregar_barra_inimigo(nome: String) -> void:
	_nome_atual = nome
	_barra_inimigo = {}
	var id := nome.to_lower()
	var pasta_inimigo := PASTA_INIMIGOS + id + "/"
	var caminho := pasta_inimigo + id + "_bar_manifest.json"
	if not FileAccess.file_exists(caminho):
		push_warning("HUD: barra do inimigo não encontrada: %s" % caminho)
		return
	var m = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not m is Dictionary:
		return
	var hp: Dictionary = m.get("bars", {}).get("hp", {})
	var r: Array = hp.get("rect", [0, 0, 0, 0])
	var base := _textura_em(pasta_inimigo, m.get("base", ""))
	var fill := _textura_em(pasta_inimigo, hp.get("file", ""))
	if base == null or fill == null:
		return
	_barra_inimigo = {
		"base": base,
		"fill": fill,
		"rect": Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])),
		"da_direita": hp.get("fill_direction", "left_to_right") == "right_to_left",
	}
	# à direita da tela, logo abaixo do HUD
	var tam := base.get_size() * _escala
	_painel_inimigo.size = base.get_size()
	_painel_inimigo.position = Vector2(roundf(LARGURA_TELA - tam.x - MARGEM_INIMIGO), roundf(_altura_hud) + 2)


func _desenhar_barra_inimigo() -> void:
	if _barra_inimigo.is_empty():
		return
	_painel_inimigo.draw_texture(_barra_inimigo.base, Vector2.ZERO)
	var r: Rect2i = _barra_inimigo.rect
	var n := vida_inimigo_px()
	if n <= 0:
		return
	# right_to_left: a vida fica presa no lado do retrato e esvazia a partir da ponta esquerda
	var sx := r.size.x - n if _barra_inimigo.da_direita else 0
	_painel_inimigo.draw_texture_rect_region(_barra_inimigo.fill,
			Rect2(r.position.x + sx, r.position.y, n, r.size.y), Rect2(sx, 0, n, r.size.y))


# --------------------------------------------------------------------------- avisos

func _mostrar_parry() -> void:
	if _tween_parry:
		_tween_parry.kill()
	_aviso_parry.modulate.a = 1.0
	_tween_parry = create_tween()
	_tween_parry.tween_interval(0.35)
	_tween_parry.tween_property(_aviso_parry, "modulate:a", 0.0, 0.3)


func _mostrar_derrota() -> void:
	_mostrar_mensagem("K.O.", EstiloUI.VERMELHO)


func _mostrar_tempo_esgotado() -> void:
	_mostrar_mensagem("TIME OVER", EstiloUI.VERMELHO)


func _mostrar_bonus(pontos: int) -> void:
	_mostrar_mensagem("TIME BONUS  %d" % pontos, EstiloUI.AMBAR)


func _mostrar_mensagem(texto: String, cor: Color) -> void:
	_mensagem.text = texto
	_mensagem.add_theme_color_override(&"font_color", cor)
	_mensagem.visible = true


# --------------------------------------------------------------------------- arquivos

func _ler_manifesto() -> Dictionary:
	var arquivo := pasta + "hud_manifest.json"
	if not FileAccess.file_exists(arquivo):
		push_warning("HUD: manifesto não encontrado em %s" % arquivo)
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	return d if d is Dictionary else {}


## Procura na pasta da moldura; o que ela não tem (ex.: digits.png) vem da pasta padrão.
func _textura(arquivo: String) -> Texture2D:
	if arquivo != "" and ResourceLoader.exists(pasta.path_join(arquivo)):
		return _textura_em(pasta, arquivo)
	return _textura_em(PASTA, arquivo)


## Pasta da moldura de um lutador ("DAVI SILVA" → assets/ui/hud/davi/), ou a padrão.
static func pasta_do_lutador(nome: String) -> String:
	var slug := nome.strip_edges().get_slice(" ", 0).to_lower()
	if slug != "" and FileAccess.file_exists(PASTA + slug + "/hud_manifest.json"):
		return PASTA + slug + "/"
	return PASTA


func _textura_em(pasta: String, arquivo: String) -> Texture2D:
	if arquivo == "":
		return null
	var caminho := pasta.path_join(arquivo)
	if not ResourceLoader.exists(caminho):
		push_warning("HUD: imagem não encontrada: %s" % caminho)
		return null
	return load(caminho) as Texture2D


func _tamanho_nativo() -> Vector2:
	return _base.get_size() if _base else Vector2(2172, 208)
