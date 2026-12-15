extends Node

const BGM_STREAM := preload("res://assets/audio/bgm_main.wav")
const SFX_CLICK := preload("res://assets/audio/sfx_click.wav")
const SFX_HOP := preload("res://assets/audio/sfx_hop.wav")
const SFX_STAR := preload("res://assets/audio/sfx_star.wav")
const SFX_HIT := preload("res://assets/audio/sfx_hit.wav")
const SFX_WIN := preload("res://assets/audio/sfx_win.wav")
const SFX_LOSE := preload("res://assets/audio/sfx_lose.wav")

var _bgm_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _last_sfx_time_ms: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = &"Music"
	_bgm_player.volume_db = -10.0

	var bgm := BGM_STREAM
	if bgm is AudioStreamWAV:
		bgm.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm.loop_begin = 0
		if bgm.data.size() > 0:
			bgm.loop_end = int(bgm.get_length() * bgm.mix_rate)
	_bgm_player.stream = bgm
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SFXPlayer"
	_sfx_player.bus = &"SFX"
	_sfx_player.volume_db = -4.0
	add_child(_sfx_player)

	start_bgm()


func start_bgm() -> void:
	if _bgm_player == null:
		return
	if not _bgm_player.playing:
		_bgm_player.play()


func set_paused(paused: bool) -> void:
	if _bgm_player != null:
		_bgm_player.stream_paused = paused


func _on_bgm_finished() -> void:
	if _bgm_player != null and not _bgm_player.stream_paused:
		_bgm_player.play()


func _play_sfx(key: String, stream: AudioStream, min_interval_ms: int = 50) -> void:
	if _sfx_player == null or stream == null:
		return
	var now := Time.get_ticks_msec()
	var prev := int(_last_sfx_time_ms.get(key, 0))
	if now - prev < min_interval_ms:
		return
	_last_sfx_time_ms[key] = now
	_sfx_player.stream = stream
	_sfx_player.play()


func play_click() -> void:
	_play_sfx("click", SFX_CLICK, 40)


func play_hop() -> void:
	_play_sfx("hop", SFX_HOP, 80)


func play_star() -> void:
	_play_sfx("star", SFX_STAR, 80)


func play_hit() -> void:
	_play_sfx("hit", SFX_HIT, 120)


func play_win() -> void:
	_play_sfx("win", SFX_WIN, 250)


func play_lose() -> void:
	_play_sfx("lose", SFX_LOSE, 250)
