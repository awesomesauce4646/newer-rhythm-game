extends Node3D

var blue_mat = preload("res://colors/blue.tres")
var green_mat = preload("res://colors/green.tres")
var yellow_mat = preload("res://colors/yellow.tres")
var pink_mat = preload("res://colors/pink.tres")

@export_range(1, 4) var line: int = 1
var notePos = 0
var is_colliding = false
var collected = false
var missed = false
var picker = null

func _ready():
	add_to_group("notes") # or put Note's Area3D in the "notes" group in the editor
	set_material()
	apply_position()

func _process(_delta):
	collect()

func set_material():
	match line:
		1: $MeshInstance3D.material_override = blue_mat
		2: $MeshInstance3D.material_override = green_mat
		3: $MeshInstance3D.material_override = yellow_mat
		4: $MeshInstance3D.material_override = pink_mat

func apply_position() -> void:
	var x := 0.0
	match line:
		1: x = -4.439
		2: x = -1.449
		3: x = 1.608
		4: x = 4.748
	position = Vector3(x, 0.0, -notePos)

func collect():
	if not collected and not missed:
		if is_colliding and picker:
			if picker.is_collecting:
				collected = true
				picker.is_collecting = false
				hide()
				$Area3D.set_deferred("monitoring", false)
				Global.score += 250
				Global.hits += 1
				Global.combo += 1

func _on_area_3d_area_entered(area: Area3D) -> void:
	if collected or missed:
		return
	if area.is_in_group("picker"):
		is_colliding = true
		picker = area.get_parent()

func _on_area_3d_area_exited(area: Area3D) -> void:
	if area.is_in_group("picker"):
		var exited_picker = area.get_parent()
		is_colliding = false

		# Only count a miss if the note actually passed past the picker (not collected)
		if not collected and not missed and exited_picker:
			if global_position.z > exited_picker.global_position.z:
				missed = true
				Global.combo = 0
				Global.score -= 150
				Global.misses += 1

		if exited_picker == picker:
			picker = null
