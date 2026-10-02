class_name DiceInspector
extends Control

@onready var modifier: Label = $Modifier
@onready var description: Label = $Description

@onready var face_1: TextureRect = $FaceHolder/Face1
@onready var face_2: TextureRect = $FaceHolder/Face2
@onready var face_3: TextureRect = $FaceHolder/Face3
@onready var face_4: TextureRect = $FaceHolder/Face4
@onready var face_5: TextureRect = $FaceHolder/Face5
@onready var face_6: TextureRect = $FaceHolder/Face6

@onready var bonus_1: Label = $BonusHolder/Bonus1
@onready var bonus_2: Label = $BonusHolder/Bonus2
@onready var bonus_3: Label = $BonusHolder/Bonus3
@onready var bonus_4: Label = $BonusHolder/Bonus4
@onready var bonus_5: Label = $BonusHolder/Bonus5
@onready var bonus_6: Label = $BonusHolder/Bonus6


func inspect_dice(dice_state: DiceState) -> void:
	visible = true

	modifier.text = dice_state.modifier.name
	description.text = dice_state.modifier.show_description()
	var faces: Array[TextureRect] = [
		face_1,
		face_2,
		face_3,
		face_4,
		face_5,
		face_6
	]

	var bonuses: Array[Label] = [
		bonus_1,
		bonus_2,
		bonus_3,
		bonus_4,
		bonus_5,
		bonus_6
	]

	var spritesheet: SpriteFrames = dice_state.modifier.spritesheet

	for i in faces.size():
		var face_value: int = dice_state.faces[i]
		var bonus_value: int = dice_state.face_mods[i]

		faces[i].texture = spritesheet.get_frame_texture(
			&"stable",
			face_value
		)

		bonuses[i].text = str(bonus_value)


#func hide_inspector() -> void:
	#visible = false
