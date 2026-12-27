extends GdUnitTestSuite
## Integration: the backdrop of Carmenca (valley, town, apus, smoke) hides under the
## sector, meets its lower edge, keeps the town in the valley and stays cheap to draw.

const SCENE: String = "res://scenes/levels/carmenca.tscn"

var _runner: GdUnitSceneRunner
var _level: SectorLevel


func before_test() -> void:
	_runner = scene_runner(SCENE)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	await _runner.simulate_frames(2)


func _backdrop() -> Node3D:
	return _level.sector.get_node("Backdrop") as Node3D


func test_valley_stays_below_the_sector_and_meets_its_lower_edge() -> void:
	var b: BackdropLayout = _level.backdrop
	var l: SectorLayout = _level.layout
	for x: float in range(-110, 111, 10):
		for z: float in range(-160, 160, 20):
			var under: float = BackdropBuilder.height_at(b, l, x, z)
			assert_float(under).is_less_equal(l.height_at(x, z) - 20.0)
		# The lower edge is the one of the sector below: the prologue's Cusco.
		var low: Vector3 = b.below_at + Vector3(x, 0.0, b.below.size.y * 0.5)
		var edge: float = BackdropBuilder.height_at(b, l, low.x, low.z)
		assert_float(edge).is_equal_approx(b.below.height_at(x, b.below.size.y * 0.5) + low.y, 0.5)


func test_town_lies_in_the_valley() -> void:
	var b: BackdropLayout = _level.backdrop
	var towns: int = 0
	for node: Node in _backdrop().get_children():
		if String(node.name).begins_with("Town"):
			towns += 1
			var aabb: AABB = (node as MeshInstance3D).get_aabb()
			assert_float(aabb.position.z).is_greater(b.slope_end_z)
			assert_float(aabb.position.y).is_less(b.floor_height + 40.0)
	assert_int(towns).is_equal(b.neighbourhoods)


