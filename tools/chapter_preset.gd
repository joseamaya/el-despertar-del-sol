class_name ChapterPreset
extends RefCounted
## For tools (F10 task 8): hands a level the chapter's Apoyo and flags as the game shell
## would, so the benchmark and the captures can show the hub with any Apoyo.
##   --support=2                       every ayllu gets 2 points (Aliado)
##   --support=ayllu_valle:1,quilescachis:2
##   --chapter-flag=disputa_quedarse   (repeatable)

const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"


## Reads `--support=` and `--chapter-flag=` from the command line and, if any is given,
## prepares `scene`'s LevelEntry with them. Call before the scene enters the tree.
static func apply(scene: Node, args: PackedStringArray) -> void:
	var support_arg: String = ""
	var flags: Array[StringName] = []
	for arg: String in args:
		if arg.begins_with("--support="):
			support_arg = arg.trim_prefix("--support=")
		elif arg.begins_with("--chapter-flag="):
			flags.append(StringName(arg.trim_prefix("--chapter-flag=")))
	if support_arg == "" and flags.is_empty():
		return
	var chapter := load(CHAPTER) as ChapterData
	var support := SupportLedger.new(chapter.support)
	var progress := ChapterProgress.new(chapter)
	for part: String in support_arg.split(",", false):
		if part.contains(":"):
			support.gain(StringName(part.get_slice(":", 0)), part.get_slice(":", 1).to_int())
		else:
			for ayllu: AylluData in chapter.support.ayllus:
				support.gain(ayllu.id, part.to_int())
	for flag: StringName in flags:
		progress.set_flag(flag)
	var entry := scene.find_child("LevelEntry", true, false) as LevelEntry
	if entry != null:
		entry.prepare({"support": support, "progress": progress})
