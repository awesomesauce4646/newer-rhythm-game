extends Node3D

var pink_color = preload("res://pink.tres")
var red_color = preload("res://red.tres")


@export_range(1, 4) var line: int = 1

var is_pressed: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process_input(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	match line:
		1:
			if event.is_action_pressed("left"):
				is_pressed = true
				$MeshInstance3D.material_override = red_color
			elif event.is_action_released("left"):
				is_pressed = false
				$MeshInstance3D.material_override = pink_color

		2:
			if event.is_action_pressed("down"):
				is_pressed = true
				$MeshInstance3D.material_override = red_color
			elif event.is_action_released("down"):
				is_pressed = false
				$MeshInstance3D.material_override = pink_color
				
		3:
			if event.is_action_pressed("up"):
				is_pressed = true
				$MeshInstance3D.material_override = red_color
			elif event.is_action_released("up"):
				is_pressed = false
				$MeshInstance3D.material_override = pink_color
				
		4:
			if event.is_action_pressed("right"):
				is_pressed = true
				$MeshInstance3D.material_override = red_color
			elif event.is_action_released("right"):
				is_pressed = false
				$MeshInstance3D.material_override = pink_color

func _process(delta):
	if is_pressed:
		self.scale = Vector3(1.772,.8,1.901)
	else:
		self.scale = Vector3(1.972,1,2.101)
