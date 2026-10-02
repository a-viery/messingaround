class_name RollResult
extends ActionResult

var animate_reroll : bool = false
var old_face : int = -1
var face : int = -1
var index : int = -1 # Which face (0-5) was rolled. Rerolls should update this.
