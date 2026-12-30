
extends Node3D

var pink_mat = preload("res://colors/pink_picker.tres")
var blue_mat = preload("res://colors/blue_picker.tres")
var green_mat = preload("res://colors/green_picker.tres")
var yellow_mat = preload("res://colors/yellow_picker.tres")
var red_mat = preload("res://colors/red.tres")
var pink_particle = preload("res://colors/pink.tres")
var blue_particle = preload("res://colors/blue.tres")
var green_particle = preload("res://colors/green.tres")
var yellow_particle = preload("res://colors/yellow.tres")

@export_range(1, 4) var line: int = 1

@onready var particle = $Particle

var is_pressed: bool = false
var is_collecting = false

func _ready() -> void:
	set_process_input(true)
	set_material()

func set_material():
	match line:
		1:
			$MeshInstance3D.material_override = blue_mat
			particle.material_override = blue_particle
		2:
			$MeshInstance3D.material_override = green_mat
			particle.material_override = green_particle
		3:
			$MeshInstance3D.material_override = yellow_mat
			particle.material_override = yellow_particle
		4:
			$MeshInstance3D.material_override = pink_mat
			particle.material_override = pink_particle

func _input(event: InputEvent) -> void:
	if event.is_echo():
		return

	match line:
		1:
			if event.is_action_pressed("left"):
				_on_lane_pressed(red_mat)
				particle.emitting = true
			elif event.is_action_released("left"):
				_on_lane_released(blue_mat)
		2:
			if event.is_action_pressed("down"):
				_on_lane_pressed(red_mat)
				particle.emitting = true
			elif event.is_action_released("down"):
				_on_lane_released(green_mat)
		3:
			if event.is_action_pressed("up"):
				_on_lane_pressed(red_mat)
				particle.emitting = true
			elif event.is_action_released("up"):
				_on_lane_released(yellow_mat)
		4:
			if event.is_action_pressed("right"):
				_on_lane_pressed(red_mat)
				particle.emitting = true
			elif event.is_action_released("right"):
				_on_lane_released(pink_mat)

func _on_lane_pressed(pressed_mat) -> void:
	is_pressed = true
	is_collecting = true
	$MeshInstance3D.material_override = pressed_mat

	var had_note := _has_note_in_lane()
	if not had_note:
		Global.score -= 150
		Global.misses += 1
		Global.combo = 0
		is_collecting = false

func _on_lane_released(released_mat) -> void:
	is_pressed = false
	$MeshInstance3D.material_override = released_mat
	is_collecting = false

func _has_note_in_lane() -> bool:
	var areas = $Area3D.get_overlapping_areas()
	for area in areas:
		var note = area.get_parent()
		if area.is_in_group("notes") or (note and note.is_in_group("notes")):
			if note and not note.collected and note.line == line:
				return true
	return false

func _process(_delta):
	if is_pressed:
		self.scale = Vector3(1.772, 0.8, 1.901)
	else:
		self.scale = Vector3(1.972, 1, 2.101)
