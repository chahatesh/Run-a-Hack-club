extends Node2D

@onready var display_label: Label = get_node("Panel/Panel/LabelLeft")
@onready var display_label2 : Label = get_node("Panel/Panel/LabelRight")

func _ready():
	var display_text_left: String = ""
	var display_text_right: String = ""

	display_text_left += "Program Name: " + GameData.program_name + "\n\n"
	display_text_left += "Program Idea: " + GameData.program_idea + "\n\n"
	display_text_left += "Program Type: " + GameData.program_type + "\n\n"
	display_text_left += "Prizes: " + GameData.program_prize + "\n\n"
	display_text_right += "Length: " + str(GameData.program_length) + " Days\n\n"
	display_text_right += "Budget: $" + str(GameData.budget) + "\n\n"
	display_text_right += "Popularity: " + str(GameData.popularity) + "%\n\n"
	display_text_right += "Difficulty: " + str(GameData.difficulty) + "%"

	display_label.text = display_text_left
	display_label2.text = display_text_right
