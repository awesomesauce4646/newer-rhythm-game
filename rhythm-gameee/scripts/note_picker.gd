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

const SCORE_PERFECT := 300
const SCORE_GREAT := 200
const SCORE_OKAY := 100

@export_range(1, 4) var line: int = 1
@export var perfect_area_path: NodePath = ^"AreaPerfect"
@export var great_area_path: NodePath = ^"AreaGreat"
@export var okay_area_path: NodePath = ^"AreaOkay"

@onready var particle = $Particle
@onready var area_perfect: Area3D = get_node_or_null(perfect_area_path)
@onready var area_great: Area3D = get_node_or_null(great_area_path)
@onready var area_okay: Area3D = get_node_or_null(okay_area_path)

var is_pressed: bool = false
var is_collecting = false
var paused: bool = false
var last_judgement: String = ""

func _ready() -> void:
	set_process_input(true)
	set_material()

func _get_lane_material() -> Material:
	match line:
		1: return blue_mat
		2: return green_mat
		3: return yellow_mat
		4: return pink_mat
	return blue_mat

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

func set_paused(value: bool) -> void:
	paused = value
	if paused:
		is_pressed = false
		is_collecting = false
		particle.emitting = false
		$MeshInstance3D.material_override = _get_lane_material()
		self.scale = Vector3(1.972, 1, 2.101)

func _input(event: InputEvent) -> void:
	if event.is_echo():
		return

	var action_pressed := ""
	var action_released := ""
	var released_mat: Material = _get_lane_material()

	match line:
		1:
			action_pressed = "left"
			action_released = "left"
		2:
			action_pressed = "down"
			action_released = "down"
		3:
			action_pressed = "up"
			action_released = "up"
		4:
			action_pressed = "right"
			action_released = "right"

	if event.is_action_released(action_released):
		_on_lane_released(released_mat)
		return

	if paused or get_tree().paused:
		return

	if event.is_action_pressed(action_pressed):
		_on_lane_pressed(red_mat)
		particle.emitting = true

func _notify_level_judgement(tier: String) -> void:
	last_judgement = tier
	var tree := get_tree()
	if tree == null:
		return
	var level := tree.get_first_node_in_group("level")
	if level == null:
		level = tree.current_scene
	if level and level.has_method("show_judgement"):
		level.show_judgement(tier)

func _on_lane_pressed(pressed_mat) -> void:
	is_pressed = true
	is_collecting = true
	$MeshInstance3D.material_override = pressed_mat

	var hit_note := _find_best_note_in_lane()
	if hit_note == null:
		Global.score -= 150
		Global.misses += 1
		Global.combo = 0
		is_collecting = false
		_notify_level_judgement("MISS")

func _on_lane_released(released_mat) -> void:
	is_pressed = false
	$MeshInstance3D.material_override = released_mat
	is_collecting = false

func get_judgement_for_note_area(note_area: Area3D) -> Dictionary:
	if area_perfect and area_perfect.overlaps_area(note_area):
		return {"tier": "PERFECT", "points": SCORE_PERFECT, "rank": 3}
	if area_great and area_great.overlaps_area(note_area):
		return {"tier": "GREAT", "points": SCORE_GREAT, "rank": 2}
	if area_okay and area_okay.overlaps_area(note_area):
		return {"tier": "OKAY", "points": SCORE_OKAY, "rank": 1}
	return {"tier": "", "points": 0, "rank": 0}

func _find_best_note_in_lane() -> Node3D:
	var best_note: Node3D = null
	var best_rank := 0

	var areas_to_check: Array[Area3D] = []
	for a in [area_perfect, area_great, area_okay]:
		if a != null:
			areas_to_check.append(a)

	for picker_area in areas_to_check:
		for area in picker_area.get_overlapping_areas():
			var note = area.get_parent()
			if area.is_in_group("notes") or (note and note.is_in_group("notes")):
				if note and not note.collected and not note.missed and note.line == line:
					var info := get_judgement_for_note_area(area)
					if info["rank"] > best_rank:
						best_rank = info["rank"]
						best_note = note
	return best_note

func _process(_delta):
	if paused:
		return

	if is_pressed:
		self.scale = Vector3(1.772, 0.8, 1.901)
	else:
		self.scale = Vector3(1.972, 1, 2.101)
