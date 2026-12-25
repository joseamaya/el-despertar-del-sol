class_name LowerSector
extends RefCounted
## The sector right below another one (F15): from Carmenca, the very Cusco one has just walked
## in the prologue, with its houses, walls, terraces and water, not a model of it. It is only
## seen: no colliders, no markers, and the shadows of its walls and houses are left out.

## What SectorAmbience adds round the camera, which the sector above already has. The turf and
## the motes are not even made: planting the turf took a third of a second of loading.
const ONLY_ONCE: Array[String] = ["Clouds"]


static func build(b: BackdropLayout, p: PaletteTuning, ambience: AmbienceTuning) -> Node3D:
	var town: Node3D = SectorBuilder.build(b.below, p)
	town.name = "Below"
	if ambience != null:
		var far: AmbienceTuning = ambience.duplicate() as AmbienceTuning
		far.turf = 0.0
		far.motes = 0
		SectorAmbience.apply(town, b.below, p, far)
	_keep_only_what_is_seen(town)
	town.position = b.below_at
	return town


static func _keep_only_what_is_seen(root: Node) -> void:
	for node: Node in root.get_children():
		if _is_left_out(node):
			root.remove_child(node)
			node.free()
			continue
		if node is GeometryInstance3D:
			(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_keep_only_what_is_seen(node)


static func _is_left_out(node: Node) -> bool:
	if node is StaticBody3D or node is Marker3D:
		return true
	for prefix: String in ONLY_ONCE:
		if String(node.name).begins_with(prefix):
			return true
	return false
