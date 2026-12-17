extends Node2D

# ==========================================
# 1. PENGATURAN GRID
# ==========================================

const GRID_COLUMNS = 5
const GRID_ROWS = 4

# Titik tengah kotak pertama (kiri atas)
const GRID_ORIGIN = Vector2(155, 212)

# Jarak antar kotak
const CELL_STEP = Vector2(105, 105)

# Posisi awal kelinci
const START_CELL = Vector2i(4, 3)

# Posisi objek dalam grid
const STAR_1_CELL = Vector2i(3, 2)
const STAR_2_CELL = Vector2i(2, 3)
const STAR_3_CELL = Vector2i(1, 2)

const HOLE_CELL = Vector2i(3, 3)
const WATER_CELL = Vector2i(2, 1)

const CARROT_CELL = Vector2i(1, 1)

const MAX_LIVES: int = 3
const MAX_STARS: int = 3


# ==========================================
# 2. SIGNAL & VARIABEL PERMAINAN
# ==========================================

signal lives_changed(current_lives: int, max_lives: int)
signal stars_changed(collected: int, max_stars: int)
signal commands_reset_requested
signal level_won(level_num: int, stars: int, remaining_lives: int)
signal level_failed(level_num: int, stars: int, remaining_lives: int)

var level_number: int = 1
var start_cell: Vector2i = START_CELL
var star_cells: Array[Vector2i] = [STAR_1_CELL, STAR_2_CELL, STAR_3_CELL]
var hole_cells: Array[Vector2i] = [HOLE_CELL]
var water_cells: Array[Vector2i] = [WATER_CELL]
var carrot_cell: Vector2i = CARROT_CELL

var current_cell: Vector2i = START_CELL

var lives: int = MAX_LIVES:
	set(value):
		var clamped := clampi(value, 0, MAX_LIVES)
		if lives != clamped:
			lives = clamped
			lives_changed.emit(lives, MAX_LIVES)

var collected_stars: int = 0:
	set(value):
		var clamped := clampi(value, 0, MAX_STARS)
		if collected_stars != clamped:
			collected_stars = clamped
			stars_changed.emit(collected_stars, MAX_STARS)

var is_executing: bool = false
var game_over: bool = false
var level_completed: bool = false
var _result_emitted: bool = false


# ==========================================
# 3. MENGHUBUNGKAN NODE
# ==========================================

@onready var bunny: Node2D = $Bunny

@onready var star_1: Sprite2D = $Props/Star1
@onready var star_2: Sprite2D = $Props/Star2
@onready var star_3: Sprite2D = $Props/Star3

@onready var hole: Sprite2D = $Props/Hole
@onready var water: Sprite2D = $Props/WaterHole
@onready var carrot: Sprite2D = $Props/Carrot


# ==========================================
# 4. MEMULAI PERMAINAN
# ==========================================

func _ready() -> void:

	_load_level_data()

	current_cell = start_cell

	bunny.position = cell_to_position(start_cell)
	bunny.z_index = 5

	bunny.set_idle_direction("MAJU")

	place_props()

	print("================================")
	print("       BUNNY BITES - LEVEL ", level_number)
	print("================================")

	show_status()


func _load_level_data() -> void:

	var gm := get_node_or_null("/root/GameManager")
	if gm == null or not gm.has_method("get_level_config"):
		return

	level_number = int(gm.current_level)
	var cfg: Dictionary = gm.get_level_config(level_number)

	start_cell = cfg.get("start", START_CELL)

	var cfg_stars: Array = cfg.get("stars", [STAR_1_CELL, STAR_2_CELL, STAR_3_CELL])
	star_cells.clear()
	for cell in cfg_stars:
		star_cells.append(cell)

	var cfg_holes: Array = cfg.get("holes", [HOLE_CELL])
	hole_cells.clear()
	for cell in cfg_holes:
		hole_cells.append(cell)

	var cfg_waters: Array = cfg.get("waters", [WATER_CELL])
	water_cells.clear()
	for cell in cfg_waters:
		water_cells.append(cell)

	carrot_cell = cfg.get("carrot", CARROT_CELL)


# ==========================================
# 5. KONVERSI KOORDINAT GRID
# ==========================================

