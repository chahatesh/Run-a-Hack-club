extends Button

func _ready():
	pressed.connect(next)

func next():
	get_tree().change_scene_to_file("res://Upgrades.tscn")
