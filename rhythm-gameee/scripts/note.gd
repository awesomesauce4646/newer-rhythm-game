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

var _overlapping_zones: Dictionary = {} # Area3D -> picker node

@onready var _mesh: MeshInstance3D = $MeshInstance3D
@onready var _area: Area3D = $Area3D

func _ready():
	add_to_group("notes")
	set_material()
	apply_position()

func _process(_delta):
	if not collected and not missed:
		collect()

func set_material():
	match line:
		1: _mesh.material_override = blue_mat
		2: _mesh.material_override = green_mat
		3: _mesh.material_override = yellow_mat
		4: _mesh.material_override = pink_mat

func apply_position() -> void:
	var x := 0.0
	match line:
		1: x = -4.439
		2: x = -1.449
		3: x = 1.608
		4: x = 4.748
	position = Vector3(x, 0.0, -notePos)

func _notify_judgement(target_picker, tier: String) -> void:
	if target_picker == null:
		return
	target_picker.last_judgement = tier
	var tree = target_picker.get_tree()
	if tree == null:
		return
	var level = tree.get_first_node_in_group("level")
	if level == null:
		level = tree.current_scene
	if level and level.has_method("show_judgement"):
		level.show_judgement(tier)

func collect():
	if not is_colliding or picker == null or not picker.is_collecting or picker.line != line:
		return

	var info := {"tier": "OKAY", "points": 100, "rank": 1}
	if picker.has_method("get_judgement_for_note_area"):
		info = picker.get_judgement_for_note_area(_area)
		if info["rank"] == 0:
			return

	collected = true
	picker.is_collecting = false
	visible = false
	_area.set_deferred("monitorable", false)
	Global.score += info["points"]
	Global.hits += 1
	Global.combo += 1
	_notify_judgement(picker, info["tier"])

func _refresh_picker_ref() -> void:
	picker = null
	for zone_area in _overlapping_zones.keys():
		var candidate = _overlapping_zones[zone_area]
		if is_instance_valid(candidate) and candidate.line == line:
			picker = candidate
			break
	is_colliding = picker != null

func _on_area_3d_area_entered(area: Area3D) -> void:
	if collected or missed:
		return
	if area.is_in_group("picker"):
		var candidate = area.get_parent()
		if candidate and candidate.line == line:
			_overlapping_zones[area] = candidate
			_refresh_picker_ref()

func _on_area_3d_area_exited(area: Area3D) -> void:
	if not _overlapping_zones.has(area):
		return

	var exited_picker = _overlapping_zones[area]
	_overlapping_zones.erase(area)
	_refresh_picker_ref()

	var still_in_this_picker := false
	for zone_area in _overlapping_zones.keys():
		if _overlapping_zones[zone_area] == exited_picker:
			still_in_this_picker = true
			break

	if not collected and not missed and not still_in_this_picker and exited_picker:
		if global_position.z > exited_picker.global_position.z:
			missed = true
			Global.combo = 0
			Global.score -= 150
			Global.misses += 1
			_notify_judgement(exited_picker, "MISS")
