extends Node2D

const OVERWORLD_SCREEN = preload("uid://b3eillsq6uuom")

func _on_play_button_pressed() -> void:
	DicePool.start_new_run()
	get_tree().change_scene_to_packed(OVERWORLD_SCREEN)
