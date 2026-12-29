extends Node3D

@onready var score_text = $ScoreText
@onready var combo_text = $ComboText
@onready var hits_text = $HitsText
@onready var misses_text = $MissesText

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score_text.text = "SCORE: " + str(Global.score)
	combo_text.text = "Combo: " + str(Global.combo)
	hits_text.text = "Hits: " + str(Global.hits)
	misses_text.text = "Misses: " + str(Global.misses)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
