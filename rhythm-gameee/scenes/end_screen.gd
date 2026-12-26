extends Node3D

@onready var score_text = $ScoreText

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score_text.text = "SCORE: " + str(Global.score)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
