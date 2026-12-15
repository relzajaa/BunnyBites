extends Node

const SAVE_PATH := "user://bunny_bites_save.cfg"

const SCENE_MAIN_MENU := "res://main_menu.tscn"
const SCENE_LEVEL_SELECT := "res://scenes/level_select.tscn"
const SCENE_GAMEPLAY := "res://main.tscn"

const TOTAL_LEVELS := 3

const LEVELS := {
	1: {
		"name": "Level 1",
		"start": Vector2i(4, 3),
		"stars": [Vector2i(3, 2), Vector2i(2, 3), Vector2i(1, 2)],
		"holes": [Vector2i(3, 3)],
		"waters": [Vector2i(2, 1)],
		"carrot": Vector2i(1, 1),
	},
	2: {
		"name": "Level 2",
		"start": Vector2i(0, 3),
		"stars": [Vector2i(0, 1), Vector2i(2, 1), Vector2i(3, 2)],
		"holes": [Vector2i(1, 2)],
		"waters": [Vector2i(2, 2)],
		"carrot": Vector2i(4, 2),
	},
	3: {
		"name": "Level 3",
		"start": Vector2i(2, 3),
		"stars": [Vector2i(1, 3), Vector2i(1, 1), Vector2i(3, 1)],
		"holes": [Vector2i(2, 2)],
		"waters": [Vector2i(3, 2)],
		"carrot": Vector2i(4, 2),
	},
}

var current_level: int = 1
var unlocked_level: int = 1
var level_stars: Dictionary = {1: 0, 2: 0, 3: 0}

var last_result_level: int = 1
var last_result_stars: int = 0
var last_result_lives: int = 3
var last_result_success: bool = false

var sfx_enabled: bool = true
var music_enabled: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_progress()
	apply_audio_settings()


func get_level_config(level_num: int) -> Dictionary:
	var clamped := clampi(level_num, 1, TOTAL_LEVELS)
	return LEVELS[clamped]


func is_level_unlocked(level_num: int) -> bool:
	return level_num >= 1 and level_num <= unlocked_level


func get_best_stars(level_num: int) -> int:
	return int(level_stars.get(level_num, 0))


func has_next_level() -> bool:
	return current_level < TOTAL_LEVELS


func start_level(level_num: int) -> void:
	current_level = clampi(level_num, 1, TOTAL_LEVELS)
	_unpause_and_reset_audio()
	get_tree().change_scene_to_file(SCENE_GAMEPLAY)


func restart_current_level() -> void:
	_unpause_and_reset_audio()
	get_tree().change_scene_to_file(SCENE_GAMEPLAY)


func go_to_next_level() -> void:
	if has_next_level():
		start_level(current_level + 1)
	else:
		go_to_level_select()


func go_to_level_select() -> void:
	_unpause_and_reset_audio()
	get_tree().change_scene_to_file(SCENE_LEVEL_SELECT)


func go_to_main_menu() -> void:
	_unpause_and_reset_audio()
	get_tree().change_scene_to_file(SCENE_MAIN_MENU)


func record_level_completion(level_num: int, stars: int, remaining_lives: int) -> void:
	last_result_level = level_num
	last_result_stars = stars
	last_result_lives = remaining_lives
	last_result_success = true

	var prev_best := get_best_stars(level_num)
	if stars > prev_best:
		level_stars[level_num] = stars

	if level_num >= unlocked_level and level_num < TOTAL_LEVELS:
		unlocked_level = level_num + 1

	save_progress()


func record_level_failure(level_num: int, stars: int, remaining_lives: int) -> void:
	last_result_level = level_num
	last_result_stars = stars
	last_result_lives = remaining_lives
	last_result_success = false


func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	apply_audio_settings()
	save_progress()


func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	apply_audio_settings()
	save_progress()


func apply_audio_settings() -> void:
	var sfx_bus := AudioServer.get_bus_index("SFX")
	if sfx_bus != -1:
		AudioServer.set_bus_mute(sfx_bus, not sfx_enabled)
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus != -1:
		AudioServer.set_bus_mute(music_bus, not music_enabled)


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	for lvl in range(1, TOTAL_LEVELS + 1):
		cfg.set_value("stars", "level_" + str(lvl), get_best_stars(lvl))
	cfg.set_value("audio", "sfx_enabled", sfx_enabled)
	cfg.set_value("audio", "music_enabled", music_enabled)
	cfg.save(SAVE_PATH)


func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	unlocked_level = clampi(int(cfg.get_value("progress", "unlocked_level", 1)), 1, TOTAL_LEVELS)
	for lvl in range(1, TOTAL_LEVELS + 1):
		level_stars[lvl] = clampi(int(cfg.get_value("stars", "level_" + str(lvl), 0)), 0, 3)
	sfx_enabled = bool(cfg.get_value("audio", "sfx_enabled", true))
	music_enabled = bool(cfg.get_value("audio", "music_enabled", true))


func _unpause_and_reset_audio() -> void:
	get_tree().paused = false
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("set_paused"):
		audio.set_paused(false)