func test_far_scenery_casts_no_shadow_and_ignores_fog() -> void:
	for node: Node in _backdrop().find_children("*", "GeometryInstance3D", true, false):
		var geo := node as GeometryInstance3D
		assert_int(geo.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		if geo.material_override is StandardMaterial3D:
			assert_bool((geo.material_override as StandardMaterial3D).disable_fog).is_true()


## F14 task 6: one walks these levels away from the valley, so their ground goes on that way
## and every apu stands on it; without it the ones ahead floated over the horizon.
func test_apus_stand_on_the_ground_behind_the_sector() -> void:
	for level: String in ["prologo", "susurpuquio"]:
		var b := load("res://resources/levels/%s_backdrop.tres" % level) as BackdropLayout
		var l := load("res://resources/levels/%s_layout.tres" % level) as SectorLayout
		var root: Node3D = auto_free(BackdropBuilder.build(b, l, _level.palette, Vector3.ZERO))
		var valley := root.get_node(^"Valley") as MeshInstance3D
		var ground: AABB = valley.transform * valley.get_aabb()
		var ahead: int = 0
		for i: int in b.apus.size():
			var apu := root.get_node("Apu%d" % i) as MeshInstance3D
			if apu.position.z > -l.size.y * 0.5:
				continue
			ahead += 1
			# The ground reaches the foot nearest to the sector, and is higher than it there.
			var foot: Vector3 = apu.position * (1.0 - b.apus[i].z / b.apus[i].y)
			assert_float(ground.position.z).is_less(foot.z)
			var height: float = BackdropBuilder.height_at(b, l, foot.x, foot.z)
			(
				assert_float(height)
				. override_failure_message("%s: apu %d floats" % [level, i])
				. is_greater(apu.position.y)
			)
		assert_int(ahead).is_greater(0)


## F14 task 6: the Chankas' camp fires on the hills are seen from where Cusi looks at them:
## no ground comes between.
func test_the_camp_fires_are_in_sight_from_the_spring() -> void:
	var b := load("res://resources/levels/susurpuquio_backdrop.tres") as BackdropLayout
	var l := load("res://resources/levels/susurpuquio_layout.tres") as SectorLayout
	var stand: Vector2 = l.points[&"Mirador"]
	var eye := Vector3(stand.x, l.height_at(stand.x, stand.y) + 1.7, stand.y)
	assert_int(b.fires.size()).is_greater(0)
	for fire: Vector3 in b.fires:
		var at := Vector3(fire.x, BackdropBuilder.height_at(b, l, fire.x, fire.y), fire.y)
		at.y += fire.z * 0.5
		for i: int in range(1, 98):
			var p: Vector3 = eye.lerp(at, i / 100.0)
			if absf(p.x) < l.size.x * 0.5 and absf(p.z) < l.size.y * 0.5:
				continue
			assert_float(p.y).override_failure_message("fire at %s is hidden" % fire).is_greater(
				BackdropBuilder.height_at(b, l, p.x, p.z)
			)


## Levels that do not ask for ground behind keep the one they had.
func test_ground_behind_is_only_for_those_who_ask() -> void:
	var valley := _backdrop().get_node(^"Valley") as MeshInstance3D
	assert_float(_level.backdrop.behind).is_equal(0.0)
	assert_float(valley.get_aabb().size.z).is_equal_approx(_level.backdrop.size.y, 0.1)


func test_smoke_columns_and_apus_are_there() -> void:
	var b: BackdropLayout = _level.backdrop
	var smoke: int = 0
	var apus: int = 0
	for node: Node in _backdrop().get_children():
		if String(node.name).begins_with("Smoke"):
			smoke += 1
			assert_object((node as MeshInstance3D).material_override).is_instanceof(ShaderMaterial)
		elif String(node.name).begins_with("Apu"):
			apus += 1
	assert_int(smoke).is_equal(b.smoke.size())
	assert_int(apus).is_equal(b.apus.size())


func test_camera_sees_the_whole_backdrop_and_starts_looking_down() -> void:
	var player := _runner.find_child("Player") as PlayerController
	var rig := _runner.find_child("CameraRig") as CameraController
	assert_float(player.camera.far).is_equal(_level.backdrop.view_distance)
	assert_float(rig.pitch).is_equal_approx(SectorLevel.START_PITCH, 0.001)


func test_backdrop_adds_few_draw_calls() -> void:
	var nodes: int = _backdrop().find_children("*", "GeometryInstance3D", true, false).size()
	var b: BackdropLayout = _level.backdrop
	# Valley + one mesh per neighbourhood beyond the prologue's town + apus + smoke columns.
	assert_int(nodes).is_equal(1 + b.neighbourhoods + b.apus.size() + b.smoke.size())
	assert_int(nodes).is_less(25)


func test_baked_sun_darkens_faces_turned_away() -> void:
	var st := LowPolyMesh.begin()
	var up := Vector3.UP
	LowPolyMesh.add_tri(st, Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Color.WHITE, up)
	LowPolyMesh.add_tri(
		st, Vector3(0, -1, 0), Vector3(1, -1, 0), Vector3(0, -1, 1), Color.WHITE, -up
	)
	var mesh: ArrayMesh = LowPolyMesh.end(st)
	BackdropBuilder.bake_sun(mesh, Vector3.UP, 0.4, 1.0)
	var colours: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_float(colours[0].r).is_greater(0.95)
	assert_float(colours[3].r).is_less(0.65)


func test_the_horizon_has_no_notch_beside_the_sector() -> void:
	# Far to the side, the ground at the foot of the slope goes on as the hills behind it.
	var b: BackdropLayout = _level.backdrop
	var l: SectorLayout = _level.layout
	for side: float in [-1.0, 1.0]:
		var x: float = side * (l.size.x * 0.5 + b.slope_end_z - b.slope_start_z + 50.0)
		var before: float = BackdropBuilder.height_at(b, l, x, b.slope_start_z - 1.0)
		var after: float = BackdropBuilder.height_at(b, l, x, b.slope_start_z + 1.0)
		assert_float(after).is_equal_approx(before, 3.0)


## The foot of an apu has the colour of the air: in front of a dip of the hills it looked
## like a hole in them. So every apu is drawn behind the ground, and the ground is not.
func test_apus_are_drawn_behind_the_hills() -> void:
	for node: Node in _backdrop().get_children():
		var mat := (node as GeometryInstance3D).material_override as ShaderMaterial
		if String(node.name).begins_with("Apu"):
			assert_float(mat.get_shader_parameter(&"depth_share") as float).is_less(0.2)
		elif node.name == &"Valley":
			assert_that(mat.get_shader_parameter(&"depth_share")).is_null()
