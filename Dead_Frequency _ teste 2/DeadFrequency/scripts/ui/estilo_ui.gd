class_name EstiloUI
## Fontes e cores da interface. As fontes vêm do sistema (Windows) por enquanto;
## para trocar por fontes próprias, aponte as funções para arquivos .ttf em assets/ui/fontes/.

const CREME := Color("e9dcc4")
const CREME_ESCURO := Color("a89a86")
const VERMELHO := Color("d4302a")
const VERMELHO_ESCURO := Color("7a1712")
const LARANJA := Color("e9a35a")
const VERDE := Color("6ee05a")
const VERDE_ESCURO := Color("1f5a1a")
const AMBAR := Color("e0a030")
const CINZA := Color("77706a")
const MOLDURA := Color("6b4a35")
const PAINEL := Color(0.07, 0.04, 0.035, 0.82)

static var _cache := {}


static func _sistema(chave: String, nomes: PackedStringArray, peso: int = 400) -> SystemFont:
	if not _cache.has(chave):
		var f := SystemFont.new()
		f.font_names = nomes
		f.font_weight = peso
		f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		f.hinting = TextServer.HINTING_LIGHT
		_cache[chave] = f
	return _cache[chave]


## Títulos e nomes (condensada e pesada).
static func titulo() -> Font:
	return _sistema("titulo", ["Impact", "Bahnschrift", "Arial Black", "sans-serif"])


## Texto de interface pequeno.
static func interface() -> Font:
	return _sistema("interface", ["Bahnschrift", "Segoe UI", "Arial", "sans-serif"], 600)


## Texto da história (máquina de escrever / terminal).
static func terminal() -> Font:
	return _sistema("terminal", ["Consolas", "Lucida Console", "Courier New", "monospace"])


## Label pronto com fonte, tamanho e cor.
static func label(texto: String, fonte: Font, tamanho: int, cor: Color = CREME) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override(&"font", fonte)
	l.add_theme_font_size_override(&"font_size", tamanho)
	l.add_theme_color_override(&"font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Sombra/contorno escuro para texto sobre imagem.
static func contorno(l: Label, tamanho: int = 4, cor: Color = Color(0, 0, 0, 0.85)) -> void:
	l.add_theme_constant_override(&"outline_size", tamanho)
	l.add_theme_color_override(&"font_outline_color", cor)
