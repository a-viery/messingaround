extends AnimatedSprite2D
class_name EnemySprite

const VOICE_INTERVAL := 0.7
const SHORT_WORD_MAX_LENGTH := 5

var voicelines: VoiceType = VoiceType.new()
var quips: QuipSet = QuipSet.new()

@onready var enemy_audio_1: AudioStreamPlayer2D = $EnemyAudio1
@onready var enemy_audio_2: AudioStreamPlayer2D = $EnemyAudio2
@onready var enemy_audio_3: AudioStreamPlayer2D = $EnemyAudio3
@onready var enemy_audio_4: AudioStreamPlayer2D = $EnemyAudio4

var enemy_audio_index := 0


func load_enemy(enemy: EnemyData) -> void:
	sprite_frames = enemy.spritesheet
	play(&"idle")

	voicelines = enemy.voicelines
	quips = enemy.quips


func decay_react() -> void:
	play_reaction(quips.decay())


func play_reaction(reaction: String) -> void:
	var tag := ""
	var text := reaction

	# Extract the [Tag]
	var tag_start := reaction.find("[")
	var tag_end := reaction.find("]")

	if tag_start != -1 and tag_end != -1:
		tag = reaction.substr(
			tag_start + 1,
			tag_end - tag_start - 1
		)

		text = (
			reaction.substr(0, tag_start)
			+ reaction.substr(tag_end + 1)
		).strip_edges()

	# Build the voice line
	var voice_line: Array[Dictionary] = []

	match tag:
		"Lament":
			voice_line.append({
				"stream": voicelines.lament(),
				"interval": VOICE_INTERVAL
			})

	# Add a voice sound for each word
	for word in text.split(" ", false):
		var clean_word := word.strip_edges()
		var word_for_length := clean_word

		# Ignore punctuation when determining word length
		for character in [",", ".", "!", "?", ";", ":", "\"", "'", "(", ")", "[", "]"]:
			word_for_length = word_for_length.replace(character, "")

		var interval := VOICE_INTERVAL
		var stream: AudioStream

		if word_for_length.length() <= SHORT_WORD_MAX_LENGTH:
			stream = voicelines.short_word()
			interval /= 4
		else:
			stream = voicelines.long_word()

		voice_line.append({
			"stream": stream,
			"interval": interval
		})

	play_voice_line(voice_line)

	# show_reaction_text(text)

const PITCH_MIN := 0.9
const PITCH_MAX := 1.1

func play_voice_line(voice_line: Array[Dictionary]) -> void:
	for voice in voice_line:
		var pitch := randf_range(PITCH_MIN, PITCH_MAX)

		play_voice(voice["stream"], pitch)

		# Higher pitch = faster playback = shorter interval
		var interval: float = voice["interval"] / pitch
		await get_tree().create_timer(interval).timeout


func play_voice(stream: AudioStream, pitch: float) -> void:
	var audio_player: AudioStreamPlayer2D

	match enemy_audio_index:
		0:
			audio_player = enemy_audio_1
		1:
			audio_player = enemy_audio_2
		2:
			audio_player = enemy_audio_3
		3:
			audio_player = enemy_audio_4

	audio_player.stream = stream
	audio_player.pitch_scale = pitch
	audio_player.play()

	enemy_audio_index = (enemy_audio_index + 1) % 4