func cell_to_position(cell: Vector2i) -> Vector2:

	return GRID_ORIGIN + Vector2(
		cell.x * CELL_STEP.x,
		cell.y * CELL_STEP.y
	)


# ==========================================
# 6. MENEMPATKAN PROPS
# ==========================================

func place_props() -> void:

	# Posisi bintang
	if star_cells.size() >= 3:
		star_1.position = cell_to_position(star_cells[0])
		star_2.position = cell_to_position(star_cells[1])
		star_3.position = cell_to_position(star_cells[2])

	# Posisi rintangan
	if not hole_cells.is_empty():
		hole.position = cell_to_position(hole_cells[0])
	if not water_cells.is_empty():
		water.position = cell_to_position(water_cells[0])

	# Posisi wortel
	carrot.position = cell_to_position(carrot_cell)

	# Ukuran bintang
	star_1.scale = Vector2(0.045, 0.045)
	star_2.scale = Vector2(0.045, 0.045)
	star_3.scale = Vector2(0.045, 0.045)

	# Ukuran rintangan
	hole.scale = Vector2(0.05, 0.05)
	water.scale = Vector2(0.05, 0.05)

	# Ukuran wortel
	carrot.scale = Vector2(0.10, 0.10)

	# Urutan tampilan
	star_1.z_index = 2
	star_2.z_index = 2
	star_3.z_index = 2

	hole.z_index = 2
	water.z_index = 2
	carrot.z_index = 2

	print("Props berhasil ditempatkan!")


# ==========================================
# 7. SISTEM GERAKAN KELINCI
# ==========================================

func move_command(command: String) -> void:

	if is_executing or game_over or level_completed:
		return

	var direction = Vector2i.ZERO

	match command:

		"MAJU":
			direction = Vector2i(0, -1)

		"MUNDUR":
			direction = Vector2i(0, 1)

		"KIRI":
			direction = Vector2i(-1, 0)

		"KANAN":
			direction = Vector2i(1, 0)

		_:
			return

	var next_cell = current_cell + direction

	# Memeriksa batas arena
	if next_cell.x < 0 or next_cell.x >= GRID_COLUMNS:
		print("Tidak bisa keluar arena!")
		return

	if next_cell.y < 0 or next_cell.y >= GRID_ROWS:
		print("Tidak bisa keluar arena!")
		return

	is_executing = true

	print("Perintah: ", command)

	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_hop"):
		audio.play_hop()

	# Menggerakkan kelinci
	await bunny.move_to(
		cell_to_position(next_cell),
		command
	)

	current_cell = next_cell

	# Memeriksa apakah terkena rintangan
	if is_hazard(current_cell):

		await handle_hazard()

		is_executing = false
		return

	# Memeriksa bintang
	collect_star()

	# Memeriksa wortel
	if current_cell == carrot_cell:

		await complete_level()

		is_executing = false
		return

	is_executing = false

	show_status()


# ==========================================
# 8. MEMERIKSA RINTANGAN
# ==========================================

func is_hazard(cell: Vector2i) -> bool:

	return cell in hole_cells or cell in water_cells


# ==========================================
# 9. SISTEM PENGURANGAN NYAWA
# ==========================================

func _emit_game_over() -> void:

	game_over = true

	print("==========================")
	print("       GAME OVER")
	print("==========================")

	if not _result_emitted:
		_result_emitted = true
		var gm := get_node_or_null("/root/GameManager")
		if gm and gm.has_method("record_level_failure"):
			gm.record_level_failure(level_number, collected_stars, lives)
		level_failed.emit(level_number, collected_stars, lives)


