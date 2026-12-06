extends Node2D
## Academia: troca a Akemi (que fica na cena para editar/testar direto) pelo lutador
## escolhido na seleção (Jogo.lutador_escolhido).

const CENAS_LUTADORES := {
	"AKEMI SATO": "res://scenes/personagens/akemi_sato.tscn",
	"DAVI SILVA": "res://scenes/personagens/davi_silva.tscn",
}

@onready var mundo: Node2D = $Mundo


var pausa: MenuPausa


func _ready() -> void:
	pausa = MenuPausa.new()
	pausa.name = "MenuPausa"
	add_child(pausa)
	pausa.salvar_pedido.connect(_salvar)
	_colocar_lutador()


func _salvar() -> void:
	var j := jogador()
	var ok := Jogo.salvar_jogo({
		"fase": scene_file_path,
		"lutador": Jogo.lutador_escolhido if Jogo.lutador_escolhido != "" else "AKEMI SATO",
		"posicao": [j.position.x, j.position.y] if j else [],
		"olhando_esquerda": j.olhando_esquerda if j else false,
	})
	pausa.mostrar_aviso("GAME SAVED" if ok else "SAVE FAILED", ok)


func _colocar_lutador() -> void:
	var padrao := mundo.get_node_or_null(^"AkemiSato") as Lutador
	var caminho: String = CENAS_LUTADORES.get(Jogo.lutador_escolhido, "")
	if padrao == null or caminho == "" or caminho == padrao.scene_file_path:
		return
	var novo := (load(caminho) as PackedScene).instantiate() as Lutador
	novo.position = padrao.position
	mundo.remove_child(padrao)
	padrao.queue_free()
	mundo.add_child(novo)


## O lutador controlado pelo jogador.
func jogador() -> Lutador:
	for filho in mundo.get_children():
		if filho is Lutador:
			return filho
	return null
