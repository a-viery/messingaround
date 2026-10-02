extends Resource
class_name QuipSet

@export var Lose : String = "I Lost!"
@export var Decay : String = "[Lament] Bye Bye, Column! It sure is a shame to see you go on a way that takes you far!"

func lose():
	return Lose
	
func decay():
	return Decay
