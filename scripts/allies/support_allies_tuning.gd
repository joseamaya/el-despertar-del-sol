class_name SupportAlliesTuning
extends Resource
## The men who come to fight at Cusi's side (F4 task 6, DECISIONS/0012; F10 task 9 made
## them groups by Apoyo): who, for which zones, and where they appear.

## Built from the chanca warrior scene with this data: how hard and how often they strike.
@export var data: EnemyData
## Who may come; each group says how many and on what condition.
@export var groups: Array[SupportAllyGroup] = []
## Encounter zones (1-based) they come to. Each new zone they come again, behind Cusi.
@export var zones: PackedInt32Array = PackedInt32Array([3])
## How many of those without a Chanca of their own may help Cusi with his at once (F15,
## DECISIONS/0034): more would bury a lone one. 0: they only watch.
@export_range(0, 6, 1) var max_helpers: int = 2
## They appear this far behind the player (downhill, where the player came from).
@export_range(4.0, 40.0, 0.5, "suffix:m") var spawn_behind: float = 12.0
@export_range(0.5, 5.0, 0.1, "suffix:m") var spawn_spread: float = 1.6
## How they walk with Cusi when they are not fighting.
@export var follow: AllyFollowTuning
## How they look unless their group says otherwise: the comunero's outfit (task 10).
@export var look: CharacterLook
## Banner the first time they arrive (translation key).
@export var notice: StringName = &"NOTICE_ALLIES"
