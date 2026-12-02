class_name IntroData
extends Resource
## The chapter's opening lines (F11, decision P0 of docs/fases/F11-hilo-narrativo.md, as
## the developer asked after seeing it over the level): shown one after another, centred
## on black, before the first level. Every line is a translation key.

@export var lines: Array[StringName] = []
## Seconds each line is on screen, its fades included.
@export_range(1.0, 20.0, 0.5, "suffix:s") var seconds_per_line: float = 4.5
## Seconds each line takes to fade in, and again to fade out.
@export_range(0.0, 3.0, 0.1, "suffix:s") var fade: float = 1.0
## Seconds the black takes to open on the level at the end.
@export_range(0.0, 5.0, 0.1, "suffix:s") var fade_out: float = 1.5
## Seconds before the player may skip it (the press that chose "New game" must not).
@export_range(0.0, 5.0, 0.1, "suffix:s") var skip_after: float = 0.5
