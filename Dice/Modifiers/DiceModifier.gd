class_name DiceModifier
extends Resource

enum Tier {
	DEBUG,
	STARTER,
	COMMON,
	RARE,
	LEGENDARY,
	EVENT
}

@export_category("Descriptors")
@export var name : String = "Debug Modifier"
@export var description : String = "If you can read this, please report a typeless DiceModifier!"

@export_category("Properties")
@export var score_bonus : float = 0.0
@export var mult_bonus : float = 0.0
@export var rarity : Tier = Tier.DEBUG

@export_category("Visuals")
@export var spritesheet: SpriteFrames

func show_description() -> String:
	return description

func on_roll(_board: BoardState,_die: DiceState, result: RollResult) -> void:
	return

func on_after_roll(_board: BoardState,_die: DiceState, _result: ActionResult) -> void:
	pass

func on_decay(_board: BoardState,_die: DiceState, result: DecayResult) -> void:
	return

func on_round_end(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass

func on_game_start(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass
	
func on_match_end(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass

func on_save(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass

func on_saved(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass

func on_score(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass
