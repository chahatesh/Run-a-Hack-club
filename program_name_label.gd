extends Label

@export var program_label: Label

func _ready():
	if program_label != null:
		program_label.text = GameData.program_name + " Manager"
		print("Loaded: ", GameData.program_name)
