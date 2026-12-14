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


func _on_play_pressed() -> void:
	if game_scene:
		get_tree().change_scene_to_packed(game_scene)
	else:
		push_warning("Pilih dulu Game Scene di Inspector node MainMenu!")


func _on_settings_pressed() -> void:
	if settings_popup and settings_popup.has_method("open_popup"):
		settings_popup.open_popup()


func _on_settings_exit_requested() -> void:
	# Pop-up sudah ditutup oleh _on_exit_pressed().
	# Jika ingin keluar dari aplikasi saat tombol KELUAR ditekan di Main Menu, hapus komentar di bawah:
	# get_tree().quit()
	pass
