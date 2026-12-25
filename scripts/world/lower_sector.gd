class_name LowerSector
extends RefCounted
## The sector right below another one (F15): from Carmenca, the very Cusco one has just walked
## in the prologue, with its houses, walls, terraces and water, not a model of it. It is only
## seen: no colliders, no markers, and the shadows of its walls and houses are left out.

## What SectorAmbience adds round the camera, which the sector above already has. The turf and
## the motes are not even made: planting the turf took a third of a second of loading.
const ONLY_ONCE: Array[String] = ["Clouds"]
## What still shows from high up the hill: the land and the houses, which become simple ones.
## The rest (walls, jars, furrows, water) is not drawn beyond DETAIL_RANGE, measured from the
## middle of each piece.
const FROM_AFAR: Array[String] = ["Ground", "Houses", "Town", "Outskirts"]
const DETAIL_RANGE: float = 300.0


static func build(b: BackdropLayout, p: PaletteTuning, ambience: AmbienceTuning) -> Node3D:
	var town: Node3D = SectorBuilder.build(b.below, p)
	town.name = "Below"
	if ambience != null:
		var far: AmbienceTuning = ambience.duplicate() as AmbienceTuning
		far.turf = 0.0
		far.motes = 0
		SectorAmbience.apply(town, b.below, p, far)
	_keep_only_what_is_seen(town)
	_drop_details_from_afar(town)
	_simple_houses_from_afar(town, b.below, p)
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


static func _drop_details_from_afar(town: Node3D) -> void:
	for node: Node in town.get_children():
		var piece := node as GeometryInstance3D
		if piece == null or piece.visibility_range_end > 0.0 or _starts_with(node, FROM_AFAR):
			continue
		piece.visibility_range_end = DETAIL_RANGE


## Beyond DETAIL_RANGE every house is the far one of the kit: walls and a roof.
static func _simple_houses_from_afar(town: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	var houses := town.get_node_or_null(^"Houses") as GeometryInstance3D
	if houses == null:
		return
	var parts: Array[Array] = []
	for index: int in layout.houses.size():
		var h: Vector3 = layout.houses[index]
		var at := Vector3(h.x, layout.height_at(h.x, h.y), h.y)
		var place := Transform3D(Basis(Vector3.UP, deg_to_rad(h.z)), at)
		var size: Vector3 = layout.house_size_at(index)
		parts.append([BlenderKit.far_house(size, 30 + index, p), place])
	var far: MeshInstance3D = SectorBuilder.add_mesh(
		town, "HousesFar", KitWalls.merge(parts), p, Vector3.ZERO
	)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.custom_aabb = houses.get_aabb()
	far.visibility_range_begin = DETAIL_RANGE
	houses.visibility_range_end = DETAIL_RANGE


static func _is_left_out(node: Node) -> bool:
	if node is StaticBody3D or node is Marker3D:
		return true
	return _starts_with(node, ONLY_ONCE)


static func _starts_with(node: Node, prefixes: Array[String]) -> bool:
	for prefix: String in prefixes:
		if String(node.name).begins_with(prefix):
			return true
	return false
