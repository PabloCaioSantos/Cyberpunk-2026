extends Control


@export_file("*.tscn") var cena_tela_inicial: String = "res://tela_inicial.tscn"

@export var musica_menu: AudioStream

func _ready() -> void:
	if musica_menu != null:
		MusicaGlobal.tocar_menu(musica_menu)
	%Voltar.pressed.connect(func():
		get_tree().change_scene_to_file("res://tela_inicial.tscn"))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_voltar_para_tela_inicial()


func _voltar_para_tela_inicial() -> void:
	if not ResourceLoader.exists(cena_tela_inicial):
		push_error("Tela inicial não encontrada em: %s (ajuste 'cena_tela_inicial' no Inspetor)" % cena_tela_inicial)
		return
	get_tree().change_scene_to_file(cena_tela_inicial)
