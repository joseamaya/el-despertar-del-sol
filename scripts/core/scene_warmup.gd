class_name SceneWarmup
extends Node
## Creates and frees one instance of each scene as the level loads (F11 task 8): the first
## warrior of a level cost ~5 ms more than the rest, paid in the frame a fight started.
## Paying it during the load screen keeps the fight's first frame lighter.

@export var scenes: Array[PackedScene] = []


func _ready() -> void:
	for scene: PackedScene in scenes:
		if scene != null:
			scene.instantiate().free()
