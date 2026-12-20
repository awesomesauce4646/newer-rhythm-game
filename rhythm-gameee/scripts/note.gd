extends Node3D

var blue_mat = preload("res://blue.tres")
var green_mat = preload("res://green.tres")
var yellow_mat = preload("res://yellow.tres")
var pink_mat = preload("res://pink.tres")

@export_range(1, 4) var line: int = 1
var notePos = 0

func _ready():
	set_material()
	apply_position()
	
func set_material():
	match line:
		1: 
			$MeshInstance3D.material_override = blue_mat
		2: 
			$MeshInstance3D.material_override = green_mat
		3: 
			$MeshInstance3D.material_override = yellow_mat
		4: 
			$MeshInstance3D.material_override = pink_mat

func apply_position() -> void:
	var x := 0.0
	match line:
		1:
			x = -4.289
		2:
			x = -1.299
		3: 
			x = 1.758
		4: 
			x = 4.898
	position = Vector3(x, 0.0, -notePos)
