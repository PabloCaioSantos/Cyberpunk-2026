extends Control

const CREDITOS = "Personagem: [ansimuz] - [Creative Commons Zero v1.0 Universal]
Boss: [ansimuz] - [Free for commercial projects]
HUD: [Pupkin Assets] - [asset pack can be used.] e [Basic Pixel Health bar and Scroll bar] - [BDragon1727] - [Free to use on non-commercial games]
Cenários: [ansimuz] - [Free for commercial projects]
Efeitos sonoros: [Chequered Ink] - [Creative Commons CC0] Músicas: [David KBD] - [CC By 4.0]
Itens: [BDragon1727] - [Free to use on non-commercial games]"

@onready var label_creditos = $Creditos
@export var musica_menu: AudioStream
	
func _ready():
	if musica_menu != null:
		MusicaGlobal.tocar_menu(musica_menu)
	label_creditos.text = CREDITOS
	%Voltar.pressed.connect(func():
		get_tree().change_scene_to_file("res://tela_inicial.tscn"))
	
