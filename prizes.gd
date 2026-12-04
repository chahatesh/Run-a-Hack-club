extends Node2D

@onready var length_slider = $Panel/Panel/LengthOfProgramSlider
@onready var length_label = $Panel/Panel/LegnthOfProgram

@onready var program_type = $Panel/Panel/ProgramType
@onready var program_prizes = $Panel/Panel/ProgramPrizes

@onready var popularity_label = $Panel/Panel/Panel/PopularityLabel
@onready var budget_label = $Panel/Panel/Panel/BudgetLabel
@onready var difficulty_label = $Panel/Panel/Panel/DifficultyLabel

var budget: int = 0
var popularity: int = 0
var difficulty: int = 0
var program_length: int = 30

var type_cost = [1500, 500, 1000, 800, 2000]
var type_popularity = [25, 40, 35, 30, 50]
var type_difficulty = [40, 20, 35, 30, 45]

var prize_cost = [500, 2000, 4000, 6000, 10000]
var prize_popularity = [5, 20, 25, 30, 40]
var prize_difficulty = [5, 10, 20, 25, 35]


func _ready():
	length_slider.value_changed.connect(slider_changed)
	program_type.item_selected.connect(option_changed)
	program_prizes.item_selected.connect(option_changed)

	update_stats()


func slider_changed(_value: float):
	update_stats()


func option_changed(_index: int):
	update_stats()


func update_stats():
	program_length = int(length_slider.value)

	var type_index = program_type.selected
	var prize_index = program_prizes.selected

	if type_index < 0 or type_index >= type_cost.size():
		return

	if prize_index < 0 or prize_index >= prize_cost.size():
		return
	
	GameData.program_type = program_type.get_item_text(type_index)
	GameData.program_prize = program_prizes.get_item_text(prize_index)
	GameData.program_length = program_length

	GameData.budget = budget
	GameData.popularity = popularity
	GameData.difficulty = difficulty

	budget = roundi(
		(1000 + type_cost[type_index] + prize_cost[prize_index])
		* (program_length / 30.0)
	)

	popularity = clampi(
		type_popularity[type_index]
		+ prize_popularity[prize_index]
		+ roundi(program_length / 3.0),
		0, 100
	)

	difficulty = clampi(
		type_difficulty[type_index]
		+ prize_difficulty[prize_index]
		+ roundi(program_length / 4.0),
		0, 100
	)

	length_label.text = str(program_length) + " Days"
	budget_label.text = "Budget: $" + str(budget)
	popularity_label.text = "Popularity: " + str(popularity) + "%"
	difficulty_label.text = "Difficulty: " + str(difficulty) + "%"
