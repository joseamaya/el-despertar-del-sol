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
@export_range(0.0, 16.0, 0.1) var crystal_glow: float = 4.0
@export_range(0.0, 16.0, 0.1) var crystal_rest_glow: float = 1.2
## Where it falls from, above the water, and how long it takes.
@export_range(0.5, 12.0, 0.1, "suffix:m") var fall_height: float = 5.0
@export_range(0.2, 6.0, 0.1, "suffix:s") var fall_time: float = 1.6
## How deep under the surface it comes to rest.
@export_range(0.0, 1.0, 0.01, "suffix:m") var rest_depth: float = 0.25

@export_group("Water")
## Light inside the water while the figure is there, and once it is gone.
@export_range(0.0, 16.0, 0.1) var inner_peak: float = 4.0
@export_range(0.0, 16.0, 0.1) var inner_rest: float = 0.8

@export_group("Figure")
## The figure is the shared mannequin, all of it light: no features, no clothes.
@export var figure_color: Color = Color(0.85, 0.93, 1.0)
@export_range(0.0, 16.0, 0.1) var figure_glow: float = 2.5
@export_range(0.0, 1.0, 0.01) var figure_alpha: float = 0.85
## How high above the water it stands.
@export_range(0.0, 3.0, 0.01, "suffix:m") var figure_lift: float = 0.08
@export var figure_clip: StringName = &"Idle"
## Pause after the crystal lands before the figure starts to show, and how long it takes
## to show and to fade.
@export_range(0.0, 6.0, 0.1, "suffix:s") var figure_delay: float = 1.0
@export_range(0.2, 8.0, 0.1, "suffix:s") var fade_in: float = 2.5
@export_range(0.2, 8.0, 0.1, "suffix:s") var fade_out: float = 3.0

@export_group("Flags")
## Set by the step where Cusi takes the crystal: it leaves the water, and the water goes
## dark.
@export var taken_flag: StringName = &"crystal_taken"
