class_name BoardState
extends RefCounted


const SLOT_COUNT := 6


enum Phase {
	BUILD,
	ROLL,
	ENEMY_SORT,
	PLAYER_SORT,
	SCORING
}

enum Side {
	PLAYER,
	OPPONENT
}


var phase := Phase.BUILD


# All dice currently participating in this board.
# Key = DiceState.id
var dice: Dictionary[int, DiceState] = {}
var player_dice : Array[DiceState] = []
var opponent_dice : Array[DiceState] = []
# Fixed board slots.
var player_slots: Array[SlotState] = []
var opponent_slots: Array[SlotState] = []


# Scoring
var player_banked_saves : Array[DiceState] = []
var opponent_banked_saves : Array[DiceState] = []

var player_score := 0.0
var opponent_score := 0.0
var target_score := 0.0


func _init() -> void:
	for i in SLOT_COUNT:
		player_slots.append(SlotState.new())
		opponent_slots.append(SlotState.new())

func get_die(dice_id: int) -> DiceState:
	return dice.get(dice_id)

func get_player_slot(slot_index: int) -> SlotState:
	return player_slots[slot_index]

func get_opponent_slot(slot_index: int) -> SlotState:
	return opponent_slots[slot_index]

func get_slots(side: Side) -> Array[SlotState]:
	if side == Side.PLAYER:
		return player_slots

	return opponent_slots

func place_die(dice_id: int, side: Side, slot_index: int) -> bool:
	var die: DiceState = dice.get(dice_id) as DiceState

	if die == null:
		return false

	var slots := get_slots(side)
	var slot := slots[slot_index]

	if slot.status == SlotState.Status.DECAYED:
		return false

	if slot.dice_id != -1:
		return false

	slot.dice_id = dice_id
	return true

func remove_die(side: Side, slot_index: int) -> DiceState:
	var slots := get_slots(side)
	var slot := slots[slot_index]

	if slot.dice_id == -1:
		return null

	var die: DiceState = dice.get(slot.dice_id) as DiceState

	slot.dice_id = -1

	return die

func swap_dice(side_a: Side,slot_a: int,side_b: Side,slot_b: int) -> bool:
	var slots_a := get_slots(side_a)
	var slots_b := get_slots(side_b)

	var a := slots_a[slot_a]
	var b := slots_b[slot_b]

	if a.status == SlotState.Status.DECAYED:
		return false

	if b.status == SlotState.Status.DECAYED:
		return false

	var temp := a.dice_id
	a.dice_id = b.dice_id
	b.dice_id = temp

	return true

func start_battle(enemy: EnemyData) -> void:
	phase = Phase.BUILD

	dice.clear()

	player_banked_saves = []
	opponent_banked_saves = []

	player_score = 0.0
	opponent_score = 0.0
	target_score = enemy.target_score

	for slot: SlotState in player_slots:
		slot.dice_id = -1
		slot.status = SlotState.Status.NORMAL

	for slot: SlotState in opponent_slots:
		slot.dice_id = -1
		slot.status = SlotState.Status.NORMAL


	# Create all player dice.
	for data: DiceData in DicePool.loadout:
		var die := DiceState.create_dice_state_from_data(data,dice.size(),DiceState.Gameside.Player)
		dice[die.id] = die
		player_dice.append(die)
	# Create and socket the enemy's six dice.
	for data: DiceData in enemy.loadout:
		var die := DiceState.create_dice_state_from_data(data,dice.size(),DiceState.Gameside.Opponent)
		dice[die.id] = die
		opponent_dice.append(die)
	socket_enemy_dice()

func socket_enemy_dice() -> void:
	# Only dice not already on the board can fill empty slots.
	var temp_opponent_dice := opponent_dice.filter(
		func(die: DiceState) -> bool: return find_die_slot(die.id).x == -1
	)

	for slot in opponent_slots:
		if slot.status == SlotState.Status.DECAYED:
			continue
		if slot.dice_id != -1:
			continue
		if temp_opponent_dice.is_empty():
			return
		var i := randi_range(0, temp_opponent_dice.size() - 1)

		slot.dice_id = temp_opponent_dice[i].id
		temp_opponent_dice.remove_at(i)

func find_die_slot(dice_id: int) -> Vector2i:
	for i in SLOT_COUNT:
		if player_slots[i].dice_id == dice_id:
			return Vector2i(Side.PLAYER, i)

		if opponent_slots[i].dice_id == dice_id:
			return Vector2i(Side.OPPONENT, i)

	return Vector2i(-1, -1)

func lock_in() -> Array[RollResult]:
	var roll_results : Array[RollResult] = []
	if phase != Phase.BUILD:
		return []

	phase = Phase.ROLL

	for slot: SlotState in player_slots:
		if slot.dice_id != -1:
			roll_results.append(dice[slot.dice_id].roll(self))
			

	for slot: SlotState in opponent_slots:
		if slot.dice_id != -1:
			roll_results.append(dice[slot.dice_id].roll(self))
	return roll_results

func after_roll() -> Array[ActionResult]:
	var results : Array[ActionResult] = []

	for slot: SlotState in player_slots + opponent_slots:
		if slot.dice_id != -1:
			results.append(dice[slot.dice_id].on_after_roll(self))

	return results

func sort_enemy_dice() -> void:
	if phase != Phase.ENEMY_SORT:
		return

	var enemy_dice: Array[DiceState] = []

	for slot: SlotState in opponent_slots:
		if slot.dice_id == -1:
			continue

		enemy_dice.append(dice[slot.dice_id])

	enemy_dice.sort_custom(
		func(a: DiceState, b: DiceState) -> bool:
			return a.rolled_face > b.rolled_face
	)

	for i in enemy_dice.size():
		opponent_slots[i].dice_id = enemy_dice[i].id

	phase = Phase.PLAYER_SORT