func handle_hazard() -> void:

	var hit_hole := current_cell in hole_cells
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_hit"):
		audio.play_hit()

	if hit_hole:
		lives = 0
		if bunny and bunny.has_method("set_expression"):
			bunny.set_expression("sad")
		print("")
		print("KELINCI MASUK LUBANG!")
		print("Nyawa langsung habis.")
		show_status()
		game_over = true
		await get_tree().create_timer(0.85, false).timeout
		_emit_game_over()
		return

	# Masuk kubangan air (biru): nyawa berkurang 1 + ekspresi BunnyConfused
	lives -= 1
	if bunny and bunny.has_method("set_expression"):
		bunny.set_expression("confused")

	print("")
	print("KELINCI MASUK KUBANGAN AIR!")
	print("Nyawa berkurang 1.")

	show_status()

	# Jika nyawa habis
	if lives <= 0:
		game_over = true
		await get_tree().create_timer(0.85, false).timeout
		_emit_game_over()
		return

	# Menunggu sebentar agar ekspresi BunnyConfused terlihat sebelum kembali
	await get_tree().create_timer(0.65, false).timeout

	# Mengembalikan kelinci ke titik awal
	var respawn_tween = create_tween()

	respawn_tween.set_trans(Tween.TRANS_BACK)
	respawn_tween.set_ease(Tween.EASE_OUT)

	respawn_tween.tween_property(
		bunny,
		"position",
		cell_to_position(start_cell),
		0.4
	)

	await respawn_tween.finished

	current_cell = start_cell

	bunny.set_idle_direction("MAJU")
	commands_reset_requested.emit()

	print("Kelinci kembali ke posisi awal & perintah direset!")

	show_status()


# ==========================================
# 10. SISTEM PENGUMPULAN BINTANG
# ==========================================

func collect_star() -> void:

	var collected_now := false

	if star_cells.size() >= 1 and current_cell == star_cells[0] and star_1.visible:

		star_1.visible = false
		collected_stars += 1
		collected_now = true

		print("Bintang pertama berhasil dikumpulkan!")

	elif star_cells.size() >= 2 and current_cell == star_cells[1] and star_2.visible:

		star_2.visible = false
		collected_stars += 1
		collected_now = true

		print("Bintang kedua berhasil dikumpulkan!")

	elif star_cells.size() >= 3 and current_cell == star_cells[2] and star_3.visible:

		star_3.visible = false
		collected_stars += 1
		collected_now = true

		print("Bintang ketiga berhasil dikumpulkan!")

	if collected_now:
		var audio := get_node_or_null("/root/AudioManager")
		if audio and audio.has_method("play_star"):
			audio.play_star()

	show_status()


# ==========================================
# 11. KONDISI MENANG
# ==========================================

func complete_level() -> void:

	level_completed = true

	if bunny and bunny.has_method("set_expression"):
		bunny.set_expression("happy")

	print("")
	print("==============================")
	print("     LEVEL BERHASIL!")
	print("==============================")

	print("Bintang dikumpulkan: ", collected_stars, "/3")
	print("Sisa nyawa: ", lives, "/3")

	if collected_stars == 3:

		print("PENILAIAN: 3 BINTANG!")

	elif collected_stars == 2:

		print("PENILAIAN: 2 BINTANG!")

	elif collected_stars == 1:

		print("PENILAIAN: 1 BINTANG!")

	else:

		print("PENILAIAN: LEVEL SELESAI")

	print("Selamat! Kelinci mendapatkan wortel!")

	await get_tree().create_timer(0.9, false).timeout

	if not _result_emitted:
		_result_emitted = true
		var gm := get_node_or_null("/root/GameManager")
		if gm and gm.has_method("record_level_completion"):
			gm.record_level_completion(level_number, collected_stars, lives)
		level_won.emit(level_number, collected_stars, lives)


# ==========================================
# 12. INFORMASI PERMAINAN
# ==========================================

func show_status() -> void:

	print("--------------------------------")
	print("Nyawa    : ", lives, "/3")
	print("Bintang  : ", collected_stars, "/3")
	print("Posisi   : ", current_cell)
	print("--------------------------------")


# ==========================================
# 13. KONTROL KEYBOARD SEMENTARA
# ==========================================

func _unhandled_input(event: InputEvent) -> void:

	if is_executing or game_over or level_completed or get_tree().paused:
		return

	if event.is_action_pressed("ui_up"):

		move_command("MAJU")

	elif event.is_action_pressed("ui_down"):

		move_command("MUNDUR")

	elif event.is_action_pressed("ui_left"):

		move_command("KIRI")

	elif event.is_action_pressed("ui_right"):

		move_command("KANAN")
