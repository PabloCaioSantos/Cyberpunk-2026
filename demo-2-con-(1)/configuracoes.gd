extends Control
@export var musica_menu: AudioStream
func _ready():
	if musica_menu != null:
		MusicaGlobal.tocar_menu(musica_menu)
	%SliderGeral.value = _ler("Master")
	%SliderMusica.value = _ler("Musica")
	%SliderSFX.value = _ler("SFX")
	%SliderGeral.value_changed.connect(_mudar.bind("Master"))
	%SliderMusica.value_changed.connect(_mudar.bind("Musica"))
	%SliderSFX.value_changed.connect(_mudar.bind("SFX"))
	%Voltar.pressed.connect(func():
		get_tree().change_scene_to_file("res://tela_inicial.tscn"))
		
func _ler(bus: String) -> float:
	return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)))
	
func _mudar(valor: float, bus: String):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(valor))
