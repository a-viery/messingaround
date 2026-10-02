class_name LuckyModifier
extends DiceModifier

func _init() -> void:
	name = "Lucky"
	description = "When this die scores a 1, it banks two saves instead of one"
	rarity = Tier.COMMON
	spritesheet = preload("uid://5jgm1sa7vjrb")

func on_score(board: BoardState,die: DiceState,  _result: ActionResult) -> void:
	if die.rolled_face != 1:
		return
	else:
		if die.team == die.Gameside.Player:
			board.bank_save(board.Side.PLAYER as Side,die)
		elif die.team == die.Gameside.Opponent:
			board.bank_save(board.Side.OPPONENT as Side,die)
