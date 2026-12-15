extends Control

const COLOR_STAR_ACTIVE := Color.WHITE
const COLOR_STAR_INACTIVE := Color(0.45, 0.40, 0.35, 0.50)

@onready var gameplay_bg: TextureRect = get_node_or_null("GameplayBG")
@onready var star_1: TextureRect = get_node_or_null("Star1")
@onready var star_2: TextureRect = get_node_or_null("Star2")
@onready var star_3: TextureRect = get_node_or_null("Star3")
@onready var info_label: Label = get_node_or_null("InfoLabel")
@onready var continue_button: TextureButton = get_node_or_null("ContinueButton")
@onready var retry_button: TextureButton = get_node_or_null("RetryButton")
@onready var menu_button: BaseButton = get_node_or_null("MenuButton")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if gameplay_bg:
		gameplay_bg.visible = (get_tree().current_scene == self)

	if get_tree().current_scene == self:
		var gm := get_node_or_null("/root/GameManager")
		if gm:
			show_result(
				int(gm.last_result_level),
				int(gm.last_result_stars),
				int(gm.last_result_lives),
				gm.has_next_level()
			)


func show_result(level_num: int, stars: int, remaining_lives: int, has_next: bool = true) -> void:
	if gameplay_bg:
		gameplay_bg.visible = (get_tree().current_scene == self)

	# Visual order: Star1 (left), Star2 (right), Star3 (center hero star)
	var ordered_stars: Array[TextureRect] = [star_1, star_2, star_3]
	for i in range(ordered_stars.size()):
		var star_node := ordered_stars[i]
		if star_node:
			var earned := i < stars
			star_node.modulate = COLOR_STAR_ACTIVE if earned else COLOR_STAR_INACTIVE

	if info_label:
		info_label.text = "Level %d  •  Bintang: %d/3  •  Nyawa: %d/3" % [level_num, stars, remaining_lives]

	if continue_button:
		continue_button.visible = has_next

	visible = true
	move_to_front()


func _play_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_continue_button_pressed() -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("go_to_next_level"):
		gm.go_to_next_level()
	else:
		get_tree().change_scene_to_file("res://main_menu.tscn")


func _on_retry_button_pressed() -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("restart_current_level"):
		gm.restart_current_level()
	else:
		get_tree().change_scene_to_file("res://main.tscn")


func _on_menu_button_pressed() -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("go_to_main_menu"):
		gm.go_to_main_menu()
	else:
		get_tree().change_scene_to_file("res://main_menu.tscn")
