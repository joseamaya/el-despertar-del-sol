class_name SupportAllyGroup
extends Resource
## Some men who fight at Cusi's side when their people back him (F10 task 9): the
## comuneros of the Carmenca pass, or the men a curaca sends to «Ante los curacas». They
## come if the level has `slice_flag` (Carmenca: the llamas freed), or if `ayllu` stands at
## `min_level` or above, with the chapter flag `flag` set and `without_flag` not.

@export_range(0, 4, 1) var count: int = 1
## The level flag that sends them by itself (Carmenca: llamas_freed). Empty: none.
@export var slice_flag: StringName = &""
@export var ayllu: StringName = &""
@export var min_level: SupportLedger.Level = SupportLedger.Level.SYMPATHIZER
@export var flag: StringName = &""
@export var without_flag: StringName = &""
## Their outfit; null: the tuning's.
@export var look: CharacterLook


## Whether they come, with this level's flags (`slice`), Apoyo and chapter flags. Without
## the chapter (tests, the 0.2-slice) only `slice_flag` counts.
func comes(slice: SliceDirector, support: SupportLedger, progress: ChapterProgress) -> bool:
	if slice_flag != &"" and slice != null and slice.has_flag(slice_flag):
		return true
	if ayllu == &"" or support == null or support.level(ayllu) < min_level:
		return false
	if flag != &"" and (progress == null or not progress.has_flag(flag)):
		return false
	return without_flag == &"" or progress == null or not progress.has_flag(without_flag)
