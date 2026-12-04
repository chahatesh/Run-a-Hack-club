extends Label

@export var program_label: Label

func _ready():
	if program_label != null:
		program_label.text = GameData.program_name + " Setup"
		print("Loaded: ", GameData.program_name)
	else:
		push_error("Program label is not assigned!")
