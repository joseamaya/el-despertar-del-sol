class_name SectorPeople
extends Resource
## The people of a sector who have no part in the story (F4 task 12c) and how they are
## drawn: no shadows, and only up close.

@export var people: Array[SectorPerson] = []
@export var walk_clip: StringName = &"Walk"
## Walking speed matching the walk clip.
@export_range(0.5, 3.0, 0.05, "suffix:m/s") var walk_speed: float = 1.25
## Beyond this distance they are not drawn.
@export_range(10.0, 200.0, 5.0, "suffix:m") var draw_distance: float = 70.0
## How near Cusi someone must come to say their line.
@export_range(2.0, 40.0, 0.5, "suffix:m") var talk_radius: float = 12.0
## Their body (F8 task 11): Cusi cannot walk through them. A capsule on the characters'
## physics layer; 0 radius: none, as in F4.
@export_range(0.0, 1.0, 0.05, "suffix:m") var body_radius: float = 0.3
@export_range(1.0, 2.5, 0.05, "suffix:m") var body_height: float = 1.7
## A walker stops while Cusi stands this close ahead of them, and goes on once he is out
## of the way.
@export_range(0.0, 4.0, 0.1, "suffix:m") var yield_distance: float = 1.3
## If Cusi stays in the way this long, the walker goes round him (F10 task 11)...
@export_range(0.0, 10.0, 0.1, "suffix:s") var yield_patience: float = 1.5
## ...stepping this far to his side, then back to the route. 0: they wait for him forever.
@export_range(0.0, 3.0, 0.1, "suffix:m") var detour_width: float = 1.1
## Seconds a line stays on screen.
@export_range(1.0, 15.0, 0.5, "suffix:s") var line_time: float = 4.5
## The ones who walk set off when the slice starts the encounter of this zone (after
## Vicaquirao's training, so they are noticed); until then they are not there. 0: they
## set off as soon as the sector is built.
@export_range(0, 10, 1) var start_zone: int = 0
## Or they set off once the slice has this flag (F10 task 7b: the ones who leave the village
## after Cusi lets them). Empty: only `start_zone` counts.
@export var start_flag: StringName = &""
## Until they set off they stand at the start of their route, in view, instead of not
## being there.
@export var wait_in_view: bool = false
