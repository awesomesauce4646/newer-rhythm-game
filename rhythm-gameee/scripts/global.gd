
extends Node

var score = 0
var combo = 0
var hits = 0
var misses = 0
var perfects = 0
var greats = 0
var okays = 0

var scroll_speed_mult = 1

func set_scroll_speed_mult(value: float) -> void:
	scroll_speed_mult = clampf(value, 1, 3.0)
