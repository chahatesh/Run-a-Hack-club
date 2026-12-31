
extends Node

signal game_updated

var program_name: String = ""
var program_idea: String = ""
var program_type: String = ""
var program_prize: String = ""
var program_length: int = 0

var budget: int = 0
var popularity: int = 0
var difficulty: int = 0

var cash: int = 500
var game_started: bool = false

var reviewers: int = 0
var marketers: int = 0
var training_level: int = 0
var funding_level: int = 0

var reviewer_speed: int = 0
var marketer_speed: int = 0
var training_bonus: int = 0
var funding_bonus: int = 0

var reviewer_cost: int = 1000
var marketer_cost: int = 1000
var training_cost: int = 550
var funding_cost: int = 750

var submissions: Array[Dictionary] = []
var review_history: Array[Dictionary] = []

var approved: int = 0
var rejected: int = 0
var fraud: int = 0
var correct_reviews: int = 0
var automatic_reviews: int = 0

var submission_progress: float = 0.0
var review_progress: float = 0.0

var upgrade_offers: Dictionary = {}
var next_project_id: int = 0

const MAX_SUBMISSIONS: int = 200
const STARTING_PROJECTS: int = 4
const PRICE_MULTIPLIER: float = 1.4

const RARITY_NAMES = [
	"Poor",
	"Common",
	"Rare",
	"Epic",
	"Legendary"
]

const RARITY_COLORS = [
	"#bdbdbd",
	"#ffffff",
	"#74b9ff",
	"#d6a3ff",
	"#ffd166"
]

const UPGRADE_RANGES = {
	"reviewer": [
		[1, 2],
		[2, 4],
		[3, 6],
		[3, 10],
		[11, 15]
	],
	"marketer": [
		[1, 2],
		[2, 4],
		[5, 8],
		[7, 11],
		[11, 13]
	],
	"training": [
		[2, 4],
		[5, 10],
		[11, 16],
		[17, 21],
		[22, 25]
	],
	"funding": [
		[1, 5],
		[6, 12],
		[13, 20],
		[21, 26],
		[27, 30]
	]
}

const AUTHORS = [
	"Alex", "Daniel", "Ryan", "Emily",
	"Sam", "John Pork", "James", "Sophia",
	"Oliver", "Noah", "JP", "Mia",
	"Jack", "Lucas", "Henry", "Emma",
	"William", "Ben", "Jacob", "Michael"
]

const PROJECT_NAMES = {
	"Hardware": [
		"ESP32 Weather Station",
		"Robotic Arm",
		"Automatic Pen Plotter",
		"Custom MIDI Keyboard",
		"Smart Home Controller",
		"Self Balancing Robot",
		"Custom PCB",
		"Mini Robot Car",
		"Automatic Plant Watering System",
		"LED Matrix Display",
		"Smart Alarm Clock",
		"Custom Macro Pad",
		"Digital Thermometer",
		"Solar Tracker",
		"Bluetooth Speaker"
	],
	"Software": [
		"AI Study Assistant",
		"Task Manager",
		"Calendar App",
		"Weather Dashboard",
		"Portfolio Website",
		"Discord Bot",
		"Pomodoro Timer",
		"AI Chatbot",
		"Note Taking App",
		"File Organizer",
		"Budget Tracker",
		"Code Editor",
		"Music Player",
		"Custom Browser",
		"Drawing Application"
	],
	"Game Development": [
		"2D Platformer",
		"Space Simulator",
		"Tower Defense",
		"Racing Game",
		"City Builder",
		"Puzzle Game",
		"Farming Simulator",
		"Adventure Game",
		"Multiplayer Platformer",
		"Factory Simulator",
		"Idle Clicker",
		"Rhythm Game",
		"Parkour Game",
		"Tycoon Game",
		"Procedural World Generator"
	],
	"CAD": [
		"Mechanical Gearbox",
		"Robot Chassis",
		"Custom Keyboard Case",
		"Phone Stand",
		"Planetary Gear System",
		"Modular Desk Organizer",
		"Mechanical Clock",
		"Custom Headphone Stand",
		"Robotic Gripper",
		"Adjustable Laptop Stand",
		"Mechanical Pencil Holder",
		"Miniature Building",
		"Custom Electronics Enclosure",
		"3D Printed Puzzle",
		"Mechanical Walking Robot"
	]
}


func _ready() -> void:
	randomize()
	initialize_upgrades()


func start_program() -> void:
	if game_started:
		return

	if budget > 0:
		cash = maxi(100, roundi(float(budget) * 0.002))
	else:
		cash = 500

	game_started = true

	for i in range(STARTING_PROJECTS):
		generate_project()

	game_updated.emit()


func _process(delta: float) -> void:
	if not game_started:
		return

	submission_progress += get_submissions_per_minute() / 60.0 * delta

	while submission_progress >= 1.0:
		submission_progress -= 1.0
		generate_project()

	if submissions.is_empty():
		review_progress = 0.0
		return

	review_progress += get_reviews_per_minute() / 60.0 * delta

	while review_progress >= 1.0:
		if submissions.is_empty():
			review_progress = 0.0
			break

		review_progress -= 1.0
		automatic_review()


func initialize_upgrades() -> void:
	for upgrade in UPGRADE_RANGES.keys():
		if not upgrade_offers.has(upgrade):
			roll_upgrade(str(upgrade))


