extends Node2D

# ==========================================
# 1. PENGATURAN GRID
# ==========================================

const GRID_COLUMNS = 5
const GRID_ROWS = 4

# Titik tengah kotak pertama (kiri atas)
const GRID_ORIGIN = Vector2(155, 190)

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

	current_cell = START_CELL

	bunny.position = cell_to_position(START_CELL)
	bunny.z_index = 5

	bunny.set_idle_direction("MAJU")

	place_props()

	print("================================")
	print("       BUNNY BITES - LEVEL 1")
	print("================================")

	show_status()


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
	star_1.position = cell_to_position(STAR_1_CELL)
	star_2.position = cell_to_position(STAR_2_CELL)
	star_3.position = cell_to_position(STAR_3_CELL)

	# Posisi rintangan
	hole.position = cell_to_position(HOLE_CELL)
	water.position = cell_to_position(WATER_CELL)

	# Posisi wortel
	carrot.position = cell_to_position(CARROT_CELL)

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
	if current_cell == CARROT_CELL:

		complete_level()

		is_executing = false
		return

	is_executing = false

	show_status()


# ==========================================
# 8. MEMERIKSA RINTANGAN
# ==========================================

func is_hazard(cell: Vector2i) -> bool:

	return (
		cell == HOLE_CELL
		or cell == WATER_CELL
	)


# ==========================================
# 9. SISTEM PENGURANGAN NYAWA
# ==========================================

func handle_hazard() -> void:

	lives -= 1

	print("")
	print("KELINCI TERKENA RINTANGAN!")
	print("Nyawa berkurang 1.")

	show_status()

	# Jika nyawa habis
	if lives <= 0:

		game_over = true

		print("==========================")
		print("       GAME OVER")
		print("==========================")

		return

	# Menunggu sebentar sebelum kembali
	await get_tree().create_timer(0.5).timeout

	# Mengembalikan kelinci ke titik awal
	var respawn_tween = create_tween()

	respawn_tween.set_trans(Tween.TRANS_BACK)
	respawn_tween.set_ease(Tween.EASE_OUT)

	respawn_tween.tween_property(
		bunny,
		"position",
		cell_to_position(START_CELL),
		0.4
	)

	await respawn_tween.finished

	current_cell = START_CELL

	bunny.set_idle_direction("MAJU")

	print("Kelinci kembali ke posisi awal!")

	show_status()


# ==========================================
# 10. SISTEM PENGUMPULAN BINTANG
# ==========================================

func collect_star() -> void:

	if current_cell == STAR_1_CELL and star_1.visible:

		star_1.visible = false
		collected_stars += 1

		print("Bintang pertama berhasil dikumpulkan!")

	elif current_cell == STAR_2_CELL and star_2.visible:

		star_2.visible = false
		collected_stars += 1

		print("Bintang kedua berhasil dikumpulkan!")

	elif current_cell == STAR_3_CELL and star_3.visible:

		star_3.visible = false
		collected_stars += 1

		print("Bintang ketiga berhasil dikumpulkan!")

	show_status()


# ==========================================
# 11. KONDISI MENANG
# ==========================================

func complete_level() -> void:

	level_completed = true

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

	if is_executing or game_over or level_completed:
		return

	if event.is_action_pressed("ui_up"):

		move_command("MAJU")

	elif event.is_action_pressed("ui_down"):

		move_command("MUNDUR")

	elif event.is_action_pressed("ui_left"):

		move_command("KIRI")

	elif event.is_action_pressed("ui_right"):

		move_command("KANAN")
