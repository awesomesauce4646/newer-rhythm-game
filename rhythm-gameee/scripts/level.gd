extends Node3D

@onready var music_node = $Music
@onready var road_note = $Road

@onready var score_text = $ScoreText
@onready var combo_text = $ComboText
@onready var hits_text = $HitsText
@onready var misses_text = $MissesText

var base_bar_length_m := 12.0
var min_speed_mult := 0.5
var max_speed_multi := 3.0

var audio
var map
var audio_file1 = "res://songs/mental.ogg"
var map_file = "res://export.json"

var tempo
var bar_length_in_m
var quarter_time_in_sec
var bar_duration_sec
var speed
var note_scale
var start_pos_in_sec

func _ready():
	audio = load(audio_file1)
	map = load_map()
	calc_params()

	music_node.setup(self)
	road_note.setup(self)

	Global.score = 0
	Global.combo = 0
	Global.hits = 0
	Global.misses = 0
	_refresh_hud()

func _process(_delta: float):
	if road_note.has_method("set_song_time"):
		road_note.set_song_time(_get_song_time_sec())
	_refresh_hud()

func _refresh_hud():
	score_text.text = str(Global.score)
	combo_text.text = "Combo: " + str(Global.combo)
	hits_text.text = "Hits: " + str(Global.hits)
	misses_text.text = "Misses: " + str(Global.misses)

func _get_song_time_sec() -> float:
	if music_node == null:
		return 0.0
	if music_node.has_method("get_clock_sec"):
		return float(music_node.get_clock_sec())
	if music_node.has_method("get_song_time_sec"):
		return float(music_node.get_song_time_sec())
	if music_node is AudioStreamPlayer:
		return music_node.get_playback_position() + AudioServer.get_time_since_last_mix()
	var player := music_node.get_node_or_null("AudioStreamPlayer") as AudioStreamPlayer
	if player:
		return player.get_playback_position() + AudioServer.get_time_since_last_mix()
	return 0.0

func _get_global_speed_mult() -> float:
	if "scroll_speed_mult" in Global:
		return clampf(float(Global.scroll_speed_mult), min_speed_mult, max_speed_multi)
	return 1.0

func calc_params():
	var mult := _get_global_speed_mult()
	tempo = int(map.bpm)
	quarter_time_in_sec = 60.0 / float(tempo)
	bar_duration_sec = 4.0 * quarter_time_in_sec
	bar_length_in_m = base_bar_length_m * mult
	speed = bar_length_in_m / bar_duration_sec
	note_scale = bar_length_in_m / 400.0
	start_pos_in_sec = 0.0

func set_scroll_speed(new_mult: float) -> void:
	var clamped := clampf(new_mult, min_speed_mult, max_speed_multi)
	if "scroll_speed_mult" in Global:
		Global.scroll_speed_mult = clamped
	calc_params()
	if music_node and music_node.has_method("update_lead_in"):
		music_node.update_lead_in(self)
	if road_note and road_note.has_method("apply_speed_change"):
		road_note.apply_speed_change(self, _get_song_time_sec())

func load_map():
	var file := FileAccess.open(map_file, FileAccess.READ)
	var content := file.get_as_text()
	file.close()
	var json := JSON.new()
	json.parse(content)
	return json.data
