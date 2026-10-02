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
var rolled_index: int = -1
var is_decayed: bool = false
var to_be_saved_by: Array[DiceState] = []

static func create_dice_state_from_data(source: DiceData,assignment: int, side: Gameside) -> DiceState:
	var state := DiceState.new()
	state.team = side
	state.data = source
	state.id = assignment
	state.refresh()

	return state

# Throws away everything this die gained during the battle and rebuilds it from its DiceData.
func refresh() -> void:
	modifier = data.modifier.duplicate(true)
	faces = data.faces.duplicate()
	face_mods = data.face_bonuses.duplicate()
	is_decayed = false


func roll(board: BoardState) -> RollResult:
	var result := RollResult.new()
	result.die = self
	result.die_ID = self.id
	result.index = randi_range(0, faces.size() - 1)
	result.old_face = faces[result.index]
	modifier.on_roll(board, self, result)
	if result.face == -1:
		result.face = faces[result.index]
	rolled_face = result.face
	rolled_index = result.index

	return result

# Fires once every die on the board has rolled, before the enemy sorts.
func on_after_roll(board: BoardState) -> ActionResult:
	var result := ActionResult.new()

	result.die = self
	result.die_ID = self.id

	modifier.on_after_roll(board, self, result)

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
