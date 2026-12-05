class_name BoardVisuals
extends Node2D


const DICE_SCENE := preload("uid://c36g7qfwow64g")

@onready var highlight: Sprite2D = $Elements/Highlight

@onready var decay_overlay: Texture2D = preload("uid://bhp7l2jwxqy0y")
@onready var enemy_score: Label = $Elements/Abacus/EnemyScore
@onready var player_score: Label = $Elements/Abacus/PlayerScore
@onready var target_score: Label = $Elements/Abacus/TargetScore

@onready var round_hand: RoundHand = $Elements/RoundCount/RoundHand
@onready var enemy: EnemySprite = $Elements/Enemy

var dice: Dictionary[int, Dice] = {}
signal rolls_finished

# Sound hooks. Connected to the players under BoardVisuals/Sounds in combat_screen.tscn.
signal scored
signal drawer_opened
signal drawer_closed
var rolls_remaining := 0

# Hand Properties
const HAND_MAX_DICE := 10
const HAND_START_X := 250.0
const HAND_END_X := 1670.0
const HAND_Y := 1250.0

# Camera Properties
const CAMERA_SCROLL_AMOUNT := 300.0
const CAMERA_SCROLL_THRESHOLD := 100.0

@onready var camera: Camera2D = $Camera

var camera_scrolled := false

# Slot Properties
const SLOT_RADIUS := 75.0

const SLOT_X := [
	478.0,
	667.0,
	859.0,
	1049.0,
	1239.0,
	1429.0
]

const OPPONENT_Y := 686.0
const PLAYER_Y := 867.0
var decay_overlays: Array[Sprite2D] = []

func _ready() -> void:
	highlight.modulate.a = 0.0

func _process(_delta: float) -> void:
	var mouse_y := get_viewport().get_mouse_position().y
	var viewport_height := get_viewport_rect().size.y

	if mouse_y > viewport_height - CAMERA_SCROLL_THRESHOLD:
		scroll_camera(true)
	elif mouse_y < CAMERA_SCROLL_THRESHOLD:
		scroll_camera(false)
		
		
func initialize(state: BoardState) -> void:
	clear_dice()

	var hand_dice: Array[int] = []

	# Create every visual die.
	for dice_id: int in state.dice:
		var dice_state: DiceState = state.dice[dice_id]

		var die: Dice = DICE_SCENE.instantiate()
		add_child(die)
		
		die.z_index = 5
		
		dice[dice_id] = die

		die.set_face(dice_state.rolled_face)
		die.set_modifier(dice_state.data.modifier)
		die.set_team(dice_state.team)
		var slot := state.find_die_slot(dice_id)

		if slot.x == -1:
			# This die is currently in the player's hand.
			hand_dice.append(dice_id)
			continue

		# This die is already socketed on the board.
		var side: int = slot.x
		var slot_index: int = slot.y

		die.drag_enabled = side == BoardState.Side.PLAYER
		die.nudge_enabled = false

		var y := (
			PLAYER_Y
			if side == BoardState.Side.PLAYER
			else OPPONENT_Y
		)

		die.global_position = Vector2(
			SLOT_X[slot_index],
			y
		)

	# Position only the actual hand dice.
	for i in hand_dice.size():
		var dice_id: int = hand_dice[i]
		var die: Dice = dice[dice_id]

		die.drag_enabled = true
		die.nudge_enabled = true
		die.global_position = get_hand_position(
			i,
			hand_dice.size()
		)
			


func add_die(state: DiceState, position: Vector2) -> void:
	var visual: Dice = DICE_SCENE.instantiate()

	dice[state.id] = visual
	add_child(visual)

	visual.set_face(state.rolled_face)
	visual.set_modifier(state.modifier)
	visual.position = position

func remove_die(dice_id: int) -> void:
	var visual: Dice = dice.get(dice_id) as Dice

	if visual == null:
		return

	dice.erase(dice_id)
	visual.queue_free()


func get_die(dice_id: int) -> Dice:
	return dice.get(dice_id) as Dice

func get_dice_id(visual: Dice) -> int:
	for dice_id: int in dice:
		if dice[dice_id] == visual:
			return dice_id
	return -1

func clear_dice() -> void:
	for visual: Dice in dice.values():
		visual.queue_free()

	dice.clear()

func get_hand_position(index: int, count: int) -> Vector2:
	var spacing := (HAND_END_X - HAND_START_X) / float(HAND_MAX_DICE - 1)
	var total_width := spacing * float(count - 1)

	var start_x := (HAND_START_X + HAND_END_X) / 2.0 - total_width / 2.0
	var x := start_x + spacing * index

	return Vector2(x, HAND_Y)

