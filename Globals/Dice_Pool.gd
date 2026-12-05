extends Node

const SAVE_STRONG: DiceData = preload("res://Dice/starters/SaveStrong.tres")
const SAVE_LIGHT: DiceData = preload("res://Dice/starters/SaveLight.tres")
const DECAY_STRONG: DiceData = preload("res://Dice/starters/DecayStrong.tres")
const DECAY_LIGHT: DiceData = preload("res://Dice/starters/DecayLight.tres")
const BONUS: DiceData = preload("res://Dice/starters/Bonus.tres")

var bag: Array[DiceData] = []
var loadout: Array[DiceData] = []


func start_new_run() -> void:
	bag.clear()
	loadout.clear()

	for data: DiceData in [SAVE_STRONG, SAVE_LIGHT, DECAY_STRONG, DECAY_LIGHT, BONUS]:
		bag.append(data.duplicate(true))
	for i in 3:
		bag.append(DiceData.new())
	loadout = bag.duplicate()
