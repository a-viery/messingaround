class_name AtomicModifier
extends DiceModifier

func _init() -> void:
	name = "Atomic"
	description = "When a round ends with this die socketed, a two random faces become a 1"
	rarity = Tier.COMMON
	spritesheet = preload("uid://djwaie0bcgeom")

func on_round_end(board: BoardState, die: DiceState, _result: ActionResult) -> void:
	var slot := board.find_die_slot(die.id)

	if slot.x == -1:
		return

	for x in 2:
		var eligible_faces: Array[int] = []

		for i in die.faces.size():
			if die.faces[i] != 1:
				eligible_faces.append(i)

		if eligible_faces.is_empty():
			return

		var face_index = eligible_faces.pick_random()
		die.faces[face_index] = 1
