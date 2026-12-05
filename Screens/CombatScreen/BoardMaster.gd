class_name BoardMaster
extends Node2D

@onready var enemy : EnemyData = preload("uid://v3x7qfo70gnc")
@onready var dice_inspector: DiceInspector = $BoardVisuals/UI/DiceInspector
@onready var visuals: BoardVisuals = $BoardVisuals

# Sound hook. Connected to BoardVisuals/Sounds/Swap in combat_screen.tscn.
signal dice_swapped

<<<<<<< HEAD
## Swaps the player gets each sort phase. -1 for unlimited.
@export var swap_limit := 2
var swaps_left := 0

=======
>>>>>>> 59349f6983d4cc189e37f33e530bf076cec4949a
var state: BoardState

func _process(_delta: float) -> void:
	update_dice_inspector()

func update_dice_inspector() -> void:
	var mouse_position := get_global_mouse_position()

	for dice_id: int in visuals.dice:
		var die: Dice = visuals.dice[dice_id]

		if die == null:
			continue

		if mouse_position.distance_to(die.global_position) <= 75.0:
			var dice_state := state.get_die(dice_id)

			if dice_state != null:
				dice_inspector.inspect_dice(dice_state)

			return

	#dice_inspector.hide_inspector()

func _ready() -> void:
	DragHandler.drag_finished.connect(_on_drag_finished)
	visuals.rolls_finished.connect(_on_rolls_finished)

	state = BoardState.new()
	start_battle()

func _exit_tree() -> void:
	if DragHandler.drag_finished.is_connected(_on_drag_finished):
		DragHandler.drag_finished.disconnect(_on_drag_finished)

func start_battle() -> void:
	state.start_battle(enemy)
	visuals.initialize(state)
	visuals.load_enemy(enemy)
	visuals.set_target_score(state.target_score)
	visuals.set_swap_hand(swap_limit)

func handle_die_drop(die: Dice) -> void:
	if state.phase != BoardState.Phase.BUILD:
		handle_locked_die_drop(die)
		return
	var dice_id: int = visuals.get_dice_id(die)

	if dice_id == -1:
		return

	var slot := visuals.get_slot_at_position(
		DragHandler.get_global_mouse_position()
	)

	var origin := state.find_die_slot(dice_id)

	# Dropped outside the board.
	if slot.x == -1:
		if origin.x != -1:
			state.remove_die(origin.x, origin.y)

		visuals.return_die_to_hand(dice_id)
		return

	var side: int = slot.x
	var slot_index: int = slot.y

	# Players cannot place or swap into opponent slots.
	if side == BoardState.Side.OPPONENT:
		visuals.return_die_to_hand(dice_id)
		return

	var target_slot: SlotState = state.get_slots(side)[slot_index]

	# Dropped onto an empty player slot.
	if target_slot.dice_id == -1:
		if origin.x != -1:
			state.remove_die(origin.x, origin.y)

		if state.place_die(dice_id, side, slot_index):
			visuals.socket_die(
				dice_id,
				side,
				slot_index
			)

		return

	# Dropped onto an occupied player slot.
	if origin.x != -1:
		if state.swap_dice(
			origin.x,
			origin.y,
			side,
			slot_index
		):
			dice_swapped.emit()
			visuals.refresh_from_state(state)
		else:
			visuals.return_die_to_hand(dice_id)

		return

	# Hand die dropped onto an occupied player slot.
	visuals.return_die_to_hand(dice_id)

func _on_drag_finished(object: Dice) -> void:
	handle_die_drop(object)

func _on_hourglass_clicked() -> void:
	match state.phase:
		BoardState.Phase.BUILD:
			var results : Array[RollResult] = state.lock_in()
			visuals.set_hand_drag_enabled(false, state)
			visuals.set_player_slot_drag_enabled(false, state)
			visuals.play_rolls(results, state)
			visuals.scroll_camera(false)

		BoardState.Phase.PLAYER_SORT:
			state.phase = BoardState.Phase.SCORING
			visuals.set_player_slot_drag_enabled(false, state)
			start_scoring()
			visuals.scroll_camera(false)

