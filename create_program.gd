extends Node2D

func _ready():
	$BackButton.pressed.connect(back)
	$ContiuneButton.pressed.connect(next)
	$Panel/WarningLabel.text = " "

func back():
	print("Going Back")
	get_tree().change_scene_to_file("res://Start-Screen.tscn")

func next():
	if $Panel/ProgramName.text.strip_edges().is_empty():
		$Panel/WarningLabel.text = "Please enter a program name!"
		return

	if $Panel/ProgramIdea.text.strip_edges().is_empty():
		$Panel/WarningLabel.text = "Please enter a program idea!"
		return

	$Panel/WarningLabel.text = ""

	GameData.program_name = $Panel/ProgramName.text
	GameData.program_idea = $Panel/ProgramIdea.text

	print("Saved name: ", GameData.program_name)
	print("Saved idea: ", GameData.program_idea)

	get_tree().change_scene_to_file("res://Prizes.tscn")
