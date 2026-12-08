extends Control

@export var titulo: String = "GAME OVER"
@export var musica_vitoria: AudioStream
@export var musica_game_over: AudioStream

@onready var label_titulo = $Titulo
@onready var botao = $BotaoReiniciar

func _ready():
	label_titulo.text = titulo
	botao.pressed.connect(_reiniciar)
	
	var eh_vitoria := titulo.to_lower().contains("vitoria") or scene_file_path.to_lower().contains("vitoria")
	var eh_derrota := titulo.to_lower().contains("over") or scene_file_path.to_lower().contains("over")
	
	if eh_vitoria:
		if musica_vitoria != null:
			MusicaGlobal.tocar_vitoria(musica_vitoria)
	if eh_derrota:
		if musica_game_over != null:
			MusicaGlobal.tocar_game_over(musica_game_over)
	
func _reiniciar():
	GameManager.total_estrelas = 0
	get_tree().change_scene_to_file("res://tela_inicial.tscn")
