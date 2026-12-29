extends Node3D

@onready var player: AudioStreamPlayer = $AudioStreamPlayer

var started: bool = false
var pre_start_sec: float = 0.0
var start_pos_sec: float = 0.0
var song_time_sec: float = -1.0

func setup(game) -> void:
	player.stream = game.audio
	started = false
	start_pos_sec = maxf(float(game.start_pos_in_sec), 0.0)
	pre_start_sec = game.bar_length_in_m / maxf(float(game.speed), 0.001)
	song_time_sec = -pre_start_sec

func update_lead_in(game) -> void:
	if started:
		return
	pre_start_sec = game.bar_length_in_m / maxf(float(game.speed), 0.001)
	song_time_sec = -pre_start_sec

func start() -> void:
	started = true
	song_time_sec = start_pos_sec
	player.play(start_pos_sec)

func get_clock_sec() -> float:
	if not started:
		return song_time_sec
	if not player.playing:
		return start_pos_sec
	return maxf(0.0, player.get_playback_position() + AudioServer.get_time_since_last_mix())

func get_song_time_sec() -> float:
	return get_clock_sec()

func _process(delta: float) -> void:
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
