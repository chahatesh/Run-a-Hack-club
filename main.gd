
extends Node2D

@onready var project_queue: ItemList = $BackgroundPanel/ReviewQueuePanel/ItemList
@onready var queue_label: Label = $BackgroundPanel/ReviewQueuePanel/ReviewQueueLabel
@onready var cash_label: Label = $BackgroundPanel/StatsPanel/CashLabel
@onready var project_name_label: Label = $BackgroundPanel/ReviewPanel/InfoPanel/ProjectNameLabel
@onready var author_label: Label = $BackgroundPanel/ReviewPanel/InfoPanel/AuthorLabel
@onready var project_type_label: Label = $BackgroundPanel/ReviewPanel/BottomLabel/ProjectTypeLabel
@onready var hours_label: Label = $BackgroundPanel/ReviewPanel/BottomLabel/HoursLabel
@onready var github_label: Label = $BackgroundPanel/ReviewPanel/BottomLabel/GithubLabel
@onready var evidence_label: Label = $BackgroundPanel/ReviewPanel/BottomLabel/EvidenceLabel
@onready var approve_button: Button = $BackgroundPanel/ReviewPanel/BottomLabel/ApproveButton
@onready var reject_button: Button = $BackgroundPanel/ReviewPanel/BottomLabel/RejectButton
@onready var fraud_button: Button = $BackgroundPanel/ReviewPanel/BottomLabel/FraudButton

var selected_project: int = -1
var selected_id: int = -1


func _ready() -> void:
	if not approve_button.pressed.is_connected(approve_project):
		approve_button.pressed.connect(approve_project)

	if not reject_button.pressed.is_connected(reject_project):
		reject_button.pressed.connect(reject_project)

	if not fraud_button.pressed.is_connected(flag_fraud):
		fraud_button.pressed.connect(flag_fraud)

	if not project_queue.item_selected.is_connected(select_project):
		project_queue.item_selected.connect(select_project)

	GameData.start_program()
	GameData.game_updated.connect(update_display)

	update_display()


func update_display() -> void:
	cash_label.text = "Cash: $" + str(GameData.cash)

	queue_label.text = "Review Queue (" + str(
		GameData.submissions.size()
	) + ")"

	var previous_id: int = selected_id
	var previous_index: int = selected_project

	project_queue.clear()

	var new_index: int = -1

	for i in range(GameData.submissions.size()):
		var project: Dictionary = GameData.submissions[i]

		project_queue.add_item(
			str(project["name"]) + " - " + str(project["author"])
		)

		if int(project["id"]) == previous_id:
			new_index = i

	if GameData.submissions.is_empty():
		clear_project()
		return

	if new_index == -1:
		new_index = clampi(
			previous_index,
			0,
			GameData.submissions.size() - 1
		)

	project_queue.select(new_index)
	select_project(new_index)


func select_project(index: int) -> void:
	if index < 0 or index >= GameData.submissions.size():
		clear_project()
		return

	selected_project = index

	var project: Dictionary = GameData.submissions[index]

	selected_id = int(project["id"])

	project_name_label.text = str(project["name"])
	author_label.text = "By " + str(project["author"])

	project_type_label.text = "Project Type: " + str(
		project["type"]
	)

	hours_label.text = "Hours: " + str(project["hours"])

	github_label.text = "GitHub: " + str(project["github"])

	evidence_label.text = "Evidence: " + str(
		project["evidence"]
	)

	approve_button.disabled = false
	reject_button.disabled = false
	fraud_button.disabled = false


func approve_project() -> void:
	review_project("Approved")


func reject_project() -> void:
	review_project("Rejected")


func flag_fraud() -> void:
	review_project("Fraud")


func review_project(decision: String) -> void:
	if selected_id == -1:
		return

	for i in range(GameData.submissions.size()):
		if int(GameData.submissions[i]["id"]) == selected_id:
			GameData.finish_review(i, decision)
			return


func clear_project() -> void:
	selected_project = -1
	selected_id = -1

	project_queue.deselect_all()

	project_name_label.text = "No Project Selected"
	author_label.text = ""

	project_type_label.text = "Project Type: --"
	hours_label.text = "Hours: --"
	github_label.text = "GitHub: --"
	evidence_label.text = "Evidence: --"

	approve_button.disabled = true
	reject_button.disabled = true
	fraud_button.disabled = true
