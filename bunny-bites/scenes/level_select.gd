extends Control

const TEX_STAR := preload("res://assets/props/Bintang.png")

@onready var back_button: TextureButton = $BtnBack
@onready var settings_button: TextureButton = $BtnSettings
@onready var settings_popup: Control = $SettingsPopup
@onready var cards_container: HBoxContainer = $LevelCards


func _ready() -> void:
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_pressed)

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("start_bgm"):
		audio.start_bgm()

	_populate_levels()


func _make_style(bg: Color, border: Color, radius: int = 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	return s


func _populate_levels() -> void:
	for child in cards_container.get_children():
		child.queue_free()

	var gm := get_node_or_null("/root/GameManager")
	var total := 3
	if gm != null:
		total = int(gm.TOTAL_LEVELS)

	for lvl in range(1, total + 1):
		var unlocked := true
		var best_stars := 0
		if gm != null:
			unlocked = gm.is_level_unlocked(lvl)
			best_stars = gm.get_best_stars(lvl)

		var card := Panel.new()
		card.custom_minimum_size = Vector2(240, 290)
		card.add_theme_stylebox_override(
			"panel",
			_make_style(
				Color("#FFF5DD") if unlocked else Color("#E3D6C1"),
				Color("#985522") if unlocked else Color("#8B7B65"),
				20
			)
		)
		cards_container.add_child(card)

		var title := Label.new()
		title.text = "LEVEL " + str(lvl)
		title.position = Vector2(15, 22)
		title.size = Vector2(210, 46)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 30)
		title.add_theme_color_override("font_color", Color("#75431F") if unlocked else Color("#7A6E5E"))
		card.add_child(title)

		var stars_row := HBoxContainer.new()
		stars_row.position = Vector2(30, 88)
		stars_row.size = Vector2(180, 62)
		stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
		stars_row.add_theme_constant_override("separation", 8)
		card.add_child(stars_row)

		for s in range(3):
			var star_rect := TextureRect.new()
			star_rect.texture = TEX_STAR
			star_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_rect.custom_minimum_size = Vector2(48, 48)
			if s < best_stars:
				star_rect.modulate = Color.WHITE
			else:
				star_rect.modulate = Color(0.45, 0.40, 0.35, 0.45)
			stars_row.add_child(star_rect)

		var status_lbl := Label.new()
		status_lbl.position = Vector2(20, 160)
		status_lbl.size = Vector2(200, 32)
		status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_lbl.add_theme_font_size_override("font_size", 17)
		status_lbl.add_theme_color_override("font_color", Color("#8C592C"))
		status_lbl.text = ("Bintang: %d/3" % best_stars) if unlocked else "Terkunci"
		card.add_child(status_lbl)

		var play_btn := Button.new()
		play_btn.name = "BtnLevel" + str(lvl)
		play_btn.text = "MAIN" if unlocked else "TERKUNCI"
		play_btn.disabled = not unlocked
		play_btn.position = Vector2(35, 210)
		play_btn.size = Vector2(170, 52)
		play_btn.focus_mode = Control.FOCUS_NONE
		play_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
		play_btn.add_theme_font_size_override("font_size", 22)
		if unlocked:
			play_btn.add_theme_stylebox_override("normal", _make_style(Color("#69C44B"), Color("#2E6D1B"), 14))
			play_btn.add_theme_stylebox_override("hover", _make_style(Color("#5AB33D"), Color("#235714"), 14))
			play_btn.add_theme_stylebox_override("pressed", _make_style(Color("#4B9C31"), Color("#235714"), 14))
			play_btn.add_theme_color_override("font_color", Color.WHITE)
		else:
			play_btn.add_theme_stylebox_override("disabled", _make_style(Color("#B8AA96"), Color("#8A7D6B"), 14))
			play_btn.add_theme_color_override("font_disabled_color", Color("#5C5347"))
		play_btn.pressed.connect(_on_level_pressed.bind(lvl))
		card.add_child(play_btn)


func _play_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_level_pressed(level_num: int) -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("start_level"):
		gm.start_level(level_num)
	else:
		get_tree().change_scene_to_file("res://main.tscn")


func _on_back_pressed() -> void:
	_play_click()
	var gm := get_node_or_null("/root/GameManager")
	if gm and gm.has_method("go_to_main_menu"):
		gm.go_to_main_menu()
	else:
		get_tree().change_scene_to_file("res://main_menu.tscn")


func _on_settings_pressed() -> void:
	_play_click()
	if settings_popup and settings_popup.has_method("open_popup"):
		settings_popup.open_popup()
