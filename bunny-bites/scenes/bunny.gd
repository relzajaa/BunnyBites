extends Node2D

@onready var side_sprite: Sprite2D = $SideSprite
@onready var back_sprite: Sprite2D = $BackSprite
@onready var hopping: AnimatedSprite2D = $HoppingAnimation
@onready var front_sprite: Sprite2D = get_node_or_null("FrontSprite")
@onready var confused_sprite: Sprite2D = get_node_or_null("ConfusedSprite")
@onready var happy_sprite: Sprite2D = get_node_or_null("HappySprite")
@onready var sad_sprite: Sprite2D = get_node_or_null("SadSprite")

# Pengaturan gerakan
const MOVE_DURATION = 0.75
const JUMP_HEIGHT = 15.0

const ANIM_SIDE = "default"
const FORWARD_ANIMATIONS: Array[String] = ["walk_forward", "walk_up"]
const BACKWARD_ANIMATIONS: Array[String] = ["walk_backward", "walk_down"]

var is_moving = false
var last_direction: String = "MAJU"


func _ready() -> void:

	# Menyamakan ukuran seluruh sprite
	back_sprite.scale = side_sprite.scale
	hopping.scale = side_sprite.scale

	# Menyamakan titik pusat gambar
	back_sprite.position = side_sprite.position
	hopping.position = side_sprite.position

	for extra_sprite in [front_sprite, confused_sprite, happy_sprite, sad_sprite]:
		if extra_sprite:
			extra_sprite.scale = side_sprite.scale
			extra_sprite.position = side_sprite.position

	set_idle_direction("MAJU")


func _hide_all_sprites() -> void:

	hopping.stop()
	hopping.visible = false
	back_sprite.visible = false
	side_sprite.visible = false
	for extra_sprite in [front_sprite, confused_sprite, happy_sprite, sad_sprite]:
		if extra_sprite:
			extra_sprite.visible = false


func set_expression(expression_name: String) -> void:

	_hide_all_sprites()
	match expression_name.to_lower():
		"confused":
			if confused_sprite:
				confused_sprite.visible = true
		"happy":
			if happy_sprite:
				happy_sprite.visible = true
		"sad":
			if sad_sprite:
				sad_sprite.visible = true
		_:
			set_idle_direction(last_direction)


func _resolve_animation(direction: String) -> String:

	if hopping.sprite_frames == null:
		return ""

	var candidates: Array[String] = []
	match direction:
		"KIRI", "KANAN":
			candidates = [ANIM_SIDE]
		"MAJU":
			candidates = FORWARD_ANIMATIONS
		"MUNDUR":
			candidates = BACKWARD_ANIMATIONS

	for anim_name in candidates:
		if hopping.sprite_frames.has_animation(anim_name) and hopping.sprite_frames.get_frame_count(anim_name) > 0:
			return anim_name

	return ""


# Tampilan kelinci ketika sudah mendarat
func set_idle_direction(direction: String) -> void:

	last_direction = direction
	_hide_all_sprites()

	match direction:
		"MAJU":
			back_sprite.visible = true
		"MUNDUR":
			if front_sprite:
				front_sprite.visible = true
			else:
				side_sprite.visible = true
				side_sprite.flip_h = false
		"KIRI":
			side_sprite.visible = true
			side_sprite.flip_h = true
		"KANAN":
			side_sprite.visible = true
			side_sprite.flip_h = false
		_:
			side_sprite.visible = true
			side_sprite.flip_h = false


# Fungsi utama gerakan kelinci
func move_to(target_position: Vector2, direction: String) -> void:

	if is_moving:
		return

	is_moving = true
	last_direction = direction
	_hide_all_sprites()

	var active_sprite: Node2D
	var anim_name := _resolve_animation(direction)

	# Menentukan gambar/animasi berdasarkan arah
	if anim_name != "":

		# Aset hopping samping aslinya menghadap kiri; KANAN perlu flip
		hopping.flip_h = direction == "KANAN"

		hopping.frame = 0
		hopping.visible = true
		hopping.play(anim_name)

		active_sprite = hopping

	elif direction == "MAJU":

		back_sprite.visible = true
		active_sprite = back_sprite

	elif direction == "MUNDUR" and front_sprite:

		front_sprite.visible = true
		active_sprite = front_sprite

	else:

		side_sprite.visible = true
		side_sprite.flip_h = direction == "KIRI"
		active_sprite = side_sprite

	# Menyimpan posisi awal sprite
	var original_y = active_sprite.position.y

	# Tween perpindahan horizontal/vertikal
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
	if jump_tween.is_running():
		await jump_tween.finished

	# Menampilkan karakter setelah mendarat
	set_idle_direction(direction)

	is_moving = false
