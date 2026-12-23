extends GdUnitTestSuite
## Nobody sits on air (F14): Sitting_Idle sits as on a chair, so whoever plays it, the
## people of every level and mission B's tied prisoners, has a seat stone right under the
## hips, turned like them and as high as the pose sits, with their feet on the ground.

const CATALOG: String = "res://resources/levels/level_catalog.tres"
const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")
const MODEL: PackedScene = preload("res://assets/characters/stock/ual1_standard.glb")
const CLIP: StringName = &"Sitting_Idle"
## From the hips' joint down to what touches the stone.
const FLESH_MIN: float = 0.08
const FLESH_MAX: float = 0.16
const SEAT_CLEAR: float = 0.05

var _hips: Vector3


func before() -> void:
	var model: Node3D = auto_free(MODEL.instantiate())
	add_child(model)
	var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	anim.play(CLIP)
	anim.seek(0.5, true)
	await get_tree().process_frame
	await get_tree().process_frame
	var skeleton := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var pose: Transform3D = skeleton.get_bone_global_pose(skeleton.find_bone("Hips"))
	_hips = (skeleton.global_transform * pose).origin


## Everyone who sits in `level`: (x, z, yaw in degrees), in the layout's frame.
func _sitters(level: Node) -> PackedVector3Array:
	var out := PackedVector3Array()
	for node: Node in level.find_children("*", "SectorCrowd", true, false):
		var crowd := node as SectorCrowd
		if crowd.people == null:
			continue
		for person: SectorPerson in crowd.people.people:
			if person.clip == CLIP and person.route.size() < 2:
				out.append(Vector3(person.at.x, person.at.y, person.yaw_deg))
	for node: Node in level.find_children("*", "EscortParty", true, false):
		var party := node as EscortParty
		for marker: StringName in party.markers:
			var at: Vector2 = party.level.layout.points[marker]
			out.append(Vector3(at.x, at.y, 0.0))
	return out


func test_everyone_who_sits_has_a_stone_under_them() -> void:
	var scenes: Dictionary[StringName, String] = (load(CATALOG) as LevelCatalog).levels
	var total: int = 0
	for id: StringName in scenes:
		var level: Node = auto_free((load(scenes[id]) as PackedScene).instantiate())
		var sector := level.find_children("*", "SectorLevel", true, false)[0] as SectorLevel
		var layout: SectorLayout = sector.layout
		for who: Vector3 in _sitters(level):
			total += 1
			var back: Vector2 = Vector2(0, _hips.z).rotated(-deg_to_rad(who.z))
			var under: Vector2 = Vector2(who.x, who.y) + back
			var label: String = "%s: sitting at (%s, %s)" % [id, who.x, who.y]
			var found: bool = false
			for prop: Vector4 in layout.props:
				var at := Vector2(prop.x, prop.y)
				if int(prop.w) != KitProps.Kind.SEAT or at.distance_to(under) > SEAT_CLEAR:
					continue
				found = true
				assert_float(prop.z).override_failure_message(label).is_equal_approx(who.z, 1.0)
				# On a slope the stone would sink or rise away from them.
				var step: float = layout.height_at(at.x, at.y) - layout.height_at(who.x, who.y)
				assert_float(step).override_failure_message(label).is_between(-0.04, 0.04)
			assert_bool(found).override_failure_message(label + " has no seat").is_true()
	# Carmenca 1, prologue 1, centro 2, disputa 1, the three prisoners.
	assert_int(total).is_equal(8)


func test_the_stone_is_as_high_as_the_pose_sits() -> void:
	for seed: int in 8:
		var box: AABB = BlenderKit.prop(KitProps.Kind.SEAT, seed, PALETTE).get_aabb()
		assert_float(_hips.y - box.end.y).is_between(FLESH_MIN, FLESH_MAX)
		# Behind the calves, so it does not go through their legs.
		assert_float(box.end.z + _hips.z).is_less(0.06)