func resolve_scoring() -> Array[ColumnScoreResult]:
	if phase != Phase.SCORING:
		return []
	var results: Array[ColumnScoreResult] = []

	for column in SLOT_COUNT:
		var result := resolve_column(column)
		results.append(result)

	return results

func resolve_column(column: int) -> ColumnScoreResult:
	var result := ColumnScoreResult.new()

	# Log Initial State
	result.column = column
	result.player_score_before = player_score
	result.opponent_score_before = opponent_score
	result.player_saves_before = player_banked_saves
	result.opponent_saves_before = opponent_banked_saves

	var player_slot := player_slots[column]
	var opponent_slot := opponent_slots[column]

	var player_die: DiceState = null
	var opponent_die: DiceState = null

	#Document Socketed Dice
	if player_slot.dice_id != -1:
		player_die = dice[player_slot.dice_id]
		result.player_die_id = player_die.id

	if opponent_slot.dice_id != -1:
		opponent_die = dice[opponent_slot.dice_id]
		result.opponent_die_id = opponent_die.id

	if player_die == null and opponent_die == null:
		return result

	if (
		(player_die != null and player_die.rolled_face == 6)
		or
		(opponent_die != null and opponent_die.rolled_face == 6)
	):
		resolve_decay_column(
			column,
			player_die,
			opponent_die,
			result
		)

		return result

	if player_die != null:
		var old_score := player_score

		score_die(Side.PLAYER as Side, player_die)

		result.player_scored = true
		result.player_score_change = player_score - old_score

	if opponent_die != null:
		var old_score := opponent_score

		score_die(Side.OPPONENT as Side, opponent_die)

		result.opponent_scored = true
		result.opponent_score_change = opponent_score - old_score

	result.player_score_after = player_score
	result.opponent_score_after = opponent_score
	result.player_saves_after = player_banked_saves
	result.opponent_saves_after = opponent_banked_saves

	return result

func score_die(side: Side, die: DiceState) -> void:
	var face_index := die.rolled_index
	var result = ActionResult.new()
	var face_bonus := 0.0

	if face_index >= 0 and face_index < die.face_mods.size():
		face_bonus = die.face_mods[face_index]

	var modifier_bonus := die.modifier.score_bonus
	var base_score := float(die.rolled_face)
	var total_score := base_score + face_bonus + modifier_bonus

	if side == Side.PLAYER:
		player_score += total_score
	else:
		opponent_score += total_score

	# A 1 banks a save when it is actually scored.
	if die.rolled_face == 1:
		bank_save(side, die)
	die.modifier.on_score(self,die,result)


func resolve_decay_column(column: int, player_die: DiceState, opponent_die: DiceState, result: ColumnScoreResult) -> void:

	# Resolve decay
	if player_die != null:
		result.player_decay_result = player_die.decay(self)

	if opponent_die != null:
		result.opponent_decay_result = opponent_die.decay(self)

	# Score saved dice
	if result.player_decay_result != null and result.player_decay_result.saved:
		var old_score := player_score
		score_die(Side.PLAYER as Side, player_die)
		result.player_score_change = player_score - old_score

	if result.opponent_decay_result != null and result.opponent_decay_result.saved:
		var old_score := opponent_score
		score_die(Side.OPPONENT as Side, opponent_die)
		result.opponent_score_change = opponent_score - old_score


	# Log final state
	result.player_score_after = player_score
	result.opponent_score_after = opponent_score
	result.player_saves_after = player_banked_saves
	result.opponent_saves_after = opponent_banked_saves
	# Unsaved dice are refreshed at the start of next round (see start_round).


func consume_save(side: Side, die: DiceState, result: DecayResult) -> DecayResult:
	if side == Side.PLAYER:
		if player_banked_saves.is_empty():
			return result

		result.saved_by = player_banked_saves.pop_front()

	else:
		if opponent_banked_saves.is_empty():
			return result

		result.saved_by = opponent_banked_saves.pop_front()

	result.saved = true

	return result

func bank_save(side: Side, die: DiceState) -> void:
	if side == Side.PLAYER:
		player_banked_saves.append(die)

	else:
		opponent_banked_saves.append(die)

func start_round() -> Array[ActionResult]:
	phase = Phase.BUILD
	player_banked_saves.clear()
	opponent_banked_saves.clear()
	# Reset round-specific dice state.
	for die: DiceState in dice.values():
		die.rolled_face = 0
		die.rolled_index = -1

	var results : Array[ActionResult]
	for die: DiceState in dice.values():
		results.append(die.on_round_end(self))

	# Decayed dice leave the board. Surviving dice stay socketed.
	for slot: SlotState in player_slots:
		if slot.dice_id != -1 and dice[slot.dice_id].is_decayed:
			slot.dice_id = -1

	for slot: SlotState in opponent_slots:
		slot.dice_id = -1

	# Decayed dice come back as a fresh copy of their base data.
	for die: DiceState in dice.values():
		if die.is_decayed:
			die.refresh()
		
	return results


## The match ends once either side reaches the target. A tie plays another round.
func is_match_over() -> bool:
	if player_score < target_score and opponent_score < target_score:
		return false
	return player_score != opponent_score


func start_game() -> Array[ActionResult]:
	for slot: SlotState in player_slots:
		slot.dice_id = -1
		slot.status = SlotState.Status.NORMAL

	for slot: SlotState in opponent_slots:
		slot.dice_id = -1
		slot.status = SlotState.Status.NORMAL

	var results : Array[ActionResult]
	for die: DiceState in dice.values():
		results.append(die.on_game_start(self))
	return results
