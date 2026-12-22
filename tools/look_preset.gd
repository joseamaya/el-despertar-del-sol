class_name LookPreset
extends RefCounted
## For tools (F11 task 2): changes how a level looks before it enters the tree, so the
## captures and the benchmark can compare palettes without a scene for each.
##   --palette=res://resources/style/palette_noche_clara.tres
##   --no-glow           the palette's glow off
##   --no-local-light    a NightProbe in the level puts no light at the spring
##   --vision-light      a SpringPool starts with the vision's light on (F11 task 3a)
##   --inner-light=E     and with light E inside its water
##   --target-art        the scenery from the Blender kit, on a level still on the code kit
##   --code-art          and the other way round: the code kit, to compare its cost


## Reads the flags above from `args` and applies them to `scene`. Call before the scene
## enters the tree.
static func apply(scene: Node, args: PackedStringArray) -> void:
	var palette_path: String = ""
	var no_glow: bool = false
	var no_light: bool = false
	var vision_light: bool = false
	var inner_light: float = -1.0
	var target_art: bool = false
	var code_art: bool = false
	for arg: String in args:
		if arg.begins_with("--palette="):
			palette_path = arg.trim_prefix("--palette=")
		elif arg == "--no-glow":
			no_glow = true
		elif arg == "--no-local-light":
			no_light = true
		elif arg == "--vision-light":
			vision_light = true
		elif arg.begins_with("--inner-light="):
			inner_light = arg.trim_prefix("--inner-light=").to_float()
		elif arg == "--target-art":
			target_art = true
		elif arg == "--code-art":
			code_art = true
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	if level != null and (palette_path != "" or no_glow):
		var palette: PaletteTuning = (
			load(palette_path) as PaletteTuning if palette_path != "" else level.palette
		)
		palette = palette.duplicate() as PaletteTuning
		if no_glow:
			palette.glow_enabled = false
		level.palette = palette
	if level != null and (target_art or code_art):
		level.layout = level.layout.duplicate() as SectorLayout
		level.layout.target_art = target_art
	var probe := scene.find_child("NightProbe", true, false) as NightProbe
	if probe != null and no_light:
		probe.local_light = false
	var pool := scene.find_child("SpringPool", true, false) as SpringPool
	if pool != null:
		pool.vision_light = pool.vision_light or vision_light
		if inner_light >= 0.0:
			pool.inner_light = inner_light
