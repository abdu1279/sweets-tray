extends Node

const AUDIO_DIR := "res://assets/audio/"

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _music_enabled: bool = true
var _sound_enabled: bool = true
var _vibration_enabled: bool = true

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "OudMusicPlayer"
	_music_player.volume_db = -10.0
	add_child(_music_player)

	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.name = "SFX_%d" % i
		p.volume_db = -3.0
		add_child(p)
		_sfx_players.append(p)

	_load_audio_assets()

func _load_audio_assets() -> void:
	var files := {
		"oud_loop": "oud_loop.wav",
		"place_0": "ceramic_place_0.wav",
		"place_1": "ceramic_place_1.wav",
		"place_2": "ceramic_place_2.wav",
		"pickup": "pickup_soft.wav",
		"invalid": "invalid_wood.wav",
		"clear_chime": "clear_chime.wav",
		"coffee_pour": "coffee_pour.wav",
		"golden_date": "golden_sparkle.wav",
		"guest_happy": "guest_happy.wav",
		"perfect_clear": "perfect_clear.wav",
		"ui_tap": "ui_tap.wav",
		"lid_lift": "lid_lift.wav",
		"game_over": "game_over.wav",
	}
	for k in files.keys():
		var path: String = AUDIO_DIR + String(files[k])
		if ResourceLoader.exists(path):
			_streams[k] = load(path)

	if _streams.has("oud_loop"):
		var s: AudioStream = _streams["oud_loop"]
		if s is AudioStreamWAV:
			(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			(s as AudioStreamWAV).loop_begin = 0
			(s as AudioStreamWAV).loop_end = int((s as AudioStreamWAV).get_length() * (s as AudioStreamWAV).mix_rate)
		_music_player.stream = s
		if _music_enabled and not DisplayServer.get_name().to_lower().contains("headless"):
			_music_player.play()

func apply_settings(music: bool, sound: bool, vibration: bool) -> void:
	_music_enabled = music
	_sound_enabled = sound
	_vibration_enabled = vibration
	if _music_player != null:
		if _music_enabled:
			if _music_player.stream != null and not _music_player.playing and not DisplayServer.get_name().to_lower().contains("headless"):
				_music_player.play()
		else:
			_music_player.stop()

func play_sfx(key: String, pitch_scale: float = 1.0, volume_db: float = -3.0) -> void:
	if not _sound_enabled:
		return
	if not _streams.has(key):
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = _streams[key]
			p.pitch_scale = pitch_scale
			p.volume_db = volume_db
			p.play()
			return
	# Fallback reuse first player
	var p0 := _sfx_players[0]
	p0.stream = _streams[key]
	p0.pitch_scale = pitch_scale
	p0.volume_db = volume_db
	p0.play()

func play_place() -> void:
	var idx := randi() % 3
	play_sfx("place_%d" % idx, randf_range(0.96, 1.05), -2.5)
	vibrate(14)

func play_pickup() -> void:
	play_sfx("pickup", randf_range(0.97, 1.04), -6.0)
	vibrate(8)

func play_invalid() -> void:
	play_sfx("invalid", 1.0, -4.0)
	vibrate(25)

func play_clear_combo(combo: int, lines_count: int) -> void:
	# Rising Hijaz/pentatonic musical intervals as combo climbs
	var semitones := [0.0, 2.0, 4.0, 5.0, 7.0, 9.0, 11.0, 12.0, 14.0]
	var idx := clampi(combo - 1 + maxi(0, lines_count - 1), 0, semitones.size() - 1)
	var pitch := pow(2.0, semitones[idx] / 12.0)
	play_sfx("clear_chime", pitch, -1.5)
	vibrate(24 + mini(combo * 6, 30))

func play_coffee_pour() -> void:
	play_sfx("coffee_pour", 1.0, -1.0)
	vibrate(35)

func play_golden_date() -> void:
	play_sfx("golden_date", 1.0, -1.0)
	vibrate(40)

func play_guest_happy() -> void:
	play_sfx("guest_happy", 1.0, -2.0)
	vibrate(28)

func play_perfect_clear() -> void:
	play_sfx("perfect_clear", 1.0, -0.5)
	vibrate(50)

func play_ui_tap() -> void:
	play_sfx("ui_tap", randf_range(0.98, 1.03), -6.0)
	vibrate(8)

func vibrate(duration_ms: int) -> void:
	if not _vibration_enabled:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(duration_ms)
