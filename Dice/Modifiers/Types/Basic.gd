class_name BasicModifier
extends DiceModifier


func _init() -> void:
	name = "Basic"
	description = "A Completely Normal Die"
	rarity = Tier.STARTER
	spritesheet = preload("res://Dice/Sprites/Mods/Basic/Basic_frames.tres")
