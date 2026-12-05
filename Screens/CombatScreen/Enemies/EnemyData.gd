class_name EnemyData
extends Resource


@export var name: String = "Debug Enemy"
@export var loadout: Array[DiceData] = []
@export var sorter: Sorter = Sorter.new()
## Swaps this enemy gets each sort phase. -1 for unlimited.
@export var swap_limit := 2
## Score either side must reach to win the match.
@export var target_score := 60
@export var voicelines: VoiceType = VoiceType.new()
@export var quips: QuipSet = QuipSet.new()
@export var spritesheet: SpriteFrames = SpriteFrames.new()
