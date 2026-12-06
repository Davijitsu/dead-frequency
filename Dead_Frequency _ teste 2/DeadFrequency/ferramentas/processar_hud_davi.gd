extends SceneTree
## Gera o HUD do Davi Silva (moldura "Templo Dourado") em assets/ui/hud/davi/:
##  - hud_base.png: a arte original (2172 de largura) cortada na altura do desenho;
##  - hp/parry/ki_fill.png: os preenchimentos do HUD da Akemi redimensionados para as
##    barras do Davi (mesmas cores, encaixados nos espaços desta moldura);
##  - hud_manifest.json: posições das barras e dos números (medidas na arte original).
## Os dígitos (digits.png) são os mesmos da Akemi (o HUD procura na pasta padrão).
##
## Uso (na pasta do projeto):
##   Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_hud_davi.gd"

const ORIGEM := "res://ferramentas/originais/ui_referencias/hud_davi_original.png"
const PASTA_AKEMI := "res://assets/ui/hud/"
const DESTINO := "res://assets/ui/hud/davi/"
## Altura do desenho (abaixo disso o original é só transparência).
const ALTURA := 364

## Espaço de cada barra na moldura (x, y, largura, altura), medido no original.
const BARRAS := {
	"hp": {"file": "hp_fill.png", "rect": [462, 155, 404, 28]},
	"parry": {"file": "parry_fill.png", "rect": [516, 202, 350, 28]},
	"ki": {"file": "ki_fill.png", "rect": [454, 249, 412, 28]},
}
const NUMEROS := {
	"time": {"center": [1095, 215], "scale": 6},
	"score": {"center": [1582, 191], "scale": 4},
	"combo": {"center": [1998, 191], "scale": 6},
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DESTINO))
	var img := Image.load_from_file(ProjectSettings.globalize_path(ORIGEM))
	img.convert(Image.FORMAT_RGBA8)
	var base := img.get_region(Rect2i(0, 0, img.get_width(), ALTURA))
	# Franja quase transparente vira transparente de verdade (alfa binário, como o resto do HUD).
	for y in base.get_height():
		for x in base.get_width():
			var c := base.get_pixel(x, y)
			if c.a < 0.5:
				base.set_pixel(x, y, Color(0, 0, 0, 0))
			elif c.a < 1.0:
				base.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	base.save_png(ProjectSettings.globalize_path(DESTINO + "hud_base.png"))

	var barras := {}
	for chave: String in BARRAS:
		var b: Dictionary = BARRAS[chave]
		var r: Array = b.rect
		var fill := Image.load_from_file(ProjectSettings.globalize_path(PASTA_AKEMI + b.file))
		fill.convert(Image.FORMAT_RGBA8)
		fill.resize(r[2], r[3], Image.INTERPOLATE_NEAREST)
		fill.save_png(ProjectSettings.globalize_path(DESTINO + b.file))
		barras[chave] = {"file": b.file, "rect": r, "max": 100}

	var manifesto := {"base": "hud_base.png", "digits": "digits.png", "bars": barras, "numbers": NUMEROS}
	var f := FileAccess.open(DESTINO + "hud_manifest.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(manifesto, "  "))
	print("HUD do Davi: %dx%d" % [base.get_width(), base.get_height()])
	quit()
