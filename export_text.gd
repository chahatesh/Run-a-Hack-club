extends TextEdit

@export var program_name_import: LineEdit
@export_file("*.tscn") var next_scene_path: String = "res://Prizes.tscn"

func _on_next_button_pressed() -> void:
	if program_name_import != null:
		GameData.program_name = program_name_import.text
	
	get_tree().change_scene_to_file(next_scene_path)
