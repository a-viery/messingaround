class_name Dice
extends Node2D


@onready var main_sprite: AnimatedSprite2D = $MaskSprite/MainSprite
@onready var mask_sprite: AnimatedSprite2D = $MaskSprite
@onready var particle_sprite: AnimatedSprite2D = $ParticleSprite

@onready var hitbox: Area2D = $Hitbox

@export var drag_enabled := true
@export var nudge_enabled := true

var current_face := 1
signal roll_finished
signal special_finished

# Sound hooks. Connected to the players under Sounds in Dice.tscn.
signal rolled
signal decayed
signal saved
signal picked_up
signal placed

enum team {
	Opponent,
	Player
}

var my_team : team

func _ready() -> void:
	main_sprite.animation_finished.connect(_on_roll_animation_finished)
	mask_sprite.animation_finished.connect(_on_mask_animation_finished)
	particle_sprite.animation_finished.connect(_on_particle_animation_finished)

func set_team(new_team : DiceState.Gameside):
	if new_team == DiceState.Gameside.Player:
		my_team = team.Player
	else:
		my_team = team.Opponent

func set_face(face: int) -> void:
	current_face = face

	main_sprite.play("stable")
	main_sprite.frame = face


func set_modifier(modifier: DiceModifier) -> void:
	main_sprite.sprite_frames = modifier.spritesheet


var drag_enabled_before_roll := true
func play_roll_animation() -> void:
	drag_enabled_before_roll = drag_enabled
	drag_enabled = false

	main_sprite.stop()
	main_sprite.frame = 0
	main_sprite.play("roll")
	rolled.emit()


func _on_roll_animation_finished() -> void:
	if main_sprite.animation != &"roll":
		return

	set_face(current_face)
	drag_enabled = drag_enabled_before_roll
	roll_finished.emit()


func _on_mask_animation_finished() -> void:
	if mask_sprite.animation != &"decay":
		return
	hide()
	special_finished.emit()

func _on_particle_animation_finished() -> void:
	if particle_sprite.animation == "null":
		return
	particle_sprite.stop()
	particle_sprite.play("null")
	particle_sprite.hide()
	special_finished.emit()


func play_decay_animation() -> void:
	mask_sprite.play("decay")
	decayed.emit()

func restore() -> void:
	mask_sprite.play("stable")
	show()

func play_saving_animation() -> void:
	particle_sprite.show()
	particle_sprite.play("saving")

func play_save_animation() -> void:
	particle_sprite.show()
	particle_sprite.play("saved")
	saved.emit()

func _on_hitbox_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int
) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if drag_enabled:
				DragHandler.start_drag(self)
				picked_up.emit()


var NUDGE_FORCE := 50.0
var NUDGE_RADIUS := 100.0

var HAND_LEFT_X := 150.0
var HAND_RIGHT_X := 1770.0


func _physics_process(_delta: float) -> void:
	var HAND_TOP_Y : float
	var HAND_BOTTOM_Y : float
	if my_team == team.Opponent:
		HAND_TOP_Y = -400.0
		HAND_BOTTOM_Y = -300.0
	else:
		HAND_TOP_Y = 1220.0
		HAND_BOTTOM_Y = 1280.0
	if not nudge_enabled:
		return

	if DragHandler.dragged_object == self:
		return

	if global_position.x < HAND_LEFT_X:
		var distance := HAND_LEFT_X - global_position.x
		var proximity = clamp(distance / NUDGE_RADIUS, 0.0, 1.0)

		global_position.x += NUDGE_FORCE * proximity

	elif global_position.x > HAND_RIGHT_X:
		var distance := global_position.x - HAND_RIGHT_X
		var proximity = clamp(distance / NUDGE_RADIUS, 0.0, 1.0)

		global_position.x -= NUDGE_FORCE * proximity

	if global_position.y < HAND_TOP_Y:
		var distance := HAND_TOP_Y - global_position.y
		var proximity = clamp(distance / NUDGE_RADIUS, 0.0, 1.0)

		global_position.y += NUDGE_FORCE * proximity

	elif global_position.y > HAND_BOTTOM_Y:
		var distance := global_position.y - HAND_BOTTOM_Y
		var proximity = clamp(distance / NUDGE_RADIUS, 0.0, 1.0)

		global_position.y -= NUDGE_FORCE * proximity
	for area: Area2D in hitbox.get_overlapping_areas():
		var other_die := area.get_parent() as Dice
		if other_die == null or other_die == self:
			continue
		if not other_die.nudge_enabled:
			continue
		var offset := other_die.global_position - global_position
		var distance := offset.length()
		if distance == 0.0:
			offset = Vector2.RIGHT
			distance = 0.001
		var direction := offset / distance
		var overlap_proximity = 1.0 - clamp(distance / NUDGE_RADIUS,0.0,1.0	)
		var force = NUDGE_FORCE * overlap_proximity
		other_die.global_position += direction * force
