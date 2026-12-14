extends Control

signal closed
signal exit_requested

const TEX_TOGGLE_ON := preload("res://assets/ui/Settings/toggle_on.png")
const TEX_TOGGLE_OFF := preload("res://assets/ui/Settings/toggle_off.png")

@onready var close_button: TextureButton = $PanelBox/BtnClose
@onready var sfx_toggle: TextureButton = $PanelBox/BtnSfxToggle
@onready var music_toggle: TextureButton = $PanelBox/BtnMusicToggle
@onready var exit_button: TextureButton = $PanelBox/BtnKeluar

var sfx_enabled: bool = true
var music_enabled: bool = true


func _ready() -> void:
	visible = false
	if close_button:
		close_button.pressed.connect(close_popup)
	if sfx_toggle:
		sfx_toggle.toggle_mode = true
		sfx_toggle.toggled.connect(_on_sfx_toggled)
	if music_toggle:
		music_toggle.toggle_mode = true
		music_toggle.toggled.connect(_on_music_toggled)
	if exit_button:
		exit_button.pressed.connect(_on_exit_pressed)
	_sync_ui()


func open_popup() -> void:
	_sync_ui()
	visible = true
	move_to_front()


func close_popup() -> void:
	visible = false
	closed.emit()


func _sync_ui() -> void:
	var sfx_bus := AudioServer.get_bus_index("SFX")
	var music_bus := AudioServer.get_bus_index("Music")
	if sfx_bus != -1:
		sfx_enabled = not AudioServer.is_bus_mute(sfx_bus)
	if music_bus != -1:
		music_enabled = not AudioServer.is_bus_mute(music_bus)

	if sfx_toggle:
		sfx_toggle.button_pressed = sfx_enabled
		sfx_toggle.texture_normal = TEX_TOGGLE_ON if sfx_enabled else TEX_TOGGLE_OFF
	if music_toggle:
		music_toggle.button_pressed = music_enabled
		music_toggle.texture_normal = TEX_TOGGLE_ON if music_enabled else TEX_TOGGLE_OFF


func _on_sfx_toggled(toggled_on: bool) -> void:
	sfx_enabled = toggled_on
	if sfx_toggle:
		sfx_toggle.texture_normal = TEX_TOGGLE_ON if sfx_enabled else TEX_TOGGLE_OFF
	var sfx_bus := AudioServer.get_bus_index("SFX")
	if sfx_bus != -1:
		AudioServer.set_bus_mute(sfx_bus, not sfx_enabled)


func _on_music_toggled(toggled_on: bool) -> void:
	music_enabled = toggled_on
	if music_toggle:
		music_toggle.texture_normal = TEX_TOGGLE_ON if music_enabled else TEX_TOGGLE_OFF
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus != -1:
		AudioServer.set_bus_mute(music_bus, not music_enabled)


func _on_exit_pressed() -> void:
	close_popup()
	exit_requested.emit()
