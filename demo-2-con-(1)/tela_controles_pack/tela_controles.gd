extends Control
## Tela de CONTROLES do jogo.
## A seta (TextureButton "Voltar") leva de volta para a tela inicial.

## Caminho da tela inicial. Pode ser trocado pelo Inspetor sem mexer no código.
@export_file("*.tscn") var cena_tela_inicial: String = "res://tela_inicial.tscn"

## Opcional: se quiser trocar a música nesta tela. Vazio = a música atual continua.
@export var musica_menu: AudioStream

@onready var botao_voltar: TextureButton = %Voltar


func _ready() -> void:
	if musica_menu != null:
		MusicaGlobal.tocar_menu(musica_menu)

	# Conexão: sinal "pressed" da seta -> função que troca de cena
	botao_voltar.pressed.connect(_voltar_para_tela_inicial)
	botao_voltar.grab_focus()  # permite voltar também com Enter


func _unhandled_input(event: InputEvent) -> void:
	# ESC também volta para a tela inicial
	if event.is_action_pressed("ui_cancel"):
		_voltar_para_tela_inicial()


func _voltar_para_tela_inicial() -> void:
	if not ResourceLoader.exists(cena_tela_inicial):
		push_error("Tela inicial não encontrada em: %s (ajuste 'cena_tela_inicial' no Inspetor)" % cena_tela_inicial)
		return
	get_tree().change_scene_to_file(cena_tela_inicial)
