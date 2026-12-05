class_name BonusModifier
extends DiceModifier

## Score gained each time this die scores.
@export var growth := 2.0

func _init() -> void:
	name = "Bonus"
	description = "Gains bonus score each time it scores. Resets when it decays."
	rarity = Tier.STARTER
	spritesheet = preload("uid://vfnn180j7co3")

func show_description() -> String:
	return description + "\nCurrent bonus: +" + str(int(score_bonus))

func on_score(_board: BoardState, _die: DiceState, _result: ActionResult) -> void:
	score_bonus += growth
