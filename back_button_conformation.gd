extends Button

func _ready():
	pressed.connect(_on_start_pressed)

func _on_start_pressed():
	print("Going back")
	get_tree().change_scene_to_file("res://Prizes.tscn")
