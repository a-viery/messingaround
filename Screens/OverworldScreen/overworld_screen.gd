extends Node2D

func _on_combat_button_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://Screens/CombatScreen/combat_screen.tscn"
	)
