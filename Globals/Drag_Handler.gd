extends Node

var dragged_object: Dice = null
var drag_offset := Vector2.ZERO

signal drag_started(object: Node2D)
signal drag_finished(object: Node2D)

func start_drag(die: Dice) -> void:
	dragged_object = die
	die.z_index = 100
	drag_offset = die.global_position - get_global_mouse_position()
	drag_started.emit(die)

func _process(_delta: float) -> void:
	if dragged_object == null:
		return

	dragged_object.global_position = get_global_mouse_position() + drag_offset
	
func _unhandled_input(event: InputEvent) -> void:
	if dragged_object == null:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			var object: Node2D = finish_drag()

func get_global_mouse_position() -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() \
		* get_viewport().get_mouse_position()
	
func finish_drag() -> Dice:
	var finished_die: Dice = dragged_object

	dragged_object = null
	drag_offset = Vector2.ZERO
	finished_die.z_index = 5
	drag_finished.emit(finished_die)

	return finished_die
