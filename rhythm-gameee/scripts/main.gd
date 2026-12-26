extends Node3D

@onready var main_camera = $Camera3D
@onready var setting_camera = $SettingsCam
@onready var title = $RichTextLabel
@onready var play_button = $Button
@onready var settings_button = $SettingsButton
@onready var back_button = $BackButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	back_button.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func _on_settings_button_pressed() -> void:
	setting_camera.make_current()
	play_button.hide()
	title.hide()
	settings_button.hide()
	back_button.show()


func _on_back_button_pressed() -> void:
	main_camera.make_current()
	play_button.show()
	title.show()
	settings_button.show()
	back_button.hide()
	
