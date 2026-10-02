class_name ColumnScoreResult
extends RefCounted


var column := -1


# Dice involved in this column
var player_die_id := -1
var opponent_die_id := -1


# What happened to the dice
var player_scored := false
var opponent_scored := false


# Whether the column itself decayed
var column_decayed := false


# Decay Results
var player_decay_result: DecayResult = null
var opponent_decay_result: DecayResult = null


# Score changes
var player_score_before := 0.0
var opponent_score_before := 0.0

var player_score_change := 0.0
var opponent_score_change := 0.0

var player_score_after := 0.0
var opponent_score_after := 0.0


# Banked saves
var player_saves_before: Array[DiceState] = []
var opponent_saves_before: Array[DiceState] = []

var player_consumed_save: DiceState = null
var opponent_consumed_save: DiceState = null

var player_saves_after: Array[DiceState] = []
var opponent_saves_after: Array[DiceState] = []
