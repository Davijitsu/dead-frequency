extends Node
## Autoload "Trilha": música e som ambiente de cada parte do jogo.
## - Cada cena tem uma lista de músicas (tocadas em sequência, em loop) e, se chove,
##   o som de chuva por baixo. Trocar de cena faz crossfade; se a música é a mesma,
##   ela continua sem recomeçar.
## - Volumes baixos de propósito: a música não pode competir com golpes e vozes.

const PASTA := "res://assets/audio/musica/"
const CHUVA := "res://assets/audio/ambiente/chuva.wav"

## Cena → músicas (em ordem) e se chove.
const PARTES := {
	"res://scenes/ui/menu_principal.tscn": {"musicas": ["first_step.mp3"], "chuva": true},
	"res://scenes/ui/selecao_personagem.tscn": {"musicas": ["first_step.mp3"], "chuva": true},
	"res://scenes/ui/historia.tscn": {"musicas": ["first_step_2.mp3"], "chuva": true},
	"res://scenes/main/academia.tscn": {"musicas": ["golden_hour_dojo.mp3", "sunlit_dojo.mp3"], "chuva": false},
}

## Volume da música (dB). 0 = volume original do arquivo.
@export var volume_musica_db: float = -13.0
## Volume da chuva (dB).
@export var volume_chuva_db: float = -9.0
## Segundos do crossfade.
@export var tempo_fade: float = 1.2

const SILENCIO_DB := -60.0

var _musica: AudioStreamPlayer   # tocando agora
var _musica_saindo: AudioStreamPlayer
var _chuva: AudioStreamPlayer
var _lista: Array = []
var _faixa := 0
var _parte := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # continua no menu de pausa
	_musica = _criar(&"Musica")
	_musica_saindo = _criar(&"MusicaSaindo")
	_chuva = _criar(&"Chuva")
	_musica.finished.connect(_proxima_faixa)
	var jogo := get_node_or_null(^"/root/Jogo")
	if jogo:
		jogo.cena_saindo.connect(tocar_parte)
	_iniciar.call_deferred()


func _iniciar() -> void:
	var cena := get_tree().current_scene
	if cena:
		tocar_parte(cena.scene_file_path)


func _criar(nome: StringName) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = nome
	p.volume_db = SILENCIO_DB
	add_child(p)
	return p


## Toca a trilha da cena `caminho` (sem trilha definida = mantém a atual).
func tocar_parte(caminho: String) -> void:
	if not PARTES.has(caminho):
		return
	_parte = caminho
	var p: Dictionary = PARTES[caminho]
	var lista: Array = p.musicas
	if lista != _lista:
		var atual := _musica.stream.resource_path.get_file() if _musica.stream else ""
		_lista = lista
		var i := lista.find(atual)
		if i == -1 or not _musica.playing:
			_faixa = 0
			_trocar_musica(_carregar(lista[0]))
		else:
			_faixa = i  # a mesma música continua na nova parte
	_ajustar_chuva(bool(p.chuva))


func parte_atual() -> String:
	return _parte


func _carregar(arquivo: String) -> AudioStream:
	var s := load(PASTA + arquivo) as AudioStream
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = false  # o loop é da lista (finished → próxima)
	return s


func _proxima_faixa() -> void:
	if _lista.is_empty():
		return
	_faixa = (_faixa + 1) % _lista.size()
	_musica.stream = _carregar(_lista[_faixa])
	_musica.play()


## Crossfade: a atual vai para o tocador "saindo" e abaixa; a nova sobe.
func _trocar_musica(nova: AudioStream) -> void:
	if _musica.playing:
		var tmp := _musica_saindo
		_musica_saindo = _musica
		_musica = tmp
		_musica_saindo.finished.disconnect(_proxima_faixa)
		_musica.finished.connect(_proxima_faixa)
		_fade(_musica_saindo, SILENCIO_DB, true)
	_musica.stream = nova
	_musica.volume_db = SILENCIO_DB
	_musica.play()
	_fade(_musica, volume_musica_db)


func _ajustar_chuva(chove: bool) -> void:
	if chove:
		if not _chuva.playing:
			var s := load(CHUVA) as AudioStream
			if s is AudioStreamWAV:
				var w := s as AudioStreamWAV
				w.loop_mode = AudioStreamWAV.LOOP_FORWARD
				w.loop_begin = 0
				w.loop_end = int(w.get_length() * w.mix_rate)
			_chuva.stream = s
			_chuva.volume_db = SILENCIO_DB
			_chuva.play()
		_fade(_chuva, volume_chuva_db)
	elif _chuva.playing:
		_fade(_chuva, SILENCIO_DB, true)


func _fade(p: AudioStreamPlayer, alvo_db: float, parar := false) -> void:
	var t := create_tween()
	t.tween_property(p, "volume_db", alvo_db, tempo_fade).set_trans(Tween.TRANS_SINE)
	if parar:
		t.tween_callback(p.stop)
