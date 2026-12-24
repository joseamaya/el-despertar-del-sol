extends GdUnitTestSuite
## The sounds of each place (F15 task 9): every level has its own; the water follows the
## player along the stream; hearths burn where they stand; birds hush in a fight; and
## everything goes through the Ambience bus.

const LEVELS: Array[String] = [
	"prologo",
	"carmenca",
	"centro",
	"mision_provisiones",
	"mision_presos",
	"mision_disputa",
	"mision_combate",
	"susurpuquio",
]


func _open(level_name: String) -> GdUnitSceneRunner:
	var runner := scene_runner("res://scenes/levels/%s.tscn" % level_name)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(5)
	return runner


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _place(runner: GdUnitSceneRunner) -> PlaceAudio:
	return runner.find_child("PlaceAudio", true, false) as PlaceAudio


func test_every_level_has_its_own_sounds() -> void:
	var seen: Array[String] = []
	for level_name: String in LEVELS:
		var root: Node = auto_free(
			(load("res://scenes/levels/%s.tscn" % level_name) as PackedScene).instantiate()
		)
		var level := root.find_child("SectorLevel") as SectorLevel
		var sounds: PlaceSoundTuning = level.sounds
		assert_object(sounds).override_failure_message(level_name).is_not_null()
		assert_array(seen).not_contains([sounds.resource_path])
		seen.append(sounds.resource_path)
		assert_object(sounds.wind).override_failure_message(level_name).is_not_null()
		assert_array(sounds.birds).override_failure_message(level_name).is_not_empty()
		for voice: BirdVoice in sounds.birds:
			assert_array(voice.calls).is_not_empty()
		assert_float(sounds.bird_gap_min).is_less_equal(sounds.bird_gap_max)
		assert_float(sounds.bird_distance_min).is_less_equal(sounds.bird_distance_max)
		# Whatever burns or runs in the level is heard.
		var hearths: int = 0
		for prop: Vector4 in level.layout.props:
			hearths += int(int(prop.w) == KitProps.Kind.HEARTH)
		if hearths > 0:
			assert_object(sounds.fire).override_failure_message(level_name).is_not_null()
		if not level.layout.streams.is_empty() or level.layout.channel.size() >= 2:
			assert_object(sounds.water).override_failure_message(level_name).is_not_null()


func test_the_nearest_point_of_a_stream() -> void:
	var line := PackedVector2Array([Vector2(0, 0), Vector2(0, 10), Vector2(10, 10)])
	assert_vector(PlaceAudio.nearest_on_line(line, Vector2(3, 4))).is_equal(Vector2(0, 4))
	assert_vector(PlaceAudio.nearest_on_line(line, Vector2(20, 12))).is_equal(Vector2(10, 10))
	var pool := PackedVector2Array([Vector2(5, 5)])
	assert_vector(PlaceAudio.nearest_on_line(pool, Vector2(0, 0))).is_equal(Vector2(5, 5))


func test_the_water_follows_the_player_and_the_hearths_stay() -> void:
	var runner: GdUnitSceneRunner = await _open("mision_presos")
	var level := runner.find_child("SectorLevel") as SectorLevel
	var player := runner.find_child("Player") as PlayerController
	var place: PlaceAudio = _place(runner)
	var water := place.get_node(^"Water0") as AudioStreamPlayer3D
	var fire := place.get_node(^"Fire0") as AudioStreamPlayer3D
	assert_bool(water.playing and fire.playing).is_true()
	assert_bool((water.stream as AudioStreamOggVorbis).loop).is_true()
	var hearth: Vector3 = fire.global_position
	for z: float in [60.0, -20.0]:
		player.respawn(level.to_global_point(Vector2(0, z)) + Vector3.UP * 0.1, 0.0)
		await _frames(3)
		var at: Vector3 = level.sector.to_local(water.global_position)
		assert_float(level.layout.distance_to_stream(Vector2(at.x, at.z))).is_less(0.05)
		assert_float(absf(at.z - z)).is_less(4.0)
	assert_vector(fire.global_position).is_equal(hearth)


func test_the_spring_sounds_at_night_with_insects() -> void:
	var runner: GdUnitSceneRunner = await _open("susurpuquio")
	var level := runner.find_child("SectorLevel") as SectorLevel
	var place: PlaceAudio = _place(runner)
	var water := place.get_node(^"Water0") as AudioStreamPlayer3D
	assert_float(water.global_position.distance_to(level.marker_position(&"Fuente"))).is_less(0.5)
	assert_bool((place.get_node(^"Insects") as AudioStreamPlayer).playing).is_true()


func test_birds_sing_around_the_player_but_not_in_a_fight() -> void:
	var tuning := PlaceSoundTuning.new()
	var voice := load("res://resources/audio/birds/gorrion.tres") as BirdVoice
	tuning.birds = [voice]
	tuning.bird_gap_min = 1.0
	tuning.bird_gap_max = 1.0
	var listener: Node3D = auto_free(Node3D.new())
	var arena: FakeArena = auto_free(FakeArena.new())
	add_child(listener)
	var place: PlaceAudio = auto_free(
		PlaceAudio.create(tuning, SectorLayout.new(), listener, arena)
	)
	add_child(place)
	var bird := place.get_node(^"Bird") as AudioStreamPlayer3D
	arena.fighting = true
	for i: int in 200:
		place._physics_process(0.1)
	assert_object(bird.stream).is_null()
	# The fight ends: quiet for a while, then they sing again.
	arena.fighting = false
	place._physics_process(tuning.bird_calm - 1.0)
	assert_object(bird.stream).is_null()
	place._physics_process(1.1)
	assert_array(voice.calls).contains([bird.stream])
	var away: float = Vector2(bird.position.x, bird.position.z).length()
	assert_float(away).is_between(tuning.bird_distance_min, tuning.bird_distance_max)


func test_everything_goes_through_the_ambience_bus() -> void:
	var runner: GdUnitSceneRunner = await _open("mision_provisiones")
	for node: Node in _place(runner).get_children():
		assert_str(str(node.get("bus"))).override_failure_message(node.name).is_equal("Ambience")


class FakeArena:
	extends ArenaController
	var fighting: bool = false

	func _ready() -> void:
		pass

	func _physics_process(_delta: float) -> void:
		pass

	func is_in_combat() -> bool:
		return fighting
