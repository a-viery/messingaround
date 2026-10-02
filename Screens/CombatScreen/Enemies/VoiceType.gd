extends Resource
class_name VoiceType

#One-Liners, to be used independently
@export var Cheers: Array[AudioStream]
@export var Laments: Array[AudioStream]
@export var Heckles: Array[AudioStream]

#Words, to be combined into babble-esque sentences.
@export var Longs: Array[AudioStream]
@export var Shorts: Array[AudioStream]

func cheer() -> AudioStream:
	return Cheers.pick_random()
	
func lament() -> AudioStream:
	return Laments.pick_random()
	
func heckle() -> AudioStream:
	return Heckles.pick_random()
	
func long_word() -> AudioStream:
	return Longs.pick_random()
	
func short_word() -> AudioStream:
	return Shorts.pick_random()
	
