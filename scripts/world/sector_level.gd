class_name SectorLevel
extends Node3D
## A playable hillside sector (F3 task 4): builds the sector from its layout and palette
## when it enters the tree, adds sky, fog and sun, and puts the player at the start
## looking out over the valley.

## Camera pitch at the start, looking down into the valley (radians).
const START_PITCH: float = -0.22

@export var layout: SectorLayout
@export var palette: PaletteTuning
## What lies beyond the sector: valley, town, apus, smoke. Optional.
@export var backdrop: BackdropLayout
## Wind, natural ground, clouds and dust (F15). Optional: without it, the plain look.
@export var ambience: AmbienceTuning
## Wind, water, fire and birds of the place (F15 task 9). Optional: without it, none.
@export var sounds: PlaceSoundTuning
## Which way the player looks at the start (layout frame; +Z: down the valley) and the
## camera's pitch. The prologue starts facing up the street.
@export var start_facing: Vector2 = Vector2(0, 1)
@export_range(-1.0, 0.5, 0.01, "suffix:rad") var start_pitch: float = START_PITCH
@export var player: PlayerController
@export var camera_rig: CameraController
## Optional combat loop (F3 task 9): it gets the start and the spawn markers of the
## encounter zones, so the same ArenaController of F2 runs the fights here.
@export var arena: ArenaController

var sector: Node3D
var navigation: NavigationRegion3D
## Sky, fog and ambient of the sector, built from the palette (visions change the fog).
var environment: Environment


func _ready() -> void:
	assert(layout != null and palette != null, "SectorLevel needs a layout and a palette.")
	rebuild()


## Builds (or rebuilds) the sector and places the player at the start.
func rebuild() -> void:
	if sector != null:
		sector.free()
	sector = SectorBuilder.build(layout, palette)
	sector.rotation.y = deg_to_rad(layout.facing_deg)
	add_child(sector)
	if ambience != null:
		SectorAmbience.apply(sector, layout, palette, ambience)
		if player != null and ambience.dust_rate > 0 and not player.has_node(^"FootDust"):
			FootDust.attach(player, palette, ambience)
	if sounds != null:
		sector.add_child(PlaceAudio.create(sounds, layout, player, arena))
	navigation = SectorNavigation.bake(sector, layout)
	if arena != null:
		arena.player_spawn = sector.get_node(^"Start") as Node3D
		arena.spawn_points = spawn_markers()
		# One zone per encounter, started by the slice (F4 task 2).
		arena.zone_sizes = layout.encounter_enemies
		# And the warriors who come when a zone's first ones fall (F4 task 12b).
		arena.wave_points = spawn_markers("Wave")
		arena.wave_sizes = wave_sizes()
		# Scouts that walk a route (F9 task 12).
		arena.patrol_routes = patrol_routes()
	if backdrop != null:
		var eye := Vector3(
			layout.start.x, layout.height_at(layout.start.x, layout.start.y) + 1.6, layout.start.y
		)
		sector.add_child(BackdropBuilder.build(backdrop, layout, palette, eye))
		for neighbour: Node3D in [
			NeighbourSector.below(backdrop, palette, ambience),
			NeighbourSector.above(backdrop, palette, ambience),
			NeighbourSector.people(self)
		]:
			if neighbour != null:
				sector.add_child(neighbour)
		if player != null and player.camera != null:
			player.camera.far = backdrop.view_distance
	SurfaceKind.lay(ambience != null and ambience.photo_surfaces)
	SectorContact.settle(layout, ambience.contact if ambience != null else 0.0)
	CharacterGarments.wear(ambience.people_wear if ambience != null else 0.0)
	_build_light()
	if player != null:
		# Deferred: the player and the camera rig are siblings that may not be ready yet.
		# The opening shot: the valley of Cusco below (GDD §14.1).
		var ahead := Vector3(start_facing.x, 0.0, start_facing.y)
		place_player_at.call_deferred(&"Start", ahead, start_pitch)


## The spawn markers of every encounter zone, in order ("Wave": the reinforcements').
func spawn_markers(prefix: String = "Spawn") -> Array[Node3D]:
	var out: Array[Node3D] = []
	for node: Node in sector.get_children():
		if String(node.name).begins_with(prefix):
			out.append(node as Node3D)
	return out


## Reinforcements of each encounter zone, in order (0 where none come).
func wave_sizes() -> PackedInt32Array:
	var out := PackedInt32Array()
	for i: int in layout.encounters.size():
		var wave: int = (
			int(layout.encounter_reinforcements[i].z)
			if i < layout.encounter_reinforcements.size()
			else 0
		)
		out.append(wave)
	return out


## The layout's patrol routes on the ground, by spawn index.
func patrol_routes() -> Dictionary[int, PackedVector3Array]:
	var out: Dictionary[int, PackedVector3Array] = {}
	for index: int in layout.patrols:
		var route := PackedVector3Array()
		for xz: Vector2 in layout.patrols[index]:
			route.append(to_global_point(xz))
		out[index] = route
	return out


## Global position of a marker built from the layout (Start, Huaca, Encounter1…).
func marker_position(marker: StringName) -> Vector3:
	return marker_node(marker).global_position


## A marker built from the layout: Start, Huaca, Family, Ending, EncounterN, CheckpointN.
func marker_node(marker: StringName) -> Marker3D:
	return sector.get_node(NodePath(marker)) as Marker3D


## Converts a point of the layout (x, z) to a global position on the ground. Past the lower edge
## it is the ground of the sector below.
func to_global_point(xz: Vector2) -> Vector3:
	var y: float = layout.height_at(xz.x, xz.y)
	if backdrop != null and backdrop.below != null and xz.y > layout.size.y * 0.5:
		var at: Vector3 = backdrop.below_at
		y = backdrop.below.height_at(xz.x - at.x, xz.y - at.z) + at.y
	return sector.to_global(Vector3(xz.x, y, xz.y))


## The ground right under or over a global position.
func ground_under(at: Vector3) -> Vector3:
	var local: Vector3 = sector.to_local(at)
	return to_global_point(Vector2(local.x, local.z))


## Puts the player on a marker, facing `local_direction` (layout frame; +Z is downhill),
## with the camera pitched by `pitch` radians (negative looks down).
func place_player_at(marker: StringName, local_direction: Vector3, pitch: float = 0.0) -> void:
	var facing: Vector3 = sector.global_basis * local_direction
	var yaw: float = atan2(-facing.x, -facing.z)
	player.respawn(marker_position(marker) + Vector3.UP * 0.1, yaw)
	if camera_rig != null:
		camera_rig.yaw = yaw
		if not is_zero_approx(pitch):
			camera_rig.pitch = pitch
		camera_rig.snap_to_target()


func _build_light() -> void:
	for old: Node in find_children("*", "WorldEnvironment", false, false):
		old.free()
	for old: Node in find_children("*", "DirectionalLight3D", false, false):
		old.free()
	var env := WorldEnvironment.new()
	env.name = "WorldEnvironment"
	environment = PaletteMaterials.environment_for(palette)
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	PaletteMaterials.apply_sun(palette, sun)
	# In world space, not in the rotated sector: the palette azimuth is a real compass
	# direction (60° = from the east-south-east, a dawn sun).
	add_child(sun)
	PaletteMaterials.rise_sun(palette, sun)
	var fill: DirectionalLight3D = PaletteMaterials.fill_light(palette)
	if fill != null:
		add_child(fill)
