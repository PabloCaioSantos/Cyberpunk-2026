extends Node

@onready var player: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready() -> void:
	add_child(player)
	if AudioServer.get_bus_index("Musica") != -1:
		player.bus = "Musica"

func _reproduzir (stream: AudioStream) -> void:
	if stream == null:
		player.stop()
		player.stream = null
		return
	if player.stream != stream or not player.playing:
		player.stream = stream
		player.play()
func tocar_menu(stream_menu: AudioStream) -> void:
	_reproduzir(stream_menu)
		
func tocar_fase(stream_fase: AudioStream) -> void:
	_reproduzir(stream_fase)
	
func tocar_game_over(stream_game_over: AudioStream) -> void:
	_reproduzir(stream_game_over)

func tocar_vitoria(stream_vitoria: AudioStream) -> void:
	_reproduzir(stream_vitoria)

func parar_musica() -> void:
	player.stop()
