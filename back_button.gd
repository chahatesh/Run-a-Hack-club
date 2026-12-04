extends Button

func _ready():
	pressed.connect(_on_start_pressed)
	$"../NextButton".pressed.connect(next)

func _on_start_pressed():
	print("Going back")
	get_tree().change_scene_to_file("res://create_program.tscn")

func next():
	print("Place holder")
