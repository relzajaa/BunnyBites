extends CanvasLayer

@onready var arena: Node = get_parent().get_node_or_null("Arena")
@onready var hud: Node = get_parent().get_node_or_null("HUD")

@onready var pause_popup: Control = $PausePopup
@onready var settings_popup: Control = $SettingsPopup
@onready var result_success: Control = $LevelResultSuccess
@onready var result_failed: Control = $LevelResultFailed

var _result_shown: bool = false
var _opened_settings_from_pause: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20

	if pause_popup:
		pause_popup.visible = false
		if pause_popup.has_signal("resume_requested"):
			pause_popup.resume_requested.connect(_on_resume_requested)
		if pause_popup.has_signal("restart_requested"):
			pause_popup.restart_requested.connect(_on_restart_requested)
		if pause_popup.has_signal("settings_requested"):
			pause_popup.settings_requested.connect(_on_settings_requested)
		if pause_popup.has_signal("main_menu_requested"):
			pause_popup.main_menu_requested.connect(_on_main_menu_requested)

	if settings_popup:
		settings_popup.visible = false
		if settings_popup.has_signal("closed"):
			settings_popup.closed.connect(_on_settings_closed)

	if result_success:
		result_success.visible = false
	if result_failed:
		result_failed.visible = false

	if hud:
		if hud.has_signal("pause_requested"):
			hud.pause_requested.connect(_on_pause_requested)
		if hud.has_signal("settings_requested"):
			hud.settings_requested.connect(_on_hud_settings_requested)

	if arena:
		if arena.has_signal("level_won"):
			arena.level_won.connect(_on_level_won)
		if arena.has_signal("level_failed"):
			arena.level_failed.connect(_on_level_failed)

	var audio := get_node_or_null("/root/AudioManager")
	if audio:
		if audio.has_method("set_paused"):
			audio.set_paused(false)
		if audio.has_method("start_bgm"):
			audio.start_bgm()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _result_shown:
		return

	get_viewport().set_input_as_handled()

	if settings_popup and settings_popup.visible:
		if settings_popup.has_method("close_popup"):
			settings_popup.close_popup()
		return

	if get_tree().paused:
		_resume_game()
	else:
		_pause_game()


func _pause_game() -> void:
	if _result_shown or get_tree().paused:
		return
	get_tree().paused = true
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("set_paused"):
		audio.set_paused(true)
	if pause_popup and pause_popup.has_method("open_popup"):
		pause_popup.open_popup()


func _resume_game() -> void:
	if pause_popup and pause_popup.has_method("close_popup"):
		pause_popup.close_popup()
	get_tree().paused = false
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("set_paused"):
		audio.set_paused(false)


func _on_pause_requested() -> void:
	_pause_game()


func _on_resume_requested() -> void:
	_resume_game()


func _on_restart_requested() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("restart_current_level"):
		gm.restart_current_level()
	else:
		get_tree().paused = false
		get_tree().reload_current_scene()


func _on_settings_requested() -> void:
	_opened_settings_from_pause = true
	if settings_popup and settings_popup.has_method("open_popup"):
		settings_popup.open_popup()


func _on_hud_settings_requested() -> void:
	if _result_shown or get_tree().paused:
		return
	_opened_settings_from_pause = false
	get_tree().paused = true
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("set_paused"):
		audio.set_paused(true)
	if settings_popup and settings_popup.has_method("open_popup"):
		settings_popup.open_popup()


func _on_settings_closed() -> void:
	if _result_shown:
		return
	if _opened_settings_from_pause:
		if get_tree().paused and pause_popup and pause_popup.has_method("open_popup"):
			pause_popup.open_popup()
	else:
		get_tree().paused = false
		var audio := get_node_or_null("/root/AudioManager")
		if audio and audio.has_method("set_paused"):
			audio.set_paused(false)


func _on_main_menu_requested() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("go_to_main_menu"):
		gm.go_to_main_menu()
	else:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://main_menu.tscn")


func _on_level_won(level_num: int, stars: int, remaining_lives: int) -> void:
	if _result_shown:
		return
	_result_shown = true

	if pause_popup and pause_popup.visible:
		pause_popup.visible = false
	if settings_popup and settings_popup.visible:
		settings_popup.visible = false
	if hud and hud.has_method("set_buttons_disabled"):
		hud.set_buttons_disabled(true)

	get_tree().paused = true

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_win"):
		audio.play_win()

	var has_next := false
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("has_next_level"):
		has_next = gm.has_next_level()

	if result_success and result_success.has_method("show_result"):
		result_success.show_result(level_num, stars, remaining_lives, has_next)


func _on_level_failed(level_num: int, stars: int, remaining_lives: int) -> void:
	if _result_shown:
		return
	_result_shown = true

	if pause_popup and pause_popup.visible:
		pause_popup.visible = false
	if settings_popup and settings_popup.visible:
		settings_popup.visible = false
	if hud and hud.has_method("set_buttons_disabled"):
		hud.set_buttons_disabled(true)

	get_tree().paused = true

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_lose"):
		audio.play_lose()

	if result_failed and result_failed.has_method("show_result"):
		result_failed.show_result(level_num, stars, remaining_lives)
