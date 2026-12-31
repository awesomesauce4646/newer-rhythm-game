extends Node3D

@onready var main_camera = $Camera3D
@onready var setting_camera = $SettingsCam
@onready var song_camera = $SongSelectionCam
@onready var control_camera = $ControlsCam
@onready var title = $RichTextLabel
@onready var play_button = $Button
@onready var settings_button = $SettingsButton
@onready var back_button = $BackButton
@onready var song_button = $PlaySong
@onready var controls_button = $ControlsButton
@onready var multi_button1 = $Multiplier1
@onready var multi_button2 = $Multiplier1_5
@onready var multi_button3 = $Multiplier2
@onready var multi_button4 = $Multiplier2_5
@onready var multi_button5 = $Multiplier3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	back_button.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass


func _on_button_pressed() -> void:
	song_camera.make_current()
	play_button.hide()
	title.hide()
	settings_button.hide()
	back_button.show()
	song_button.show()
	controls_button.hide()



func _on_settings_button_pressed() -> void:
	setting_camera.make_current()
	play_button.hide()
	controls_button.hide()
	title.hide()
	settings_button.hide()
	back_button.show()
	multi_button1.show()
	multi_button2.show()
	multi_button3.show()
	multi_button4.show()
	multi_button5.show()


func _on_back_button_pressed() -> void:
	main_camera.make_current()
	play_button.show()
	controls_button.show()
	title.show()
	settings_button.show()
	back_button.hide()
	multi_button1.hide()
	multi_button2.hide()
	multi_button3.hide()
	multi_button4.hide()
	multi_button5.hide()
	song_button.hide()


func _on_multiplier_1_pressed() -> void:
	Global.scroll_speed_mult = 1


func _on_multiplier_1_5_pressed() -> void:
	Global.scroll_speed_mult = 1.5


func _on_multiplier_2_5_pressed() -> void:
	Global.scroll_speed_mult = 2.5


func _on_multiplier_2_pressed() -> void:
	Global.scroll_speed_mult = 2


func _on_multiplier_3_pressed() -> void:
	Global.scroll_speed_mult = 3


func _on_play_song_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func _on_controls_button_pressed() -> void:
	controls_button.hide()
	control_camera.make_current()
	play_button.hide()
	title.hide()
	settings_button.hide()
	back_button.show()
