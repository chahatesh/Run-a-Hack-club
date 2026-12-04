extends Node2D

func _ready():
	$CenterContainer/VBoxContainer/Button.pressed.connect(_on_start_pressed)
	
func _on_start_pressed():
	print("game start")
	get_tree().change_scene_to_file("res://create_program.tscn")
