class_name AllyFollowTuning
extends Resource
## How the men who go with Cusi walk beside him (F15, `docs/DECISIONS/0033`).

@export_group("Place")
## At his sides, in pairs: out of the middle of the view, where the camera looks.
@export_range(0.5, 6.0, 0.1, "suffix:m") var aside: float = 2.4
@export_range(0.0, 6.0, 0.1, "suffix:m") var behind: float = 1.4
@export_range(0.5, 6.0, 0.1, "suffix:m") var row_gap: float = 2.0
## They stop this close to their place, and set off again when it is this far.
@export_range(0.1, 3.0, 0.05, "suffix:m") var settle_distance: float = 0.6
@export_range(0.5, 6.0, 0.1, "suffix:m") var start_distance: float = 1.6
## In a fight (whoever has no Chanca) or while Cusi talks, they stay where they are unless
## their place is this far.
@export_range(1.0, 30.0, 0.5, "suffix:m") var settled_leash: float = 7.0
## Farther than this (they got stuck) they appear behind him.
@export_range(10.0, 100.0, 1.0, "suffix:m") var lost_distance: float = 35.0

@export_group("Pace")
## Cusi's own speed, plus this much for each metre they are behind.
@export_range(0.0, 4.0, 0.1) var catch_up: float = 0.8
@export_range(0.5, 6.0, 0.1, "suffix:m/s") var min_speed: float = 1.6
@export_range(1.0, 12.0, 0.1, "suffix:m/s") var max_speed: float = 8.0
