extends Node3D

var bar_scn = preload("res://scenes/bar.tscn")
var bars = []

@export var timing_offset_ms: float = -1400.0
@export var offset_0_5x_ms: float = -1533.3
@export var offset_1x_ms: float = -1400.0
@export var offset_1_5x_ms: float = -1266.7
@export var offset_2x_ms: float = -1133.3
@export var offset_2_5x_ms: float = -1000.0
@export var offset_3x_ms: float = -866.7
@export var use_per_speed_offset: bool = true
@export var hit_z: float = 0.0
@export var bar_count: int = 8

var bar_length_in_m: float = 12.0
var bar_duration_sec: float = 2.0
var bar_duration_ms: float = 2000.0
var curr_location := Vector3(0.225, 0.3, -12.0)
var speed: float = 6.0
var speed_mult: float = 1.0
var note_scale: float = 0.03
var song_time_sec: float = 0.0

var curr_bar_index: int = 0
var tracks_data = []
var chart_notes := []

@onready var bars_node = $BarsNode

func setup(game):
	_sync_from_game(game)
	var initial_t := float(game.music_node.get_clock_sec()) if game.music_node else -bar_duration_sec
	_rebuild_bars_from_time(initial_t)

func apply_speed_change(game, current_song_time_sec: float) -> void:
	_sync_from_game(game)
	_rebuild_bars_from_time(current_song_time_sec)

func set_speed_mult(mult: float) -> void:
	speed_mult = clampf(mult, 0.5, 3.0)

func set_song_time(time_sec: float) -> void:
	song_time_sec = time_sec

func get_active_offset_ms() -> float:
	if not use_per_speed_offset:
		return timing_offset_ms

	if is_equal_approx(speed_mult, 0.5):
		return offset_0_5x_ms
	if is_equal_approx(speed_mult, 1.0):
		return offset_1x_ms
	if is_equal_approx(speed_mult, 1.5):
		return offset_1_5x_ms
	if is_equal_approx(speed_mult, 2.0):
		return offset_2x_ms
	if is_equal_approx(speed_mult, 2.5):
		return offset_2_5x_ms
	if is_equal_approx(speed_mult, 3.0):
		return offset_3x_ms

	var speeds := [0.5, 1.0, 1.5, 2.0, 2.5, 3.0]
	var offsets := [
		offset_0_5x_ms,
		offset_1x_ms,
		offset_1_5x_ms,
		offset_2x_ms,
		offset_2_5x_ms,
		offset_3x_ms,
	]

	if speed_mult < speeds[0]:
		return offsets[0]
	if speed_mult > speeds[-1]:
		return offsets[-1]

	for i in range(speeds.size() - 1):
		var s0: float = speeds[i]
		var s1: float = speeds[i + 1]
		if speed_mult >= s0 and speed_mult <= s1:
			var t := (speed_mult - s0) / (s1 - s0)
			return lerpf(offsets[i], offsets[i + 1], t)

	return timing_offset_ms

func _sync_from_game(game) -> void:
	bar_length_in_m = float(game.bar_length_in_m)
	note_scale = float(game.note_scale)
	bar_duration_sec = float(game.bar_duration_sec)
	bar_duration_ms = bar_duration_sec * 1000.0
	speed = float(game.speed)

	var global_node := get_node_or_null("/root/Global")
	if global_node != null and "scroll_speed_mult" in global_node:
		speed_mult = float(global_node.scroll_speed_mult)
	elif game != null and game.has_method("_get_global_speed_mult"):
		speed_mult = float(game._get_global_speed_mult())

	tracks_data = game.map.get("tracks", [])
	if tracks_data.size() < 4:
		var charts = game.map.get("charts", [])
		chart_notes = charts[0].get("notes", []) if charts.size() > 0 else []

func _rebuild_bars_from_time(current_song_time_sec: float) -> void:
	song_time_sec = current_song_time_sec
	for bar in bars:
		if is_instance_valid(bar):
			bar.queue_free()
	bars.clear()

	var offset_sec := get_active_offset_ms() / 1000.0
	var effective_sec := maxf(0.0, song_time_sec + offset_sec)
	var first_bar_index := int(floor(effective_sec / bar_duration_sec))
	curr_bar_index = first_bar_index
	curr_location = Vector3(0.225, 0.3, -curr_bar_index * bar_length_in_m)

	add_bars()
	_update_bars_position()

func _process(_delta: float):
	if bars.is_empty():
		return

	_update_bars_position()

	var current_bar_float := song_time_sec / bar_duration_sec

	# Recycle bars once they have passed behind the receptor by 1.5 bars
	while bars.size() > 0:
		var oldest_bar = bars[0]
		var oldest_index: int = oldest_bar.get_meta("bar_index", 0)
		if float(oldest_index) < current_bar_float - 1.5:
			remove_bar(oldest_bar)
			add_bar()
		else:
			break

func _update_bars_position() -> void:
	var travel_m := song_time_sec * speed
	bars_node.position.z = hit_z + travel_m

func add_bar():
	var bar_data = get_bar_data()
	if bar_data == null:
		return

	var bar := bar_scn.instantiate() as Node3D
	bar.position = curr_location
	bar.note_scale = note_scale
	bar.bar_data = bar_data
	bar.set_meta("bar_index", curr_bar_index)
	bars.append(bar)
	bars_node.add_child(bar)

	curr_location.z -= bar_length_in_m
	curr_bar_index += 1

func get_bar_data():
	if tracks_data.size() >= 4:
		if curr_bar_index >= tracks_data[0].bars.size():
			return null
		return [
			tracks_data[0].bars[curr_bar_index],
			tracks_data[1].bars[curr_bar_index],
			tracks_data[2].bars[curr_bar_index],
			tracks_data[3].bars[curr_bar_index],
		]

	var bar_dur: float = bar_duration_ms
	var t_start: float = curr_bar_index * bar_dur
	var t_end: float = t_start + bar_dur
	var lanes := [{"notes": []}, {"notes": []}, {"notes": []}, {"notes": []}]
	var active_offset_ms := get_active_offset_ms()

	for n in chart_notes:
		var t: float = float(n.get("songPos", 0.0)) + active_offset_ms
		if t >= t_end:
			continue
		if curr_bar_index > 0 and t < t_start:
			continue

		var lane: int = int(n.get("lane", 0)) - 1
		if lane >= 0 and lane < 4:
			lanes[lane]["notes"].append({
				"pos": (t - t_start) / bar_dur * 400.0
			})

	return lanes

func remove_bar(bar):
	bar.queue_free()
	bars.erase(bar)

func add_bars():
	for _i in range(bar_count):
		add_bar()
