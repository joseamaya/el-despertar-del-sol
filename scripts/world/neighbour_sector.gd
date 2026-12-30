class_name NeighbourSector
extends RefCounted
## The sector next to another one on the same slope (F15), built as it is when one walks it and
## not as a model of it: from Carmenca, the very Cusco of the prologue below, with a few people;
## from the prologue, the very slope of Carmenca above. It is only seen: no colliders and no
## markers. Its houses cast the shadow of the simple ones, which costs a few triangles.

## What SectorAmbience adds round the camera, which the sector above already has. The turf and
## the motes are not even made: planting the turf took a third of a second of loading.
const ONLY_ONCE: Array[String] = ["Clouds"]
## What still shows from high up the hill: the land and the houses, which become simple ones.
## The rest (walls, jars, furrows, water) is not drawn beyond DETAIL_RANGE, measured from the
## middle of each piece.
const FROM_AFAR: Array[String] = ["Ground", "Houses", "Town", "Outskirts"]
const DETAIL_RANGE: float = 300.0
## The slope above is seen from farther away: sooner.
const DETAIL_RANGE_ABOVE: float = 160.0
## Low pieces that throw a shadow of their own.
const CASTERS: Array[String] = ["Terrace_", "Boundary"]
## The mannequin every character shares (SectorCrowd.model_scene).
const PERSON: String = "res://assets/characters/stock/ual1_standard.glb"


## The sector below, or null.
static func below(b: BackdropLayout, p: PaletteTuning, ambience: AmbienceTuning) -> Node3D:
	if b.below == null:
		return null
	return _build("Below", b.below, b.below_at, DETAIL_RANGE, p, ambience)


## The sector above, or null.
static func above(b: BackdropLayout, p: PaletteTuning, ambience: AmbienceTuning) -> Node3D:
	if b.above == null:
		return null
	return _build("Above", b.above, b.above_at, DETAIL_RANGE_ABOVE, p, ambience)


## Those who are seen in the sector below `level`, or null.
static func people(level: SectorLevel) -> SectorCrowd:
	if level.backdrop.below == null or level.backdrop.below_people == null:
		return null
	var crowd := SectorCrowd.new()
	crowd.name = "PeopleBelow"
	crowd.people = level.backdrop.below_people
	crowd.level = level
	crowd.model_scene = load(PERSON) as PackedScene
	return crowd


static func _build(
	node_name: String,
	layout: SectorLayout,
	at: Vector3,
	detail: float,
	p: PaletteTuning,
	ambience: AmbienceTuning
) -> Node3D:
	var town: Node3D = SectorBuilder.build(layout, p)
	town.name = node_name
	if ambience != null:
		var far: AmbienceTuning = ambience.duplicate() as AmbienceTuning
		far.turf = 0.0
		far.motes = 0
		SectorAmbience.apply(town, layout, p, far)
		# The worn earth round its houses is mapped from its own middle.
		var ground: Material = (town.get_node(^"Ground") as GeometryInstance3D).material_override
		(ground as ShaderMaterial).set_shader_parameter(&"sector_at", Vector2(at.x, at.z))
	_keep_only_what_is_seen(town)
	_drop_details_from_afar(town, detail)
	_simple_houses_from_afar(town, layout, p, detail)
	town.position = at
	return town


static func _keep_only_what_is_seen(root: Node) -> void:
	for node: Node in root.get_children():
		if _is_left_out(node):
			root.remove_child(node)
			node.free()
			continue
		if node is GeometryInstance3D and not _starts_with(node, CASTERS):
			(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_keep_only_what_is_seen(node)


static func _drop_details_from_afar(town: Node3D, detail: float) -> void:
	for node: Node in town.get_children():
		var piece := node as GeometryInstance3D
		if piece == null or piece.visibility_range_end > 0.0 or _starts_with(node, FROM_AFAR):
			continue
		piece.visibility_range_end = detail


## Beyond `detail` every house is the far one of the kit: walls and a roof. Nearer, that one is
## only the shadow: the full houses are a hundred thousand triangles to draw once more.
static func _simple_houses_from_afar(
	town: Node3D, layout: SectorLayout, p: PaletteTuning, detail: float
) -> void:
	var houses := town.get_node_or_null(^"Houses") as GeometryInstance3D
	if houses == null:
		return
	var parts: Array[Array] = []
	for index: int in layout.houses.size():
		var h: Vector3 = layout.houses[index]
		var at := Vector3(h.x, layout.height_at(h.x, h.y), h.y)
		var place := Transform3D(Basis(Vector3.UP, deg_to_rad(h.z)), at)
		var size: Vector3 = layout.house_size_at(index)
		var house: ArrayMesh = (
			KitRoundHouse.far_house(size, 30 + index, p)
			if layout.round_houses.has(index)
			else BlenderKit.far_house(size, 30 + index, p)
		)
		parts.append([house, place])
	var far: MeshInstance3D = SectorBuilder.add_mesh(
		town, "HousesFar", KitWalls.merge(parts), p, Vector3.ZERO
	)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.custom_aabb = houses.get_aabb()
	far.visibility_range_begin = detail
	houses.visibility_range_end = detail
	var shadow: MeshInstance3D = SectorBuilder.add_mesh(
		town, "HousesShadow", far.mesh, p, Vector3.ZERO
	)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shadow.visibility_range_end = detail


static func _is_left_out(node: Node) -> bool:
	if node is StaticBody3D or node is Marker3D:
		return true
	return _starts_with(node, ONLY_ONCE)


static func _starts_with(node: Node, prefixes: Array[String]) -> bool:
	for prefix: String in prefixes:
		if String(node.name).begins_with(prefix):
			return true
	return false
