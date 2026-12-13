extends Control

@export var game_scene: PackedScene
@export var settings_scene: PackedScene

var music_enabled: bool = true
var sfx_enabled: bool = true

@onready var play_button: TextureButton = $BtnPlay
@onready var music_button: TextureButton = $TopRightButtons/BtnMusic
@onready var sound_button: TextureButton = $TopRightButtons/BtnSound
@onready var settings_button: TextureButton = $TopRightButtons/BtnSettings

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	music_button.pressed.connect(_on_music_pressed)
	sound_button.pressed.connect(_on_sound_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

func _on_play_pressed() -> void:
	if game_scene != null:
		get_tree().change_scene_to_packed(game_scene)
	else:
		push_warning("Pilih dulu Game Scene di Inspector node MainMenu!")

func _on_music_pressed() -> void:
	music_enabled = not music_enabled
	var bus_idx := AudioServer.get_bus_index("Music")
	if bus_idx != -1:
		AudioServer.set_bus_mute(bus_idx, not music_enabled)
	music_button.modulate = Color.WHITE if music_enabled else Color(0.6, 0.6, 0.6, 1.0)

func _on_sound_pressed() -> void:
	sfx_enabled = not sfx_enabled
	var bus_idx := AudioServer.get_bus_index("SFX")
	if bus_idx != -1:
		AudioServer.set_bus_mute(bus_idx, not sfx_enabled)
	sound_button.modulate = Color.WHITE if sfx_enabled else Color(0.6, 0.6, 0.6, 1.0)

func _on_settings_pressed() -> void:
	if settings_scene != null:
		get_tree().change_scene_to_packed(settings_scene)
	else:
		print("Tombol pengaturan diklik")
