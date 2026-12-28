extends Node

var score = 0
var combo = 0
var hits = 0
var misses = 0

# Customizable scroll speed multiplier (1.0 = default, e.g. 0.5 to 3.0)
var scroll_speed_mult = 1

func set_scroll_speed_mult(value: float) -> void:
	scroll_speed_mult = clampf(value, 0.5, 3.0)