func roll_upgrade(upgrade: String) -> void:
	var chance: float = randf()
	var rarity: int = 0

	if chance < 0.20:
		rarity = 0
	elif chance < 0.60:
		rarity = 1
	elif chance < 0.85:
		rarity = 2
	elif chance < 0.97:
		rarity = 3
	else:
		rarity = 4

	var value_range: Array = UPGRADE_RANGES[upgrade][rarity]

	var value: int = randi_range(
		int(value_range[0]),
		int(value_range[1])
	)

	upgrade_offers[upgrade] = {
		"rarity": rarity,
		"value": value,
		"name": RARITY_NAMES[rarity],
		"color": RARITY_COLORS[rarity]
	}


func buy_upgrade(upgrade: String) -> void:
	if not upgrade_offers.has(upgrade):
		return

	var offer: Dictionary = upgrade_offers[upgrade]
	var value: int = int(offer["value"])

	match upgrade:
		"reviewer":
			if cash < reviewer_cost:
				return

			cash -= reviewer_cost
			reviewers += 1
			reviewer_speed += value

			reviewer_cost = ceili(
				reviewer_cost * PRICE_MULTIPLIER
			)

		"marketer":
			if cash < marketer_cost:
				return

			cash -= marketer_cost
			marketers += 1
			marketer_speed += value

			marketer_cost = ceili(
				marketer_cost * PRICE_MULTIPLIER
			)

		"training":
			if cash < training_cost:
				return

			cash -= training_cost
			training_level += 1
			training_bonus += value

			training_cost = ceili(
				training_cost * PRICE_MULTIPLIER
			)

		"funding":
			if cash < funding_cost:
				return

			cash -= funding_cost
			funding_level += 1
			funding_bonus += value

			funding_cost = ceili(
				funding_cost * PRICE_MULTIPLIER
			)

		_:
			return

	roll_upgrade(upgrade)
	game_updated.emit()


func get_reviews_per_minute() -> float:
	return float(reviewer_speed) * (
		1.0 + float(training_bonus) / 100.0
	)


func get_submissions_per_minute() -> float:
	return 7.0 + float(marketer_speed)


func get_funding_multiplier() -> float:
	return 1.0 + float(funding_bonus) / 100.0


func generate_project() -> void:
	if submissions.size() >= MAX_SUBMISSIONS:
		return

	var category: String = program_type

	if not PROJECT_NAMES.has(category):
		category = str(PROJECT_NAMES.keys().pick_random())

	var names: Array = PROJECT_NAMES[category]

	var project_name: String = str(names.pick_random())
	var author: String = str(AUTHORS.pick_random())

	var hours: int = 0
	var github: String = ""
	var evidence: String = ""
	var status: String = ""

	var chance: float = randf()

	if chance < 0.10:
		status = "Fraud"
		hours = randi_range(70, 200)

		github = str([
			"Empty repository",
			"Copied repository",
			"Invalid repository"
		].pick_random())

		evidence = str([
			"No evidence",
			"Copied screenshots",
			"Invalid evidence"
		].pick_random())

	elif chance < 0.25:
		status = "Incomplete"
		hours = randi_range(1, 4)

		github = str([
			"Incomplete repository",
			"Missing files",
			"Work in progress"
		].pick_random())

		evidence = str([
			"Limited evidence",
			"Missing demo",
			"Unfinished project"
		].pick_random())

	else:
		status = "Legitimate"
		hours = randi_range(5, 30)

		github = str([
			"Available",
			"Complete repository",
			"Verified repository"
		].pick_random())

		evidence = str([
			"Screenshots and video",
			"Working demo",
			"Project documentation",
			"Complete evidence"
		].pick_random())

	next_project_id += 1

	var project: Dictionary = {
		"id": next_project_id,
		"name": project_name,
		"author": author,
		"type": category,
		"hours": hours,
		"github": github,
		"evidence": evidence,
		"status": status
	}

	submissions.append(project)
	game_updated.emit()


func automatic_review() -> void:
	if submissions.is_empty():
		return

	var index: int = submissions.size() - 1
	var project: Dictionary = submissions[index]

	var decision: String = get_correct_decision(
		str(project["status"])
	)

	if randf() >= 0.90:
		var decisions: Array = [
			"Approved",
			"Rejected",
			"Fraud"
		]

		decisions.erase(decision)
		decision = str(decisions.pick_random())

	finish_review(index, decision, true)


func get_correct_decision(status: String) -> String:
	match status:
		"Legitimate":
			return "Approved"

		"Incomplete":
			return "Rejected"

		"Fraud":
			return "Fraud"

	return "Rejected"


func finish_review(
	index: int,
	decision: String,
	is_automatic: bool = false
) -> void:
	if index < 0 or index >= submissions.size():
		return

	var project: Dictionary = submissions[index]

	var correct_decision: String = get_correct_decision(
		str(project["status"])
	)

	var correct: bool = decision == correct_decision
	var cash_change: int = 0

	match decision:
		"Approved":
			approved += 1
			cash_change = 100 if correct else -200

		"Rejected":
			rejected += 1
			cash_change = 25 if correct else -100

		"Fraud":
			fraud += 1
			cash_change = 150 if correct else -300

		_:
			return

	if correct:
		correct_reviews += 1

	if is_automatic:
		automatic_reviews += 1

	if cash_change > 0:
		cash_change = roundi(
			cash_change * get_funding_multiplier()
		)

	var previous_cash: int = cash

	cash = maxi(0, cash + cash_change)

	var history: Dictionary = project.duplicate(true)

	history["decision"] = decision
	history["correct"] = correct
	history["
	
	
	
	_change"] = cash - previous_cash
	history["automatic"] = is_automatic

	review_history.append(history)
	submissions.remove_at(index)

	game_updated.emit()


func get_review_accuracy() -> float:
	if review_history.is_empty():
		return 0.0

	return float(correct_reviews) / float(
		review_history.size()
	) * 100.0
