extends Node3D

var note_scn = preload("res://scenes/note.tscn")

var note_scale
var bar_data

func _ready() -> void:
	add_notes()

func add_notes() -> void:
	var line = 0
	for line_data in bar_data:
		var notes_data = line_data.notes
		for note_data in notes_data:
			var note := note_scn.instantiate()
			note.line = line + 1
			note.notePos = float(note_data.pos) * float(note_scale)
			add_child(note)
		line += 1
