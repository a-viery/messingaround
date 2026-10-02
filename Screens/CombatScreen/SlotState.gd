class_name SlotState
extends RefCounted


enum Status {
	NORMAL,
	DECAYED
}

var status: Status = Status.NORMAL
var dice_id: int = -1
