extends CanvasLayer

# ==========================================
# 1. ASSET TOMBOL
# ==========================================

const ICON_START = preload(
    "res://assets/props/IkonMulai.png"
)

const ICON_LEFT = preload(
    "res://assets/props/IkonKiri.png"
)

const ICON_FORWARD = preload(
    "res://assets/props/IkonMaju.png"
)

const ICON_RIGHT = preload(
    "res://assets/props/IkonKanan.png"
)

const ICON_BACKWARD = preload(
    "res://assets/props/IkonMundur.png"
)

const ICON_LEAF = preload(
    "res://assets/props/Props_Daun Kecil_V1.png"
)

const ICON_SETTINGS = preload(
    "res://assets/ui/Btn Settings.png"
)

const COLOR_STAR_ACTIVE = Color("#F5B52E")
const COLOR_HEART_ACTIVE = Color("#E84F68")
const COLOR_INDICATOR_INACTIVE = Color("#CBB597")
const ALPHA_INDICATOR_INACTIVE = 0.45


# ==========================================
# 2. PENGATURAN HUD
# ==========================================

signal pause_requested
signal settings_requested

const MAX_COMMANDS = 7

var commands: Array[String] = []

var slot_buttons: Array[Button] = []
var control_buttons: Array[BaseButton] = []

var is_program_running = false

var arena: Node
var ui_root: Control

var star_value_label: Label
var life_value_label: Label

var star_icons: Array[Label] = []
var heart_icons: Array[Label] = []

var _displayed_stars: int = 0
var _displayed_lives: int = 3

var level_label: Label
var pause_button: Button
var settings_button: TextureButton
var clear_button: Button
var active_command_index: int = -1


# ==========================================
# 3. INITIALIZATION
# ==========================================

func _ready() -> void:

	layer = 10

	arena = get_parent().get_node_or_null("Arena")

	if arena == null:
		push_error("Node Arena tidak ditemukan!")
		return

	build_interface()

	if arena.has_signal("stars_changed"):
		arena.stars_changed.connect(_on_stars_changed)
	if arena.has_signal("lives_changed"):
		arena.lives_changed.connect(_on_lives_changed)

	_sync_stars(arena.collected_stars, _get_max_stars(), false)
	_sync_lives(arena.lives, _get_max_lives(), false)

# ==========================================
# 4. MEMBUAT STYLE PANEL
# ==========================================

func make_style(
	bg_color: Color,
	border_color: Color,
	radius: int = 14
) -> StyleBoxFlat:

	var style = StyleBoxFlat.new()

	style.bg_color = bg_color
	style.border_color = border_color

	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)

	return style


# ==========================================
# 5. ROOT UI
# ==========================================

func build_interface() -> void:

	ui_root = Control.new()
	ui_root.name = "HUDRoot"

	ui_root.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(ui_root)

	build_top_bar()
	build_command_panel()
	build_control_panel()


# ==========================================
# 6. MEMBUAT PANEL
# ==========================================

func create_panel(
	parent: Control,
	panel_position: Vector2,
	panel_size: Vector2
) -> Panel:

	var panel = Panel.new()

	panel.position = panel_position
	panel.size = panel_size

	panel.add_theme_stylebox_override(
		"panel",
		make_style(
			Color("#FFF0D2"),
			Color("#985522"),
			17
		)
	)

	parent.add_child(panel)

	return panel


# ==========================================
# 7. MEMBUAT LABEL
# ==========================================

func create_label(
	parent: Control,
	text_value: String,
	label_position: Vector2,
	label_size: Vector2,
	font_size: int
) -> Label:

	var label = Label.new()

	label.text = text_value
	label.position = label_position
	label.size = label_size

	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	label.add_theme_color_override(
		"font_color",
		Color("#75431F")
	)

	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	parent.add_child(label)

	return label


# ==========================================
# 8. TOP BAR
# ==========================================