func scroll_camera(down: bool) -> void:
	if camera_scrolled == down:
		return

	camera_scrolled = down

	if down:
		drawer_opened.emit()
	else:
		drawer_closed.emit()

	var target_y := CAMERA_SCROLL_AMOUNT if down else 0.0

	var tween := create_tween()
	tween.tween_property(
		camera,
		"position:y",
		target_y,
		0.25
	)


func get_slot_at_position(position: Vector2) -> Vector2i:
	for i in 6:
		var opponent_position := Vector2(SLOT_X[i], OPPONENT_Y)

		if abs(position.x - opponent_position.x) <= SLOT_RADIUS \
		and abs(position.y - opponent_position.y) <= SLOT_RADIUS:
			return Vector2i(BoardState.Side.OPPONENT, i)

		var player_position := Vector2(SLOT_X[i], PLAYER_Y)

		if abs(position.x - player_position.x) <= SLOT_RADIUS \
		and abs(position.y - player_position.y) <= SLOT_RADIUS:
			return Vector2i(BoardState.Side.PLAYER, i)

	return Vector2i(-1, -1)

func socket_die(dice_id: int,side: BoardState.Side,slot_index: int) -> void:
	var die: Dice = dice.get(dice_id)

	if die == null:
		return

	var y := PLAYER_Y if side == BoardState.Side.PLAYER else OPPONENT_Y

	var target_position := Vector2(
		SLOT_X[slot_index],
		y
	)

	die.nudge_enabled = false
	die.placed.emit()

	var tween := die.create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		die,
		"global_position",
		target_position,
		0.2
	)

func return_die_to_hand(id: int) -> void:
	var die: Dice = dice.get(id)

	if die == null:
		return

	die.nudge_enabled = true




func refresh_from_state(state: BoardState) -> void:
	for dice_id: int in dice:
		var die: Dice = dice[dice_id]

		if die == null:
			continue

		var origin := state.find_die_slot(dice_id)

		if origin.x == -1:
			die.nudge_enabled = true
			continue

		var side: int = origin.x
		var slot_index: int = origin.y

		die.nudge_enabled = false

		var y := PLAYER_Y if side == BoardState.Side.PLAYER else OPPONENT_Y
		var target_position := Vector2(
			SLOT_X[slot_index],
			y
		)

		var tween := die.create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(
			die,
			"global_position",
			target_position,
			0.2
		)


func play_rolls(results: Array[RollResult], board : BoardState) -> void:
	rolls_remaining = 0

	for i in results.size():
		var result := results[i]
		var die := get_die(result.die_ID)

		if die == null:
			continue

		rolls_remaining += 1
		play_roll(result, die, i * 0.1)

	if rolls_remaining == 0:
		rolls_finished.emit()
		return

	while rolls_remaining > 0:
		await get_tree().process_frame

	rolls_finished.emit()
	

func play_roll(result: RollResult, die: Dice, delay: float) -> void:
	await get_tree().create_timer(delay).timeout

	if result.animate_reroll:
		die.set_face(result.old_face)
		die.play_roll_animation()
		await _wait_for_rolls([die])
		await get_tree().create_timer(0.2).timeout

	die.set_face(result.face)
	die.play_roll_animation()
	await _wait_for_rolls([die])

	rolls_remaining -= 1


# Updates shown faces after after-roll effects. Only touches dice whose face changed.
func sync_faces(state: BoardState) -> void:
	for dice_id: int in dice:
		var dice_state := state.get_die(dice_id)
		if dice_state != null and dice[dice_id].current_face != dice_state.rolled_face:
			dice[dice_id].set_face(dice_state.rolled_face)


func set_hand_drag_enabled(enabled: bool, state: BoardState) -> void:
	for dice_id: int in dice:
		var die: Dice = dice[dice_id]
		var slot := state.find_die_slot(dice_id)
		var team := state.get_die(dice_id).team
		# Dice not currently socketed are hand dice.
		if slot.x == -1:
			if team == DiceState.Gameside.Player:
				die.drag_enabled = enabled


func _wait_for_rolls(rolling_dice: Array[Dice]) -> void:
	while true:
		var all_finished := true

		for die: Dice in rolling_dice:
			if die.main_sprite.animation == &"roll":
				all_finished = false
				break

		if all_finished:
			return

		await get_tree().process_frame

func set_player_slot_drag_enabled(enabled: bool, state: BoardState) -> void:
	for dice_id: int in dice:
		var die: Dice = dice[dice_id]

		if die == null:
			continue

		var slot := state.find_die_slot(dice_id)

		if slot.x == BoardState.Side.PLAYER:
			die.drag_enabled = enabled


