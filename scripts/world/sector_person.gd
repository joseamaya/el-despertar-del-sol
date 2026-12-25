class_name SectorPerson
extends Resource
## Someone of Carmenca who has no part in the story (F4 task 12c): they stand, sit or
## kneel at a point of the layout, or walk a route and leave (or loop it, F9 task 7). No
## dialogue, no AI. They may be there only with some Apoyo or some chapter flags (F10
## task 8: the people who come back to the hub); `is_present()` says it.

## Where they stand (x, z of the layout), unless they walk a route.
@export var at: Vector2 = Vector2.ZERO
## Facing, in degrees (0: towards +Z, downhill).
@export_range(-180.0, 180.0, 1.0, "suffix:°") var yaw_deg: float = 0.0
## Looping clip while standing (Idle, Sitting_Idle, Fixing_Kneeling…). Sitting_Idle sits as on
## a chair: it needs a KitProps SEAT behind them in the layout (`test_seats.gd`).
@export var clip: StringName = &"Idle"
@export var look: CharacterLook
## Children are smaller.
@export_range(0.5, 1.2, 0.05) var scale: float = 1.0
## If set, they walk these points (x, z) from the start of the slice, then go: they
## vanish the first time the camera does not see them.
@export var route: PackedVector2Array = PackedVector2Array()
## Walk the route round and round instead of leaving at its end (F9 task 7: the hub's
## people go about their errands), resting `rest` seconds at its last point each time.
@export var loop: bool = false
@export_range(0.0, 30.0, 0.5, "suffix:s") var rest: float = 0.0
## At the end of the route they stay there instead of leaving (Vicaquirao on the way up).
@export var stays: bool = false
## Seconds before they set off (a family walks in a line).
@export_range(0.0, 30.0, 0.1, "suffix:s") var delay: float = 0.0
## What they say once, in passing, when they first come near Cusi (translation keys).
@export var speaker: StringName = &""
@export var line: StringName = &""
## Only with this Apoyo (F10 task 8): every ayllu listed must stand between `min_level`
## and `max_level`. Empty: the Apoyo does not matter.
@export var ayllus: Array[StringName] = []
@export var min_level: SupportLedger.Level = SupportLedger.Level.NEUTRAL
@export var max_level: SupportLedger.Level = SupportLedger.Level.ALLY
## Only if the chapter has this flag, and only if it does not have `without_flag`.
@export var flag: StringName = &""
@export var without_flag: StringName = &""


## Whether they are there, with this Apoyo and these chapter flags. Without them (tests,
## the benchmark, the 0.2-slice) every ayllu is Neutral and no flag is set.
func is_present(support: SupportLedger, progress: ChapterProgress) -> bool:
	for id: StringName in ayllus:
		var at: SupportLedger.Level = (
			support.level(id) if support != null else SupportLedger.Level.NEUTRAL
		)
		if at < min_level or at > max_level:
			return false
	if flag != &"" and not _has(progress, flag):
		return false
	return without_flag == &"" or not _has(progress, without_flag)


static func _has(progress: ChapterProgress, f: StringName) -> bool:
	return progress != null and progress.has_flag(f)
