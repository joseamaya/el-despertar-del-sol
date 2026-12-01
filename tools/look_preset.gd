class_name LookPreset
extends RefCounted
## For tools (F11 task 2): changes how a level looks before it enters the tree, so the
## captures and the benchmark can compare palettes without a scene for each.
##   --palette=res://resources/style/palette_noche_clara.tres
##   --no-glow           the palette's glow off
##   --no-local-light    a NightProbe in the level puts no light at the spring


## Reads the flags above from `args` and applies them to `scene`. Call before the scene
## enters the tree.
static func apply(scene: Node, args: PackedStringArray) -> void:
	var palette_path: String = ""
	var no_glow: bool = false
	var no_light: bool = false
	for arg: String in args:
		if arg.begins_with("--palette="):
			palette_path = arg.trim_prefix("--palette=")
		elif arg == "--no-glow":
			no_glow = true
		elif arg == "--no-local-light":
			no_light = true
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	if level != null and (palette_path != "" or no_glow):
		var palette: PaletteTuning = (
			load(palette_path) as PaletteTuning if palette_path != "" else level.palette
		)
		palette = palette.duplicate() as PaletteTuning
		if no_glow:
			palette.glow_enabled = false
		level.palette = palette
	var probe := scene.find_child("NightProbe", true, false) as NightProbe
	if probe != null and no_light:
		probe.local_light = false
