class_name CreditsData
extends Resource
## The credits at the end of the chapter (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md
## §5): the game's name, who makes it, and the third-party assets with the licence each
## asks to cite (docs/ASSET_SOURCES.md). Every line is a translation key.

@export var lines: Array[StringName] = []
## Lines shown larger, as the heading of what follows.
@export var headings: Array[StringName] = []
## Seconds on screen before they go by themselves.
@export_range(2.0, 60.0, 0.5, "suffix:s") var hold: float = 14.0
## Seconds before the player may skip them.
@export_range(0.0, 10.0, 0.5, "suffix:s") var skip_after: float = 1.5
