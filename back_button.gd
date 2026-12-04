extends Button

func _ready():
	pressed.connect(back)
	$"../NextButton".pressed.connect(next)

func back():
	get_tree().change_scene_to_file("res://create_program.tscn")

func next():
	get_tree().change_scene_to_file("res://Conformation.tscn")
