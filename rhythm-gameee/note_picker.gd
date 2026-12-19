extends Node3D

@export_range(1, 4) var line: int = 1

var is_pressed: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process_input(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	match line:
		1:
			if event.is_action_pressed("ui_left"):
				is_pressed = true
			elif event.is_action_released("ui_left"):
				is_pressed = false
		2:
			if event.is_action_pressed("ui_down"):
				is_pressed = true
			elif event.is_action_released("ui_down"):
				is_pressed = false
		3:
			if event.is_action_pressed("ui_up"):
				is_pressed = true
			elif event.is_action_released("ui_up"):
				is_pressed = false
		4:
			if event.is_action_pressed("ui_right"):
				is_pressed = true
			elif event.is_action_released("ui_right"):
				is_pressed = false

func _process(delta):
	if is_pressed:
		self.scale = Vector3(.9, .9, .9)
	else:
		self.scale = Vector3(1,1,1)
