extends Control

signal resume_requested
signal restart_requested
signal settings_requested
signal main_menu_requested

@onready var resume_button: Button = $PanelBox/BtnResume
@onready var restart_button: Button = $PanelBox/BtnRestart
@onready var settings_button: Button = $PanelBox/BtnSettings
@onready var main_menu_button: Button = $PanelBox/BtnMainMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false

	_apply_button_styles()

	if resume_button:
		resume_button.pressed.connect(_on_resume_pressed)
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_pressed)
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_pressed)


func _make_button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	return s


func _apply_button_styles() -> void:
	var buttons := [resume_button, restart_button, settings_button, main_menu_button]
	for i in range(buttons.size()):
		var btn: Button = buttons[i]
		if btn == null:
			continue
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if btn == main_menu_button:
			btn.add_theme_stylebox_override("normal", _make_button_style(Color("#F05D72"), Color("#8F2638")))
			btn.add_theme_stylebox_override("hover", _make_button_style(Color("#E0495F"), Color("#781D2D")))
			btn.add_theme_stylebox_override("pressed", _make_button_style(Color("#C93A4F"), Color("#781D2D")))
			btn.add_theme_color_override("font_color", Color.WHITE)
		elif btn == resume_button:
			btn.add_theme_stylebox_override("normal", _make_button_style(Color("#69C44B"), Color("#2E6D1B")))
			btn.add_theme_stylebox_override("hover", _make_button_style(Color("#5AB33D"), Color("#235714")))
			btn.add_theme_stylebox_override("pressed", _make_button_style(Color("#4B9C31"), Color("#235714")))
			btn.add_theme_color_override("font_color", Color.WHITE)
		else:
			btn.add_theme_stylebox_override("normal", _make_button_style(Color("#FFF9E9"), Color("#985522")))
			btn.add_theme_stylebox_override("hover", _make_button_style(Color("#FFE5B7"), Color("#7D4418")))
			btn.add_theme_stylebox_override("pressed", _make_button_style(Color("#F5D49E"), Color("#7D4418")))
			btn.add_theme_color_override("font_color", Color("#75431F"))


func open_popup() -> void:
	visible = true
	move_to_front()


func close_popup() -> void:
	visible = false


func _play_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_resume_pressed() -> void:
	_play_click()
	close_popup()
	resume_requested.emit()


func _on_restart_pressed() -> void:
	_play_click()
	close_popup()
	restart_requested.emit()


func _on_settings_pressed() -> void:
	_play_click()
	settings_requested.emit()


func _on_main_menu_pressed() -> void:
	_play_click()
	close_popup()
	main_menu_requested.emit()
