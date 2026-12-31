
extends Node2D

@onready var cash_label: Label = $BackgroundPanel/CashPanel/CashLabel

@onready var reviewer_amount: Label = $BackgroundPanel/StatsPanel/StatsPanel/ReviewersLabel/AmountLabel
@onready var marketer_amount: Label = $BackgroundPanel/StatsPanel/StatsPanel/MarketersLabel/AmountLabel
@onready var training_amount: Label = $BackgroundPanel/StatsPanel/StatsPanel/TrainingLabel/AmountLabel
@onready var funding_amount: Label = $BackgroundPanel/StatsPanel/StatsPanel/MoneyLabel/AmountLabel

@onready var reviewer_button: Button = $BackgroundPanel/UpgradesPanel/HireReviewerPanel/BuyButton
@onready var marketer_button: Button = $BackgroundPanel/UpgradesPanel/MarketingPanel/BuyButton
@onready var training_button: Button = $BackgroundPanel/UpgradesPanel/TrainingPanel/BuyButton
@onready var funding_button: Button = $BackgroundPanel/UpgradesPanel/MoneyPanel/BuyButton

@onready var reviewer_value: Label = $BackgroundPanel/UpgradesPanel/HireReviewerPanel/ValueLabel
@onready var marketer_value: Label = $BackgroundPanel/UpgradesPanel/MarketingPanel/ValueLabel
@onready var training_value: Label = $BackgroundPanel/UpgradesPanel/TrainingPanel/ValueLabel
@onready var funding_value: Label = $BackgroundPanel/UpgradesPanel/MoneyPanel/ValueLabel


func _ready() -> void:
	GameData.start_program()
	GameData.initialize_upgrades()

	if not reviewer_button.pressed.is_connected(buy_reviewer):
		reviewer_button.pressed.connect(buy_reviewer)

	if not marketer_button.pressed.is_connected(buy_marketer):
		marketer_button.pressed.connect(buy_marketer)

	if not training_button.pressed.is_connected(buy_training):
		training_button.pressed.connect(buy_training)

	if not funding_button.pressed.is_connected(buy_funding):
		funding_button.pressed.connect(buy_funding)

	GameData.game_updated.connect(update_display)

	update_display()


func buy_reviewer() -> void:
	GameData.buy_upgrade("reviewer")


func buy_marketer() -> void:
	GameData.buy_upgrade("marketer")


func buy_training() -> void:
	GameData.buy_upgrade("training")


func buy_funding() -> void:
	GameData.buy_upgrade("funding")


func update_display() -> void:
	cash_label.text = "Cash: $" + str(GameData.cash)

	reviewer_amount.text = str(GameData.reviewers)
	marketer_amount.text = str(GameData.marketers)

	training_amount.text = str(GameData.training_bonus) + "%"
	funding_amount.text = str(GameData.funding_bonus) + "%"

	reviewer_amount.tooltip_text = str(
		snappedf(GameData.get_reviews_per_minute(), 0.1)
	) + " Reviews/min"

	marketer_amount.tooltip_text = str(
		GameData.marketer_speed
	) + " Extra Projects/min"

	reviewer_button.text = "$" + str(GameData.reviewer_cost)
	marketer_button.text = "$" + str(GameData.marketer_cost)
	training_button.text = "$" + str(GameData.training_cost)
	funding_button.text = "$" + str(GameData.funding_cost)

	reviewer_button.disabled = GameData.cash < GameData.reviewer_cost
	marketer_button.disabled = GameData.cash < GameData.marketer_cost
	training_button.disabled = GameData.cash < GameData.training_cost
	funding_button.disabled = GameData.cash < GameData.funding_cost

	update_offer(
		reviewer_value,
		"reviewer",
		" Reviews/min"
	)

	update_offer(
		marketer_value,
		"marketer",
		" Projects/min"
	)

	update_offer(
		training_value,
		"training",
		"% Speed"
	)

	update_offer(
		funding_value,
		"funding",
		"% Income"
	)


func update_offer(
	label: Label,
	upgrade: String,
	suffix: String
) -> void:
	var offer: Dictionary = GameData.upgrade_offers[upgrade]

	var rarity_name: String = str(offer["name"])
	var value: int = int(offer["value"])
	var rarity_color: Color = Color(str(offer["color"]))

	label.text = rarity_name + ": +" + str(value) + suffix

	label.add_theme_color_override(
		"font_color",
		rarity_color
	)
