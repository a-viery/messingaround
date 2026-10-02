class_name CrackedModifier
extends DiceModifier

var protection_consumed : bool = false

func _init() -> void:
	name = "Cracked"
	description = "The first time per battle this die would decay, it is saved."
	rarity = Tier.COMMON
	spritesheet = preload("uid://curywenabr10i")

func show_description() -> String:
	var enhanced_description := description
	var crack_check : String = "Avaliable"
	if protection_consumed:
		crack_check = "Consumed"
	enhanced_description = enhanced_description + "\nCrack: " + crack_check
	print(enhanced_description)
	return enhanced_description

func on_decay(_board: BoardState,die: DiceState, result: DecayResult) -> void:
	if not protection_consumed:
		protection_consumed = true
		result.saved = true
		result.saved_by = die
