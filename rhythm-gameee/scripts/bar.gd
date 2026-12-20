extends Node3D

var note_scn = preload("res://scenes/note.tscn")

var notes_data := [
	{"pos": 800, "len": 100},
	{"pos": 800, "len": 100},
	{"pos": 800, "len": 100},
	{"pos": 800, "len": 100},
]

var note_scale := 0.005

func _ready() -> void:
	add_notes()

func add_notes() -> void:
	for entry in notes_data:
		randomize()
		var note := note_scn.instantiate()
		note.line = (randi() % 4) + 1
		note.notePos = float(entry["pos"]) * note_scale
		add_child(note)
		# Optional: lift slightly above the road surface if z-fighting happens
		note.position.y = 0.05
