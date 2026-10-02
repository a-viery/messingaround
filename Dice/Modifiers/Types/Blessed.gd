class_name BlessedModifier
extends DiceModifier

func _init() -> void:
	name = "Blessed"
	description = "When this die saves another die, that die gains a +4 Augment on all sides."
	rarity = Tier.COMMON
	spritesheet = preload("uid://curywenabr10i") # TODO: FIX


func on_save(_board: BoardState,_die: DiceState,  _result: ActionResult) -> void:
	pass
	# SaveResult should be implemented as usable by on_saved and on_save
  # SaveResult should be passed into ColumnResults as Visuals Readable
  #var target = SaveResult.saved
  #for face in target.face_augments
	#face += 4
