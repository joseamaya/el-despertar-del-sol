class_name BirdVoice
extends Resource
## A bird heard in some places (F15 task 9): a few takes of its call, picked at random.

@export var calls: Array[AudioStream] = []
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var volume_db: float = -6.0
