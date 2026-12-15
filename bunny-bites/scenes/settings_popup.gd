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
	process_mode = Node.PROCESS_MODE_ALWAYS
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
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()
	visible = false
	closed.emit()


func _sync_ui() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm != null:
		sfx_enabled = bool(gm.sfx_enabled)
		music_enabled = bool(gm.music_enabled)
	else:
		var sfx_bus := AudioServer.get_bus_index("SFX")
		var music_bus := AudioServer.get_bus_index("Music")
		if sfx_bus != -1:
			sfx_enabled = not AudioServer.is_bus_mute(sfx_bus)
		if music_bus != -1:
			music_enabled = not AudioServer.is_bus_mute(music_bus)

	if sfx_toggle:
		sfx_toggle.set_pressed_no_signal(sfx_enabled)
		sfx_toggle.texture_normal = TEX_TOGGLE_ON if sfx_enabled else TEX_TOGGLE_OFF
	if music_toggle:
		music_toggle.set_pressed_no_signal(music_enabled)
		music_toggle.texture_normal = TEX_TOGGLE_ON if music_enabled else TEX_TOGGLE_OFF


func _on_sfx_toggled(toggled_on: bool) -> void:
	sfx_enabled = toggled_on
	if sfx_toggle:
		sfx_toggle.texture_normal = TEX_TOGGLE_ON if sfx_enabled else TEX_TOGGLE_OFF
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("set_sfx_enabled"):
		gm.set_sfx_enabled(sfx_enabled)
	else:
		var sfx_bus := AudioServer.get_bus_index("SFX")
		if sfx_bus != -1:
			AudioServer.set_bus_mute(sfx_bus, not sfx_enabled)
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_music_toggled(toggled_on: bool) -> void:
	music_enabled = toggled_on
	if music_toggle:
		music_toggle.texture_normal = TEX_TOGGLE_ON if music_enabled else TEX_TOGGLE_OFF
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("set_music_enabled"):
		gm.set_music_enabled(music_enabled)
	else:
		var music_bus := AudioServer.get_bus_index("Music")
		if music_bus != -1:
			AudioServer.set_bus_mute(music_bus, not music_enabled)
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_exit_pressed() -> void:
	close_popup()
	exit_requested.emit()
