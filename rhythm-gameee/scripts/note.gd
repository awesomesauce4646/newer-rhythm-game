extends Node3D

var blue_mat = preload("res://colors/blue.tres")
var green_mat = preload("res://colors/green.tres")
var yellow_mat = preload("res://colors/yellow.tres")
var pink_mat = preload("res://colors/pink.tres")

@export_range(1, 4) var line: int = 1
var notePos = 0
var is_colliding = false
var collected = false
var picker

func _ready():
	set_material()
	apply_position()
	
func _process(delta):
	collect()
	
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
			x = -4.439
		2:
			x = -1.449
		3: 
			x = 1.608
		4: 
			x = 4.748
	position = Vector3(x, 0.0, -notePos)

func collect():
	if not collected:
		if is_colliding and picker:
			if picker.is_collecting:
				collected = true
				picker.is_collecting = false
				hide()
				Global.score = Global.score + 250
				Global.hits = Global.hits + 1

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.is_in_group("picker"):
		is_colliding = true
		picker = area.get_parent()


func _on_area_3d_area_exited(area: Area3D) -> void:
	if area.is_in_group("picker"):
		is_colliding = false
