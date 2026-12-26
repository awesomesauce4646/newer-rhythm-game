extends Node3D

var bar_scn = preload("res://scenes/bar.tscn")
var bars = []

@export var timing_offset_ms: float = -1400

var bar_length_in_m
var curr_location
var bar_count = 4
var speed
var note_scale

var curr_bar_index
var tracks_data
var chart_notes := []
var bar_duration_ms := 2000.0

@onready var bars_node = $BarsNode

func setup(game):
	speed = Vector3(0, 0, game.speed)
	bar_length_in_m = game.bar_length_in_m
	curr_location = Vector3(0.225, 0.3, -bar_length_in_m)
	note_scale = game.note_scale
	curr_bar_index = 0
	tracks_data = game.map.get("tracks", [])

	if tracks_data.size() < 4:
		var charts = game.map.get("charts", [])
		chart_notes = charts[0].get("notes", []) if charts.size() > 0 else []
		var bpm = float(game.map.get("bpm", 120))
		bar_duration_ms = (60.0 / bpm) * 4.0 * 1000.0

	add_bars()

func _process(delta):
	bars_node.translate(speed * delta)

	for bar in bars.duplicate():
		if bar.position.z - 5 + bars_node.position.z >= bar_length_in_m:
			remove_bar(bar)
			add_bar()

func add_bar():
	var bar := bar_scn.instantiate() as Node3D
	bar.position = curr_location
	bar.note_scale = note_scale
	bar.bar_data = get_bar_data()
	bars.append(bar)
	bars_node.add_child(bar)
	curr_location.z -= bar_length_in_m
	curr_bar_index += 1

func get_bar_data():
	if tracks_data.size() >= 4:
		return [
			tracks_data[0].bars[curr_bar_index],
			tracks_data[1].bars[curr_bar_index],
			tracks_data[2].bars[curr_bar_index],
			tracks_data[3].bars[curr_bar_index],
		]

	var bar_dur: float = float(bar_duration_ms)
	var t_start: float = curr_bar_index * bar_dur
	var t_end: float = t_start + bar_dur
	var lanes := [{"notes": []}, {"notes": []}, {"notes": []}, {"notes": []}]

	for n in chart_notes:
		var t: float = float(n.get("songPos", 0.0)) + timing_offset_ms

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
	for l in range(bar_count):
		add_bar()
