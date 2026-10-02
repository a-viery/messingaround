class_name DiceData
extends Resource


@export var faces: Array[int] = [1, 2, 3, 4, 5, 6]
@export var face_bonuses: Array[int] = [0, 0, 0, 0, 0, 0]
@export var modifier: DiceModifier = BasicModifier.new()


func _init(	new_faces: Array[int] = [1, 2, 3, 4, 5, 6],	new_face_bonuses: Array[int] = [0, 0, 0, 0, 0, 0],new_modifier: DiceModifier = null) -> void:
	faces = new_faces.duplicate()
	face_bonuses = new_face_bonuses.duplicate()
	modifier = new_modifier if new_modifier != null else BasicModifier.new()
