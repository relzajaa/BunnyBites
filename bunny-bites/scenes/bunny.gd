extends Node2D

@onready var side_sprite: Sprite2D = $SideSprite
@onready var back_sprite: Sprite2D = $BackSprite
@onready var hopping: AnimatedSprite2D = $HoppingAnimation

# Pengaturan gerakan
const MOVE_DURATION = 0.75
const JUMP_HEIGHT = 15.0

var is_moving = false


func _ready() -> void:

	# Menyamakan ukuran seluruh sprite
	back_sprite.scale = side_sprite.scale
	hopping.scale = side_sprite.scale

	# Menyamakan titik pusat gambar
	back_sprite.position = side_sprite.position
	hopping.position = side_sprite.position

	set_idle_direction("MAJU")


# Tampilan kelinci ketika sudah mendarat
func set_idle_direction(direction: String) -> void:

	hopping.stop()
	hopping.visible = false

	back_sprite.visible = direction == "MAJU"
	side_sprite.visible = direction != "MAJU"

	# BunnySide aslinya menghadap kanan
	side_sprite.flip_h = direction == "KIRI"


# Fungsi utama gerakan kelinci
func move_to(target_position: Vector2, direction: String) -> void:

	if is_moving:
		return

	is_moving = true

	var active_sprite: Node2D

	# Menentukan gambar berdasarkan arah
	if direction == "MAJU":

		back_sprite.visible = true
		side_sprite.visible = false
		hopping.visible = false

		active_sprite = back_sprite

	else:

		back_sprite.visible = false
		side_sprite.visible = false

		# Aset hopping aslinya menghadap kiri
		# KANAN perlu flip, KIRI tidak
		hopping.flip_h = direction == "KANAN"

		hopping.stop()
		hopping.frame = 0
		hopping.visible = true
		hopping.play("default")

		active_sprite = hopping

	# Menyimpan posisi awal sprite
	var original_y = active_sprite.position.y

	# Tween perpindahan horizontal
	var move_tween = create_tween()

	move_tween.set_trans(Tween.TRANS_SINE)
	move_tween.set_ease(Tween.EASE_IN_OUT)

	move_tween.tween_property(
		self,
		"position",
		target_position,
		MOVE_DURATION
	)

	# Tween lompatan ke atas
	var jump_tween = create_tween()

	jump_tween.tween_property(
		active_sprite,
		"position:y",
		original_y - JUMP_HEIGHT,
		MOVE_DURATION * 0.45
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Tween mendarat kembali
	jump_tween.tween_property(
		active_sprite,
		"position:y",
		original_y,
		MOVE_DURATION * 0.55
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# Menunggu seluruh animasi selesai
	await move_tween.finished
	await jump_tween.finished

	# Menampilkan karakter setelah mendarat
	set_idle_direction(direction)

	is_moving = false
