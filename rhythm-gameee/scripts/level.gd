extends Node3D

@onready var music_node = $Music
@onready var road_note = $Road

@onready var score_text = $ScoreText

var audio
var map
var audio_file1 = "res://songs/mental.ogg"
var map_file = "res://export.json"

var tempo
var bar_length_in_m
var quarter_time_in_sec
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
	score_text.text = str(Global.score)
	
func _process(float):
	score_text.text = str(Global.score)

func calc_params():
	tempo = int(map.bpm)
	bar_length_in_m = 12
	quarter_time_in_sec = 60/float(tempo)
	speed = bar_length_in_m/float(4*quarter_time_in_sec)
	note_scale = bar_length_in_m / 400.0
	start_pos_in_sec = 0

func load_map():
	var file := FileAccess.open("res://export.json", FileAccess.READ)
	var content := file.get_as_text()
	file.close()
	var json := JSON.new()
	json.parse(content)
	return json.data
