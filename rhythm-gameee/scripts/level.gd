extends Node3D

@onready var music_node = $Music
@onready var road_note = $Road

@onready var score_text = $ScoreText
@onready var combo_text = $ComboText
@onready var hits_text = $HitsText
@onready var misses_text = $MissesText
@onready var pause_menu = $PauseMenu
@onready var title_text = $SongTitle
@onready var judgement_text = $JudgementText

var current_judgement = ""
var _judgement_timer := 0.0
const JUDGEMENT_SHOW_SEC := 0.45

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

var paused = false
var is_resuming = false
var _resume_token := 0

var _last_score := 2147483647
var _last_combo := 2147483647
var _last_hits := 2147483647
var _last_misses := 2147483647

func _ready():
	add_to_group("level")
	process_mode = Node.PROCESS_MODE_ALWAYS
	audio = load(audio_file1)
	map = load_map()
	calc_params()

	if judgement_text:
		judgement_text.text = ""

	music_node.setup(self)
	road_note.setup(self)

	Global.score = 0
	Global.combo = 0
	Global.hits = 0
	Global.misses = 0
	_refresh_hud(true)

func _process(delta: float):
	if paused:
		_refresh_hud(false)
		return

	_tick_judgement(delta)

	if road_note.has_method("set_song_time"):
		road_note.set_song_time(_get_song_time_sec())
	_refresh_hud(false)

func _input(event: InputEvent) -> void:
	if event.is_echo():
		return

	if event.is_action_pressed("pause"):
		if not paused:
			_set_paused(true)
			pause_menu.show()
			title_text.hide()
			combo_text.hide()
			hits_text.hide()
			misses_text.hide()
			if judgement_text:
				judgement_text.hide()
		elif not is_resuming:
			pause_menu.hide()
			_unpause_after_delay(1.0)

func _unpause_after_delay(delay_sec: float) -> void:
	_resume_token += 1
	var token := _resume_token
	is_resuming = true

	await get_tree().create_timer(delay_sec, true).timeout

	if token != _resume_token or not paused or not is_inside_tree():
		is_resuming = false
		return

	is_resuming = false
	combo_text.show()
	hits_text.show()
	misses_text.show()
	title_text.show()
	if judgement_text:
		judgement_text.show()
	_set_paused(false)

func _set_paused(value: bool) -> void:
	if value:
		_resume_token += 1
		is_resuming = false

	paused = value
	get_tree().paused = paused

	if music_node.has_method("set_paused"):
		music_node.set_paused(paused)
	elif "stream_paused" in music_node:
		music_node.stream_paused = paused

	if road_note.has_method("set_paused"):
		road_note.set_paused(paused)

func show_judgement(tier: String) -> void:
	if tier == "" or judgement_text == null:
		return
	current_judgement = tier
	_judgement_timer = JUDGEMENT_SHOW_SEC
	judgement_text.text = tier
	judgement_text.show()

	match tier:
		"PERFECT":
			judgement_text.modulate = Color("#ffd166")
		"GREAT":
			judgement_text.modulate = Color("#06d6a0")
		"OKAY":
			judgement_text.modulate = Color("#4cc9f0")
		"MISS":
			judgement_text.modulate = Color("#ef476f")

func _tick_judgement(delta: float) -> void:
	if _judgement_timer <= 0.0:
		return
	_judgement_timer -= delta
	if _judgement_timer <= 0.0 and judgement_text:
		current_judgement = ""
		judgement_text.text = ""

func _refresh_hud(force := false):
	if force or Global.score != _last_score:
		_last_score = Global.score
		score_text.text = str(_last_score)
	if force or Global.combo != _last_combo:
		_last_combo = Global.combo
		combo_text.text = "Combo: " + str(_last_combo)
	if force or Global.hits != _last_hits:
		_last_hits = Global.hits
		hits_text.text = "Hits: " + str(_last_hits)
	if force or Global.misses != _last_misses:
		_last_misses = Global.misses
		misses_text.text = "Misses: " + str(_last_misses)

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
	tempo = int(map.get("bpm", 120))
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
	if file == null:
		return {}
	var content := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(content) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data

func _on_back_button_pressed() -> void:
	_set_paused(false)
	get_tree().change_scene_to_file("res://scenes/main.tscn")