func start_scoring() -> void:
	var results := state.resolve_scoring()

	for result: ColumnScoreResult in results:
		await visuals.play_column_result(result, state)

	await visuals.hide_column_highlight()

	if state.is_match_over():
		finish_match()
	else:
		queue_new_round()
	

func play_column_result(result: ColumnScoreResult) -> void:
	await visuals.play_column_result(result, state)

func handle_locked_die_drop(die: Dice) -> void:
	var dice_id := visuals.get_dice_id(die)

	if dice_id == -1:
		return

	var origin := state.find_die_slot(dice_id)

	# A locked die should already be in a player slot.
	if origin.x != BoardState.Side.PLAYER:
		visuals.refresh_from_state(state)
		return

	var target := visuals.get_slot_at_position(
		DragHandler.get_global_mouse_position()
	)

	# Not dropped onto a slot.
	if target.x == -1:
		visuals.refresh_from_state(state)
		return

	# Enemy slot.
	if target.x != BoardState.Side.PLAYER:
		visuals.refresh_from_state(state)
		return

	# Same slot.
	if target.y == origin.y:
		visuals.refresh_from_state(state)
		return

	# Player slot → player slot.
	if state.swap_dice(
		BoardState.Side.PLAYER as Side,
		origin.y,
		BoardState.Side.PLAYER as Side,
		target.y
	):
		dice_swapped.emit()
		visuals.refresh_from_state(state)

		if swap_limit != -1:
			swaps_left -= 1
			visuals.set_swap_hand(swaps_left)
			if swaps_left == 0:
				visuals.set_player_slot_drag_enabled(false, state)
	else:
		visuals.refresh_from_state(state)

func enemy_sort(swaps: Array[Vector2i]) -> void:
	for swap in swaps:
		if state.swap_dice(
			BoardState.Side.OPPONENT as Side,
			swap.x,
			BoardState.Side.OPPONENT as Side,
			swap.y
		):
			dice_swapped.emit()
			visuals.refresh_from_state(state)

			await get_tree().create_timer(1.0).timeout

	state.phase = BoardState.Phase.PLAYER_SORT
	swaps_left = swap_limit
	visuals.set_swap_hand(swaps_left)
	visuals.set_player_slot_drag_enabled(swaps_left != 0, state)

func _on_rolls_finished() -> void:
	if state.phase != BoardState.Phase.ROLL:
		return

	state.after_roll()
	visuals.sync_faces(state)

	state.phase = BoardState.Phase.ENEMY_SORT

	# Player is locked while the enemy sorts.
	visuals.set_player_slot_drag_enabled(false, state)

	enemy_sort(get_enemy_sort_swaps(states_to_data(state.opponent_slots)))

func states_to_data(input : Array[SlotState]):
	var output = []
	for i in input.size():
		if input[i].status == SlotState.Status.DECAYED:
			output.append(false)
		elif input[i].dice_id == -1:
			output.append(true)
		else:
			output.append(state.get_die(input[i].dice_id))
	return output

func get_enemy_sort_swaps(input) -> Array[Vector2i]:
	var swaps := enemy.sorter.sort(input)

	# Keep only the first swaps the sorter wants, up to the enemy's limit.
	if enemy.swap_limit != -1 and swaps.size() > enemy.swap_limit:
		swaps.resize(enemy.swap_limit)

	return swaps

func queue_new_round() -> void:
	var results : Array[ActionResult] = state.start_round()
	await visuals.start_round(results, state)
	state.socket_enemy_dice()
	visuals.refresh_from_state(state)
	visuals.set_hand_drag_enabled(true, state)
	# Socketed dice can be pulled back to hand during build.
	visuals.set_player_slot_drag_enabled(true, state)
	visuals.set_swap_hand(swap_limit)

func finish_match() -> void:
	visuals.show_match_result(state.player_score > state.opponent_score)
