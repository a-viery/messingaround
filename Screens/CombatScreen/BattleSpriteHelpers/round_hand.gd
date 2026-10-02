class_name RoundHand
extends Sprite2D

const ROUND_COUNT_1 = preload("uid://uko25lxv27sn")
const ROUND_COUNT_2 = preload("uid://csq7y7ctjvxes")
const ROUND_COUNT_3 = preload("uid://bqwy8t6romw2i")
const ROUND_COUNT_4 = preload("uid://75ebodhkd4f")
const ROUND_HALT = preload("uid://vr4oc3mycsun")

const spritesheet = [ROUND_HALT,ROUND_COUNT_1,ROUND_COUNT_2,ROUND_COUNT_3,ROUND_COUNT_4]

func set_round(round_num : int) -> void:
	texture = spritesheet[round_num]
