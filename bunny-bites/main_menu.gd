extends Control

@export var game_scene: PackedScene

@onready var play_button: TextureButton = $BtnPlay
@onready var settings_button: TextureButton = $TopRightButtons/BtnSettings
@onready var settings_popup: Control = $SettingsPopup


func _ready() -> void:
	if play_button:
		play_button.pressed.connect(_on_play_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_pressed)
	if settings_popup and settings_popup.has_signal("exit_requested"):
		settings_popup.exit_requested.connect(_on_settings_exit_requested)

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("start_bgm"):
		audio.start_bgm()


func _play_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_play_pressed() -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("go_to_level_select"):
		gm.go_to_level_select()
	elif game_scene:
		get_tree().change_scene_to_packed(game_scene)
	else:
		push_warning("Pilih dulu Game Scene di Inspector node MainMenu!")


func _on_settings_pressed() -> void:
	_play_click()
	if settings_popup and settings_popup.has_method("open_popup"):
		settings_popup.open_popup()


func _on_settings_exit_requested() -> void:
	# Pop-up sudah ditutup oleh _on_exit_pressed().
	pass
