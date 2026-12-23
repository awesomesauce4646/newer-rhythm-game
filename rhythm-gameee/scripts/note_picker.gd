extends Node3D

var pink_mat = preload("res://colors/pink_picker.tres")
var blue_mat = preload("res://colors/blue_picker.tres")
var green_mat = preload("res://colors/green_picker.tres")
var yellow_mat = preload("res://colors/yellow_picker.tres")
var red_mat = preload("res://colors/red.tres")

@export_range(1, 4) var line: int = 1

var is_pressed: bool = false
var is_collecting = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process_input(true)
	set_material()
	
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


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	match line:
		1:
			if event.is_action_pressed("left"):
				is_pressed = true
				is_collecting = true
				$MeshInstance3D.material_override = red_mat
			elif event.is_action_released("left"):
				is_pressed = false
				$MeshInstance3D.material_override = blue_mat
				is_collecting = false
		2:
			if event.is_action_pressed("down"):
				is_pressed = true
				$MeshInstance3D.material_override = red_mat
				is_collecting = true
			elif event.is_action_released("down"):
				is_pressed = false
				$MeshInstance3D.material_override = green_mat
				is_collecting = false
		3:
			if event.is_action_pressed("up"):
				is_pressed = true
				$MeshInstance3D.material_override = red_mat
				is_collecting = true
			elif event.is_action_released("up"):
				is_pressed = false
				$MeshInstance3D.material_override = yellow_mat
				is_collecting = false
		4:
			if event.is_action_pressed("right"):
				is_pressed = true
				$MeshInstance3D.material_override = red_mat
				is_collecting = true
			elif event.is_action_released("right"):
				is_pressed = false
				$MeshInstance3D.material_override = pink_mat
				is_collecting = false


func _process(delta):
	if is_pressed:
		self.scale = Vector3(1.772,.8,1.901)
	else:
		self.scale = Vector3(1.972,1,2.101)
