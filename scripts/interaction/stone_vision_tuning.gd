class_name StoneVisionTuning
extends Resource
## Values of the vision at the huaca of Carmenca (F15, StoneVision): the fog covers the
## stones of the slope, they are warriors for a while, and it leaves them stones again.

@export_group("Time")
## The fog comes up; the stones wake from `wake_at`, each `stagger` after the last, taking
## `wake_time`; all sleep from `sleep_at` in `sleep_time`; the fog clears from `clear_at`.
@export_range(1.0, 20.0, 0.1, "suffix:s") var duration: float = 9.8
@export_range(0.1, 6.0, 0.1, "suffix:s") var rise_time: float = 2.4
@export_range(0.0, 10.0, 0.1, "suffix:s") var wake_at: float = 2.7
@export_range(0.0, 2.0, 0.01, "suffix:s") var stagger: float = 0.16
@export_range(0.1, 6.0, 0.1, "suffix:s") var wake_time: float = 1.7
@export_range(0.0, 20.0, 0.1, "suffix:s") var sleep_at: float = 7.0
@export_range(0.1, 6.0, 0.1, "suffix:s") var sleep_time: float = 1.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var clear_at: float = 7.8

@export_group("Fog")
@export_range(0.0, 0.3, 0.001) var fog_density: float = 0.062
@export var fog_color: Color = Color(0.7, 0.75, 0.8)
## How much of the fog stays while the warriors stand.
@export_range(0.0, 1.0, 0.01) var fog_open: float = 0.82
## Banks that drift along the ground among the stones, and how thick they are.
@export_range(0, 40, 1) var banks: int = 10
@export var bank_size: Vector2 = Vector2(13.0, 4.0)
@export_range(0.0, 1.0, 0.01) var bank_opacity: float = 0.56

@export_group("Light")
## What is left of the sun, and its colour: they stand dark against the fog.
@export_range(0.0, 1.0, 0.01) var sun_share: float = 0.12
@export var sun_color: Color = Color(0.62, 0.74, 0.95)

@export_group("Camera")
## Cusi turns to the slope as the fog comes up. Then the view is among the stones, wherever
## he stood, from `shot_from` to `shot_until`, and is his again as it clears.
@export_range(0.1, 4.0, 0.1, "suffix:s") var turn_time: float = 1.5
@export_range(-1.0, 0.5, 0.01, "suffix:rad") var pitch: float = 0.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var shot_from: float = 2.1
@export_range(0.0, 20.0, 0.1, "suffix:s") var shot_until: float = 8.0
## Where the camera of that shot stands, from the centre of the stones towards the huaca and
## to its right (m), how high over the ground, and how far it comes closer meanwhile.
@export var shot_place: Vector2 = Vector2(15.5, 2.0)
@export_range(0.2, 5.0, 0.05, "suffix:m") var shot_height: float = 0.9
@export_range(0.0, 10.0, 0.1, "suffix:m") var shot_advance: float = 2.2
@export_range(10.0, 90.0, 0.5, "suffix:°") var shot_fov: float = 42.0
## What it looks at, over the ground at the centre of the stones.
@export_range(0.0, 6.0, 0.05, "suffix:m") var shot_aim: float = 1.7

@export_group("Sound")
## A fight with no source (GDD §3.3): blows from among the stones, far and low.
@export var blows: Array[AudioStream] = []
@export_range(0.05, 2.0, 0.01, "suffix:s") var blow_every: float = 0.24
@export_range(-60.0, 12.0, 0.5, "suffix:dB") var blow_db: float = -4.0
@export_range(0.2, 2.0, 0.01) var blow_pitch: float = 0.68
