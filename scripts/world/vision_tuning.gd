class_name VisionTuning
extends Resource
## The vision at the spring of Susurpuquio (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md
## §3–4): the crystal that falls into the water, the light from within it, and the figure of
## light that stands over the spring, speaks and fades. Who it is is never said (GDD §3.3).

@export_group("Crystal")
## A flat slab of crystal: width, thickness, depth.
@export var crystal_size: Vector3 = Vector3(0.28, 0.03, 0.2)
@export var crystal_color: Color = Color(0.8, 0.92, 1.0)
## Its glow while it falls and once it lies at the bottom.
@export_range(0.0, 16.0, 0.1) var crystal_glow: float = 8.0
@export_range(0.0, 16.0, 0.1) var crystal_rest_glow: float = 1.2
## Where it falls from, above the water, and how long it takes.
@export_range(0.5, 12.0, 0.1, "suffix:m") var fall_height: float = 5.0
@export_range(0.2, 6.0, 0.1, "suffix:s") var fall_time: float = 1.6
## How deep under the surface it comes to rest.
@export_range(0.0, 1.0, 0.01, "suffix:m") var rest_depth: float = 0.25

@export_group("Water")
## Light inside the water while the figure is there, and once it is gone.
@export_range(0.0, 16.0, 0.1) var inner_peak: float = 1.6
@export_range(0.0, 16.0, 0.1) var inner_rest: float = 0.5

@export_group("Figure")
## A person of light: light in full, in the folds, and at the edges against the night. Neither
## gold nor silver: it might be the Sun, and it might not.
@export var figure_color: Color = Color(1.0, 0.94, 0.82)
@export var figure_shade: Color = Color(0.1, 0.18, 0.34)
@export var figure_edge: Color = Color(0.78, 0.9, 1.0)
@export_range(0.0, 8.0, 0.05) var figure_glow: float = 1.2
## Taller than a man (1: as tall).
@export_range(0.5, 3.0, 0.01) var figure_scale: float = 1.32
## How high above the water it stands.
@export_range(-0.5, 3.0, 0.01, "suffix:m") var figure_lift: float = 0.0
## How far its clothes and hair drift.
@export_range(0.0, 0.3, 0.005, "suffix:m") var figure_sway: float = 0.05
@export var figure_clip: StringName = &"Idle"
@export_range(0.05, 2.0, 0.05) var figure_pace: float = 0.45
## The arms, from the sides; the forearms, forwards.
@export var arms_open: Vector2 = Vector2(9.0, 26.0)
## Pause after the crystal lands before the figure starts to gather, and how long it takes
## to gather and to go back to the water.
@export_range(0.0, 6.0, 0.1, "suffix:s") var figure_delay: float = 1.4
@export_range(0.2, 12.0, 0.1, "suffix:s") var fade_in: float = 4.5
@export_range(0.2, 12.0, 0.1, "suffix:s") var fade_out: float = 3.4
## Its eyes open once it is whole.
@export_range(0.05, 4.0, 0.05, "suffix:s") var eyes_time: float = 1.1

@export_group("Air")
## The glow over the water behind it, and the mist around.
@export_range(0.0, 2.0, 0.01) var aura: float = 0.4
@export var aura_size: Vector2 = Vector2(3.6, 5.2)
@export_range(0.0, 1.0, 0.01) var mist: float = 0.5
@export var mist_color: Color = Color(0.5, 0.62, 0.78)
@export_range(0, 24, 1) var mist_banks: int = 9
@export_range(0.0, 8.0, 0.1, "suffix:m") var mist_ring: float = 2.3
@export var mist_size: Vector2 = Vector2(3.4, 1.3)
@export_range(1, 1000, 1) var drops: int = 170
@export_range(0.001, 0.05, 0.001, "suffix:m") var drop_size: float = 0.009

@export_group("Night")
## What the figure throws around it, with shadows.
@export_range(0.0, 16.0, 0.1) var cast_light: float = 4.0
@export_range(1.0, 40.0, 0.5, "suffix:m") var cast_range: float = 11.0
@export_range(0.0, 4.0, 0.05, "suffix:m") var cast_height: float = 1.7
## What is left of the moon meanwhile, and of the light of the sky.
@export_range(0.0, 1.0, 0.01) var moon_share: float = 0.55
@export_range(0.0, 1.0, 0.01) var sky_share: float = 0.6

@export_group("Cusi")
## He kneels as the crystal falls.
@export var kneel_clip: StringName = &"Fixing_Kneeling"
@export_range(0.1, 3.0, 0.05) var kneel_speed: float = 1.0
## Second of the clip he stays on: already down, not yet getting up.
@export_range(0.0, 10.0, 0.05, "suffix:s") var kneel_at: float = 0.75
## How far his trunk straightens and his face lifts to the figure, and how long he takes.
@export var look_up: Vector2 = Vector2(34.0, 38.0)
@export_range(0.05, 6.0, 0.05, "suffix:s") var look_up_time: float = 2.2

@export_group("Shots")
## The crystal falling, the figure gathering, one for each line it says, and its going.
@export var fall_shot: VisionShot
@export var gather_shot: VisionShot
@export var line_shots: Array[VisionShot] = []
@export var leave_shot: VisionShot

@export_group("Flags")
## Set by the step where Cusi takes the crystal: it leaves the water, and the water goes
## dark.
@export var taken_flag: StringName = &"crystal_taken"
