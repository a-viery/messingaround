extends Node


var bag: Array[DiceData] = []
var loadout: Array[DiceData] = []


func start_new_run() -> void:
	bag.clear()
	loadout.clear()

	for i in 6:
		var faces: Array[int] = [1, 2, 3, 4, 5, 6]
		var bonuses: Array[int] = [0, 0, 0, 0, 0, 0]
		var modifier := BasicModifier.new()
		var new_die := DiceData.new(faces, bonuses, modifier)
		bag.append(new_die)
	for i in 6:
		var faces: Array[int] = [1, 2, 3, 4, 5, 6]
		var bonuses: Array[int] = [0, 0, 0, 0, 0, 0]
		var modifier := AtomicModifier.new()
		var new_die := DiceData.new(faces, bonuses, modifier)
		bag.append(new_die)
	for i in 6:
		var faces: Array[int] = [1, 2, 3, 4, 5, 6]
		var bonuses: Array[int] = [0, 0, 0, 0, 0, 0]
		var modifier := CrackedModifier.new()
		var new_die := DiceData.new(faces, bonuses, modifier)
		bag.append(new_die)
	for i in 6:
		var faces: Array[int] = [1, 2, 3, 4, 5, 6]
		var bonuses: Array[int] = [0, 0, 0, 0, 0, 0]
		var modifier := LuckyModifier.new()
		var new_die := DiceData.new(faces, bonuses, modifier)
		bag.append(new_die)
	loadout = bag.duplicate()
