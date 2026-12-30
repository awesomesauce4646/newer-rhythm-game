extends Node3D

@onready var player: AudioStreamPlayer = $AudioStreamPlayer

var started: bool = false
var pre_start_sec: float = 0.0
var start_pos_sec: float = 0.0
var song_time_sec: float = -1.0

var clock_start_usec: int = 0
var last_clock_sec: float = 0.0

var paused: bool = false
var _pause_start_usec: int = 0

func setup(game) -> void:
	player.stream = game.audio

	if OS.has_feature("web"):
		if not AudioServer.is_stream_registered_as_sample(player.stream):
			AudioServer.register_stream_as_sample(player.stream)

	started = false
	paused = false
	_pause_start_usec = 0
	start_pos_sec = maxf(float(game.start_pos_in_sec), 0.0)
	pre_start_sec = game.bar_length_in_m / maxf(float(game.speed), 0.001)

	song_time_sec = -pre_start_sec
	last_clock_sec = song_time_sec
	clock_start_usec = 0

func update_lead_in(game) -> void:
	if started:
		return

	pre_start_sec = game.bar_length_in_m / maxf(float(game.speed), 0.001)
	song_time_sec = -pre_start_sec
	last_clock_sec = song_time_sec

func start() -> void:
	started = true
	song_time_sec = start_pos_sec
	last_clock_sec = start_pos_sec
	clock_start_usec = Time.get_ticks_usec()

	player.play(start_pos_sec)

func set_paused(value: bool) -> void:
	if value == paused:
		return
	paused = value

	if paused:
		_pause_start_usec = Time.get_ticks_usec()
		if player.playing:
			player.stream_paused = true
	else:
		if started and clock_start_usec != 0:
			clock_start_usec += Time.get_ticks_usec() - _pause_start_usec
		if started:
			player.stream_paused = false

func get_clock_sec() -> float:
	if not started:
		return song_time_sec

	if paused or not player.playing:
		return last_clock_sec

	var elapsed := float(Time.get_ticks_usec() - clock_start_usec) / 1000000.0
	last_clock_sec = start_pos_sec + elapsed
	return last_clock_sec

func get_song_time_sec() -> float:
	return get_clock_sec()

func _process(delta: float) -> void:
	if paused:
		return

	if not started:
		pre_start_sec -= delta

		if pre_start_sec <= 0.0:
			pre_start_sec = 0.0
			start()
		else:
			song_time_sec = -pre_start_sec

func _on_audio_stream_player_finished() -> void:
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://scenes/end_screen.tscn")
