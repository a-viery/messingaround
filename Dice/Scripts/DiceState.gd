class_name DiceState
extends RefCounted

enum Gameside {
	Player,
	Opponent
}

# Master Data Import
var data: DiceData

# Runtime Faces
var faces: Array[int]

# Runtime FaceMods
var face_mods: Array[int]

# Runtime Modifier
var modifier: DiceModifier

# Personal Unique ID
var id: int
var team : Gameside

# Gameplay Status
var rolled_face: int = 0
var is_decayed: bool = false
var to_be_saved_by: Array[DiceState] = []

static func create_dice_state_from_data(source: DiceData,assignment: int, side: Gameside) -> DiceState:
	var state := DiceState.new()
	state.team = side
	state.data = source
	state.id = assignment
	state.modifier = source.modifier.duplicate(true)
	state.faces = source.faces.duplicate(true)
	state.face_mods = source.face_bonuses.duplicate()

	return state


func roll(board: BoardState) -> RollResult:
	var result := RollResult.new()
	result.die = self
	result.die_ID = self.id
	result.old_face = randi_range(1, 6)
	modifier.on_roll(board, self, result)
	if result.face == -1:
		result.face = result.old_face
	rolled_face = result.face

	return result

func decay(board: BoardState) -> DecayResult:
	var result := DecayResult.new()

	result.die = self
	result.die_ID = id

	# 1. Banked save
	board.consume_save(team as Side, self, result)

	# 2. Self save
	if not result.saved:
		modifier.on_decay(board, self, result)

	# 3. Relative save
	if not result.saved and not to_be_saved_by.is_empty():
		result.saved = true
		result.saved_by = to_be_saved_by.pop_back()

	# 4. Decay
	if not result.saved:
		is_decayed = true

	return result

func on_round_end(board: BoardState) -> ActionResult:
	var result := ActionResult.new()
	
	result.die = self
	result.die_ID = self.id
	
	modifier.on_round_end(board, self, result)
	
	return result


func on_game_start(board: BoardState) -> ActionResult:
	var result := ActionResult.new()
	
	result.die = self
	result.die_ID = self.id
	
	modifier.on_game_start(board, self, result)
	
	return result