func play_column_result(result: ColumnScoreResult, state: BoardState) -> void:
	show_column_highlight(result.column)

	if result.column_decayed:
		if randi_range(0,20) == 5:
			await enemy.decay_react()
		await play_decay_overlay(result.column)

	var player_die: Dice = null
	var opponent_die: Dice = null

	if result.player_die_id != -1:
		player_die = get_die(result.player_die_id)

	if result.opponent_die_id != -1:
		opponent_die = get_die(result.opponent_die_id)

	var player_saved := result.player_decay_result != null and result.player_decay_result.saved
	var opponent_saved := result.opponent_decay_result != null and result.opponent_decay_result.saved

	var player_saved_by: Dice = null
	var opponent_saved_by: Dice = null

	if result.player_decay_result != null and result.player_decay_result.saved_by != null:
		player_saved_by = get_die(result.player_decay_result.saved_by.id)

	if result.opponent_decay_result != null and result.opponent_decay_result.saved_by != null:
		opponent_saved_by = get_die(result.opponent_decay_result.saved_by.id)
		
	if player_die != null:
		if result.player_decay_result != null:
			if player_saved:
				player_die.play_save_animation()

				if player_saved_by != null and player_saved_by != player_die:
					player_saved_by.play_saving_animation()
			else:
				player_die.play_decay_animation()

	if opponent_die != null:
		if result.opponent_decay_result != null:
			if opponent_saved:
				opponent_die.play_save_animation()

				if opponent_saved_by != null and opponent_saved_by != opponent_die:
					opponent_saved_by.play_saving_animation()
			else:
				opponent_die.play_decay_animation()

	if result.player_decay_result != null or result.opponent_decay_result != null:
		await get_tree().create_timer(1.0).timeout

	if result.player_score_change != 0:
		await animate_score(player_score, result.player_score_change)

	if result.opponent_score_change != 0:
		await animate_score(enemy_score, result.opponent_score_change)

	await get_tree().create_timer(0.25).timeout

func play_decay_overlay(column: int) -> void:
	var overlays: Array[Sprite2D] = []

	var positions := [
		Vector2(SLOT_X[column], OPPONENT_Y),
		Vector2(SLOT_X[column], PLAYER_Y)
	]

	for position in positions:
		var overlay := Sprite2D.new()

		overlay.texture = decay_overlay
		overlay.position = position
		overlay.modulate.a = 0.0
		overlay.z_index = 0

		add_child(overlay)
		overlays.append(overlay)
		decay_overlays.append(overlay)

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	for overlay: Sprite2D in overlays:
		tween.parallel().tween_property(
			overlay,
			"modulate:a",
			1.0,
			0.35
		)

	await tween.finished

func animate_score(label: Label,change: float) -> void:
	var old_score := float(label.text)
	var new_score := old_score + change

	scored.emit()

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_method(
		func(value: float) -> void:
			label.text = str(int(value)),
		old_score,
		new_score,
		0.4
	)

	await tween.finished

	label.text = str(int(new_score))

func show_column_highlight(column: int) -> void:
	highlight.position.x = SLOT_X[column]

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		highlight,
		"modulate:a",
		0.4,
		0.15
	)


func hide_column_highlight() -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		highlight,
		"modulate:a",
		0.0,
		0.15
	)

	await tween.finished

func start_round(results : Array[ActionResult], state: BoardState) -> void:
	for die : Dice in dice.values():
		# Dice hidden by their decay animation come back as their refreshed version.
		if not die.visible:
			die.restore()
		die.set_face(0)

	# Surviving dice stay socketed, decayed dice return to hand.
	refresh_from_state(state)

	await get_tree().create_timer(1.0).timeout

func start_game(results: Array[ActionResult], state: BoardState) -> void:
	if not decay_overlays.is_empty():
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)

		for overlay: Sprite2D in decay_overlays:
			tween.parallel().tween_property(overlay,"modulate:a",0.0,0.35)

		await tween.finished

		for overlay: Sprite2D in decay_overlays:
			overlay.queue_free()

		decay_overlays.clear()

	for die: Dice in dice.values():
		return_die_to_hand(get_dice_id(die))

	await get_tree().create_timer(0.5).timeout

		
func set_swap_hand(swaps_left : int) -> void:
	round_hand.set_round(swaps_left)

func set_target_score(target: float) -> void:
	target_score.text = str(int(target))

# Placeholder until there's a proper end screen.
func show_match_result(player_won: bool) -> void:
	target_score.text = "WIN" if player_won else "LOSE"

func load_enemy(enemydata: EnemyData):
	enemy.load_enemy(enemydata)