func build_top_bar() -> void:

	# LEVEL
	var level_panel = create_panel(
		ui_root,
		Vector2(40, 14),
		Vector2(105, 50)
	)

	var current_lvl := 1
	if arena != null and "level_number" in arena:
		current_lvl = int(arena.level_number)

	level_label = create_label(
		level_panel,
		"Lv. " + str(current_lvl),
		Vector2.ZERO,
		Vector2(105, 50),
		24
	)


	# BINTANG
	var star_panel = create_panel(
		ui_root,
		Vector2(155, 14),
		Vector2(195, 50)
	)

	star_icons.clear()
	for i in range(3):
		var star_icon = create_label(
			star_panel,
			"★",
			Vector2(12 + (i * 36), 0),
			Vector2(36, 50),
			27
		)
		star_icon.pivot_offset = star_icon.size * 0.5
		star_icon.add_theme_color_override("font_color", COLOR_INDICATOR_INACTIVE)
		star_icon.modulate.a = ALPHA_INDICATOR_INACTIVE
		star_icons.append(star_icon)

	star_value_label = create_label(
		star_panel,
		"0/3",
		Vector2(122, 0),
		Vector2(64, 50),
		22
	)


	# NYAWA
	var life_panel = create_panel(
		ui_root,
		Vector2(360, 14),
		Vector2(195, 50)
	)

	heart_icons.clear()
	for i in range(3):
		var heart_icon = create_label(
			life_panel,
			"♥",
			Vector2(12 + (i * 36), 0),
			Vector2(36, 50),
			27
		)
		heart_icon.pivot_offset = heart_icon.size * 0.5
		heart_icon.add_theme_color_override("font_color", COLOR_HEART_ACTIVE)
		heart_icons.append(heart_icon)

	life_value_label = create_label(
		life_panel,
		"3/3",
		Vector2(122, 0),
		Vector2(64, 50),
		22
	)


	# PAUSE (ikon bundar serasi dengan tombol Settings)
	pause_button = Button.new()
	pause_button.name = "BtnPause"
	pause_button.text = ""
	pause_button.position = Vector2(1112, 11)
	pause_button.size = Vector2(56, 56)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pause_button.add_theme_stylebox_override(
		"normal",
		_make_round_style(Color("#FFF5DC"), Color("#75330D"))
	)
	pause_button.add_theme_stylebox_override(
		"hover",
		_make_round_style(Color("#FFE7B8"), Color("#5C2507"))
	)
	pause_button.add_theme_stylebox_override(
		"pressed",
		_make_round_style(Color("#F2D29A"), Color("#5C2507"))
	)
	var bar_style := StyleBoxFlat.new()
	bar_style.bg_color = Color("#8C4012")
	bar_style.set_corner_radius_all(3)
	for bar_x in [19.0, 31.0]:
		var bar := Panel.new()
		bar.position = Vector2(bar_x, 17.0)
		bar.size = Vector2(6.0, 22.0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("panel", bar_style)
		pause_button.add_child(bar)
	pause_button.pressed.connect(_on_pause_pressed)
	ui_root.add_child(pause_button)

	# SETTINGS (ikon gear dari aset UI)
	settings_button = TextureButton.new()
	settings_button.name = "BtnSettings"
	settings_button.texture_normal = ICON_SETTINGS
	settings_button.texture_hover = ICON_SETTINGS
	settings_button.texture_pressed = ICON_SETTINGS
	settings_button.ignore_texture_size = true
	settings_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	settings_button.position = Vector2(1176, 8)
	settings_button.size = Vector2(62, 62)
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	settings_button.pressed.connect(_on_settings_pressed)
	ui_root.add_child(settings_button)


func _make_round_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var s := make_style(bg_color, border_color, 28)
	s.set_border_width_all(4)
	return s


# ==========================================
# 9. PANEL SUSUN PERINTAH
# ==========================================

func build_command_panel() -> void:

	var panel = create_panel(
		ui_root,
		Vector2(700, 128),
		Vector2(260, 472)
	)

	# Dekorasi daun kiri & kanan pada header SUSUN PERINTAH (sesuai mockup Canva)
	var leaf_left := TextureRect.new()
	leaf_left.texture = ICON_LEAF
	leaf_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	leaf_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	leaf_left.position = Vector2(-18, -14)
	leaf_left.size = Vector2(46, 38)
	leaf_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(leaf_left)

	var leaf_right := TextureRect.new()
	leaf_right.texture = ICON_LEAF
	leaf_right.flip_h = true
	leaf_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	leaf_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	leaf_right.position = Vector2(232, -14)
	leaf_right.size = Vector2(46, 38)
	leaf_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(leaf_right)

	# Banner oranye header SUSUN PERINTAH (sesuai mockup Canva)
	var header_banner := Panel.new()
	header_banner.position = Vector2(14, -14)
	header_banner.size = Vector2(232, 46)
	header_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var banner_style := make_style(Color("#E67422"), Color("#70320B"), 18)
	banner_style.set_border_width_all(3)
	header_banner.add_theme_stylebox_override("panel", banner_style)
	panel.add_child(header_banner)

	var header_label := create_label(
		header_banner,
		"SUSUN PERINTAH",
		Vector2.ZERO,
		Vector2(232, 46),
		20
	)
	header_label.add_theme_color_override("font_color", Color.WHITE)
	header_label.add_theme_color_override("font_outline_color", Color("#5C2507"))
	header_label.add_theme_constant_override("outline_size", 4)


	# Membuat 7 slot interaktif
	for i in range(MAX_COMMANDS):

		var slot = Button.new()

		slot.position = Vector2(
			16,
			46 + (i * 58)
		)

		slot.size = Vector2(228, 45)

		slot.text = "Letakkan di sini"

		slot.add_theme_font_size_override(
			"font_size",
			16
		)

		slot.add_theme_color_override(
			"font_color",
			Color("#75431F")
		)

		slot.add_theme_color_override(
			"font_hover_color",
			Color("#A65B26")
		)

		slot.add_theme_color_override(
			"font_disabled_color",
			Color("#5C2D0C")
		)

		slot.add_theme_stylebox_override(
			"normal",
			make_style(
				Color("#FFF9E9"),
				Color("#C78B45"),
				12
			)
		)

		slot.add_theme_stylebox_override(
			"hover",
			make_style(
				Color("#FFE5B7"),
				Color("#A76A32"),
				12
			)
		)

		slot.add_theme_stylebox_override(
			"pressed",
			make_style(
				Color("#F5D49E"),
				Color("#A76A32"),
				12
			)
		)

		slot.focus_mode = Control.FOCUS_NONE

		# Klik slot untuk menghapus perintahnya
		slot.pressed.connect(
			_remove_command_at.bind(i)
		)

		panel.add_child(slot)

		slot_buttons.append(slot)


# ==========================================
# 10. MEMBUAT TOMBOL GAMBAR
# ==========================================

func create_texture_button(
	texture: Texture2D,
	button_position: Vector2,
	button_size: Vector2,
	callback: Callable
) -> TextureButton:

	var button = TextureButton.new()

	button.texture_normal = texture
	button.texture_hover = texture
	button.texture_pressed = texture

	button.ignore_texture_size = true

	button.stretch_mode = (
		TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	)

	button.position = button_position
	button.size = button_size

	button.focus_mode = Control.FOCUS_NONE

	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	button.pressed.connect(callback)

	ui_root.add_child(button)

	control_buttons.append(button)

	return button


# ==========================================
# 11. PANEL KONTROL
# ==========================================

func build_control_panel() -> void:

	create_panel(
		ui_root,
		Vector2(980, 128),
		Vector2(250, 472)
	)

	# MULAI
	var start_btn := create_texture_button(
		ICON_START,
		Vector2(995, 142),
		Vector2(220, 72),
		_run_program
	)
	start_btn.name = "BtnMulai"

	# KIRI
	var left_btn := create_texture_button(
		ICON_LEFT,
		Vector2(995, 222),
		Vector2(220, 68),
		_add_left
	)
	left_btn.name = "BtnKiri"

	# MAJU
	var forward_btn := create_texture_button(
		ICON_FORWARD,
		Vector2(995, 296),
		Vector2(220, 68),
		_add_forward
	)
	forward_btn.name = "BtnMaju"

	# KANAN
	var right_btn := create_texture_button(
		ICON_RIGHT,
		Vector2(995, 370),
		Vector2(220, 68),
		_add_right
	)
	right_btn.name = "BtnKanan"

	# MUNDUR
	var backward_btn := create_texture_button(
		ICON_BACKWARD,
		Vector2(995, 444),
		Vector2(220, 68),
		_add_backward
	)
	backward_btn.name = "BtnMundur"


	# KOSONGKAN PERINTAH
	clear_button = Button.new()
	clear_button.name = "BtnClear"

	clear_button.text = "KOSONGKAN PERINTAH"

	clear_button.position = Vector2(1005, 526)
	clear_button.size = Vector2(210, 43)

	clear_button.add_theme_font_size_override(
		"font_size",
		15
	)

	clear_button.add_theme_stylebox_override(
		"normal",
		make_style(
			Color("#A77B56"),
			Color("#845C3F"),
			8
		)
	)

	clear_button.add_theme_stylebox_override(
		"hover",
		make_style(
			Color("#8F6342"),
			Color("#70482E"),
			8
		)
	)

	clear_button.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	clear_button.pressed.connect(
		_clear_commands
	)

	ui_root.add_child(clear_button)


# ==========================================
# 12. MENAMBAHKAN PERINTAH
# ==========================================

func _play_click() -> void:

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_click"):
		audio.play_click()


func _on_pause_pressed() -> void:

	_play_click()
	pause_requested.emit()


func _on_settings_pressed() -> void:

	_play_click()
	settings_requested.emit()


func _add_left() -> void:

	add_command("KIRI")


func _add_forward() -> void:

	add_command("MAJU")


func _add_right() -> void:

	add_command("KANAN")


func _add_backward() -> void:

	add_command("MUNDUR")


func add_command(command: String) -> void:

	if is_program_running:
		return

	if arena.game_over or arena.level_completed:
		return

	if commands.size() >= MAX_COMMANDS:

		print("Slot perintah sudah penuh!")
		return

	commands.append(command)
	_play_click()

	update_command_slots()

	print("Perintah ditambahkan: ", command)


# ==========================================
# 13. MENGHAPUS PERINTAH TERTENTU
# ==========================================

func _remove_command_at(index: int) -> void:

	if is_program_running:
		return

	if index < 0 or index >= commands.size():
		return

	var removed_command = commands[index]

	commands.remove_at(index)
	_play_click()

	update_command_slots()

	print("Perintah dihapus: ", removed_command)


# ==========================================
# 14. MEMPERBARUI SLOT
# ==========================================

func update_command_slots() -> void:

	for i in range(MAX_COMMANDS):
		var slot := slot_buttons[i]
		var is_active_step := (i == active_command_index)

		if i < commands.size():
			slot.text = str(i + 1) + ".   " + commands[i]
		else:
			slot.text = "Letakkan di sini"

		if is_active_step:
			var active_style := make_style(Color("#FFE082"), Color("#C76314"), 12)
			active_style.set_border_width_all(3)
			slot.add_theme_stylebox_override("normal", active_style)
			slot.add_theme_stylebox_override("disabled", active_style)
		else:
			slot.add_theme_stylebox_override(
				"normal",
				make_style(Color("#FFF9E9"), Color("#C78B45"), 12)
			)
			slot.add_theme_stylebox_override(
				"disabled",
				make_style(Color("#F6ECD4"), Color("#C78B45"), 12)
			)


# ==========================================
# 15. MENJALANKAN ALGORITMA
# ==========================================

func _run_program() -> void:

	if is_program_running:
		return

	if arena.game_over or arena.level_completed:
		return

	if commands.is_empty():

		print("Masukkan perintah terlebih dahulu!")
		return

	_play_click()
	is_program_running = true

	set_buttons_disabled(true)

	print("================================")
	print("       PROGRAM DIMULAI")
	print("================================")

	for idx in range(commands.size()):

		if arena.game_over or arena.level_completed:
			break

		active_command_index = idx
		update_command_slots()

		await arena.move_command(commands[idx])

		refresh_status()

	active_command_index = -1
	update_command_slots()
	print("Program selesai!")

	is_program_running = false

	var finished = (
		arena.game_over
		or arena.level_completed
	)

	set_buttons_disabled(finished)

	refresh_status()


# ==========================================
# 16. MENONAKTIFKAN TOMBOL SAAT EKSEKUSI
# ==========================================

func set_buttons_disabled(disabled: bool) -> void:

	for button in control_buttons:
		button.disabled = disabled

	for slot in slot_buttons:
		slot.disabled = disabled

	clear_button.disabled = disabled


# ==========================================
# 17. MENGHAPUS SEMUA PERINTAH
# ==========================================

func _clear_commands() -> void:

	if is_program_running:
		return
	
	if arena.game_over or arena.level_completed:
		return

	commands.clear()
	_play_click()

	update_command_slots()

	print("Semua perintah berhasil dihapus!")


# ==========================================
# 18. MEMPERBARUI STATUS HUD
# ==========================================

func _get_max_stars() -> int:
	if arena != null and "MAX_STARS" in arena:
		return int(arena.MAX_STARS)
	return star_icons.size()


func _get_max_lives() -> int:
	if arena != null and "MAX_LIVES" in arena:
		return int(arena.MAX_LIVES)
	return heart_icons.size()


func _on_stars_changed(collected: int, max_stars: int) -> void:
	_sync_stars(collected, max_stars, true)


func _on_lives_changed(current_lives: int, max_lives: int) -> void:
	_sync_lives(current_lives, max_lives, true)


func _animate_indicator(icon: Label, gained: bool) -> void:
	if icon.has_meta("feedback_tween"):
		var existing = icon.get_meta("feedback_tween")
		if existing is Tween and existing.is_valid():
			existing.kill()

	icon.scale = Vector2.ONE
	var tween := icon.create_tween()
	icon.set_meta("feedback_tween", tween)

	if gained:
		tween.tween_property(icon, "scale", Vector2(1.38, 1.38), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(icon, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		tween.tween_property(icon, "scale", Vector2(0.7, 0.7), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(icon, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _sync_indicator_group(
	icons: Array[Label],
	value_label: Label,
	current_value: int,
	max_value: int,
	previous_value: int,
	active_color: Color,
	animate: bool
) -> void:
	if value_label == null:
		return

	value_label.text = str(current_value) + "/" + str(max_value)

	for i in range(icons.size()):
		var icon := icons[i]
		var is_active := i < current_value
		icon.add_theme_color_override(
			"font_color",
			active_color if is_active else COLOR_INDICATOR_INACTIVE
		)
		icon.modulate.a = 1.0 if is_active else ALPHA_INDICATOR_INACTIVE

		if animate:
			var was_active := i < previous_value
			if is_active != was_active:
				_animate_indicator(icon, is_active)


func _sync_stars(collected: int, max_stars: int, animate: bool) -> void:
	_sync_indicator_group(
		star_icons,
		star_value_label,
		collected,
		max_stars,
		_displayed_stars,
		COLOR_STAR_ACTIVE,
		animate
	)
	_displayed_stars = collected


func _sync_lives(current_lives: int, max_lives: int, animate: bool) -> void:
	_sync_indicator_group(
		heart_icons,
		life_value_label,
		current_lives,
		max_lives,
		_displayed_lives,
		COLOR_HEART_ACTIVE,
		animate
	)
	_displayed_lives = current_lives


func refresh_status() -> void:

	if arena == null:
		return

	_sync_stars(arena.collected_stars, _get_max_stars(), false)
	_sync_lives(arena.lives, _get_max_lives(), false)
