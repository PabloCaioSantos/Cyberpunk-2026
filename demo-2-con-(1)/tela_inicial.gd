extends Control

@export var musica_menu: AudioStream

func _ready():
	if musica_menu != null:
		MusicaGlobal.tocar_menu(musica_menu)
	%Iniciar.pressed.connect(func():
		get_tree().change_scene_to_file("res://fase_0.tscn"))
	%Comandos.pressed.connect(func():
		get_tree().change_scene_to_file("res://tela_controles.tscn"))
	%Configuracoes.pressed.connect(func():
		get_tree().change_scene_to_file("res://configuracoes.tscn"))
	%Creditos.pressed.connect(func():
		get_tree().change_scene_to_file("res://creditos.tscn"))
	%Iniciar.grab_focus()
