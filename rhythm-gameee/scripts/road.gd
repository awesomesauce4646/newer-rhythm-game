extends Node3D

var bar_scn = preload("res://scenes/bar.tscn")
var bars = []

var bar_length_in_m
var curr_location
var bar_count = 4
var speed
var note_scale

@onready var bars_node = $BarsNode


func setup(game):
	speed = Vector3(0,0,game.speed)
	bar_length_in_m = game.bar_length_in_m
	curr_location = Vector3(0.225,0.3, -bar_length_in_m)
	note_scale = game.note_scale
	add_bars()

func _process(delta):
	bars_node.translate(speed*delta)
	
	for bar in bars:
		if bar.position.z - 5 + bars_node.position.z >= bar_length_in_m:
			remove_bar(bar)
			add_bar()

func add_bar():
	var bar := bar_scn.instantiate() as Node3D
	bar.position = curr_location
	bar.note_scale = note_scale
	bars.append(bar)
	bars_node.add_child(bar)
	curr_location.z -= bar_length_in_m
	
func remove_bar(bar):
	bar.queue_free()
	bars.erase(bar)
	
func add_bars():
	for l in range(4):
		add_bar()
