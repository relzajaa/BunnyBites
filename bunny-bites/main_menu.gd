extends Control

@export var game_scene: PackedScene

@onready var play_button: TextureButton = $BtnPlay
@onready var music_button: TextureButton = get_node_or_null("TopRightButtons/BtnMusic")
@onready var sound_button: TextureButton = get_node_or_null("TopRightButtons/BtnSound")
@onready var settings_button: TextureButton = $TopRightButtons/BtnSettings
@onready var settings_popup: Control = $SettingsPopup


func _ready() -> void:
	if play_button:
		play_button.pressed.connect(_on_play_pressed)
	if music_button:
		music_button.pressed.connect(_on_music_pressed)
	if sound_button:
		sound_button.pressed.connect(_on_sound_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_pressed)
	if settings_popup:
		if settings_popup.has_signal("exit_requested"):
			settings_popup.exit_requested.connect(_on_settings_exit_requested)
		if settings_popup.has_signal("closed"):
			settings_popup.closed.connect(_sync_audio_buttons)

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("start_bgm"):
		audio.start_bgm()

	_sync_audio_buttons()


func _sync_audio_buttons() -> void:
	var gm := get_node_or_null("/root/GameManager")
	var music_on := true
	var sfx_on := true
	if gm != null:
		music_on = bool(gm.music_enabled)
		sfx_on = bool(gm.sfx_enabled)
	if music_button:
		music_button.modulate = Color.WHITE if music_on else Color(0.55, 0.55, 0.55, 0.75)
	if sound_button:
		sound_button.modulate = Color.WHITE if sfx_on else Color(0.55, 0.55, 0.55, 0.75)


func _play_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_music_pressed() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("set_music_enabled"):
		gm.set_music_enabled(not bool(gm.music_enabled))
	_play_click()
	_sync_audio_buttons()


func _on_sound_pressed() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("set_sfx_enabled"):
		gm.set_sfx_enabled(not bool(gm.sfx_enabled))
	_play_click()
	_sync_audio_buttons()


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
