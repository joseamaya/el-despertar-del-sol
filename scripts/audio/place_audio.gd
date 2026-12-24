class_name PlaceAudio
extends Node3D
## Plays the sounds of a place from its PlaceSoundTuning (F15 task 9). Lives inside the built
## sector, in layout coordinates: the water follows the point of each stream nearest to the
## player, every hearth burns where it stands, and the birds call from around him, except
## in a fight. SectorLevel creates it; no system calls it.

const BUS: StringName = &"Ambience"
## Height of the birds over the ground, and of the fire over the hearth.
const PERCH: Vector2 = Vector2(3.0, 8.0)
const FLAME: float = 0.3

var _tuning: PlaceSoundTuning
var _layout: SectorLayout
var _listener: Node3D
var _arena: ArenaController
## Each line of water with the player that runs along it.
var _waters: Array[AudioStreamPlayer3D] = []
var _lines: Array[PackedVector2Array] = []
var _bird: AudioStreamPlayer3D
var _bird_left: float = 0.0
var _rng := RandomNumberGenerator.new()


static func create(
	tuning: PlaceSoundTuning, layout: SectorLayout, listener: Node3D, arena: ArenaController
) -> PlaceAudio:
	var out := PlaceAudio.new()
	out.name = "PlaceAudio"
	out._tuning = tuning
	out._layout = layout
	out._listener = listener
	out._arena = arena
	return out


func _ready() -> void:
	_add_bed("Wind", _tuning.wind, _tuning.wind_db, _tuning.wind_pitch)
	_add_bed("Insects", _tuning.insects, _tuning.insects_db, 1.0)
	_add_waters()
	_add_fires()
	if not _tuning.birds.is_empty():
		_bird = _emitter("Bird", null, 0.0, _tuning.bird_distance_min, 0.0)
		_bird_left = next_gap()


func _physics_process(delta: float) -> void:
	if _listener == null:
		return
	var at: Vector3 = to_local(_listener.global_position)
	for i: int in _waters.size():
		_waters[i].position = _on_ground(nearest_on_line(_lines[i], Vector2(at.x, at.z)))
	if _bird == null:
		return
	if _arena != null and _arena.is_in_combat():
		_bird_left = maxf(_bird_left, _tuning.bird_calm)
		return
	_bird_left -= delta
	if _bird_left <= 0.0:
		sing(at)
		_bird_left = next_gap()


## One bird calls from somewhere around `at` (layout coordinates).
func sing(at: Vector3) -> void:
	var voice: BirdVoice = _tuning.birds[_rng.randi_range(0, _tuning.birds.size() - 1)]
	var away: float = _rng.randf_range(_tuning.bird_distance_min, _tuning.bird_distance_max)
	var side: Vector2 = Vector2.from_angle(_rng.randf() * TAU) * away
	var perch: Vector3 = Vector3(side.x, _rng.randf_range(PERCH.x, PERCH.y), side.y)
	_bird.position = at + perch
	_bird.stream = voice.calls[_rng.randi_range(0, voice.calls.size() - 1)]
	_bird.volume_db = voice.volume_db
	_bird.pitch_scale = _rng.randf_range(0.96, 1.04)
	_bird.play()


func next_gap() -> float:
	return _rng.randf_range(_tuning.bird_gap_min, _tuning.bird_gap_max)


## The point of `line` nearest to `xz`. Pure.
static func nearest_on_line(line: PackedVector2Array, xz: Vector2) -> Vector2:
	var best: Vector2 = line[0]
	for i: int in line.size() - 1:
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(xz, line[i], line[i + 1])
		if xz.distance_squared_to(near) < xz.distance_squared_to(best):
			best = near
	return best


func _add_waters() -> void:
	if _tuning.water == null:
		return
	for line: PackedVector2Array in _layout.streams:
		_add_water(line, _tuning.stream_db)
	if _layout.channel.size() >= 2:
		_add_water(_layout.channel, _tuning.channel_db)
	for pool: StringName in _tuning.pools:
		var marker := get_parent().get_node(NodePath(pool)) as Node3D
		var at := Vector2(marker.position.x, marker.position.z)
		_add_water(PackedVector2Array([at]), _tuning.channel_db)


func _add_water(line: PackedVector2Array, db: float) -> void:
	var player: AudioStreamPlayer3D = _emitter(
		"Water%d" % _waters.size(), _tuning.water, db, _tuning.water_near, _tuning.water_range
	)
	player.position = _on_ground(line[0])
	_waters.append(player)
	_lines.append(line)
	_start(player)


func _add_fires() -> void:
	if _tuning.fire == null:
		return
	var count: int = 0
	for prop: Vector4 in _layout.props:
		if int(prop.w) != KitProps.Kind.HEARTH:
			continue
		var player: AudioStreamPlayer3D = _emitter(
			"Fire%d" % count, _tuning.fire, _tuning.fire_db, _tuning.fire_near, _tuning.fire_range
		)
		player.position = _on_ground(Vector2(prop.x, prop.y)) + Vector3.UP * FLAME
		_start(player)
		count += 1


## A sound with no place of its own, heard the same everywhere.
func _add_bed(node_name: String, stream: AudioStream, db: float, pitch: float) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.bus = BUS
	player.stream = _looped(stream)
	player.volume_db = db
	player.pitch_scale = pitch
	add_child(player)
	player.play(_rng.randf() * stream.get_length())


func _emitter(
	node_name: String, stream: AudioStream, db: float, near: float, reach: float
) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.name = node_name
	player.bus = BUS
	player.volume_db = db
	player.unit_size = near
	player.max_db = db
	player.max_distance = reach
	# The recordings are already as dull as they should be.
	player.attenuation_filter_cutoff_hz = 20500.0
	if stream != null:
		player.stream = _looped(stream)
	add_child(player)
	return player


## Each copy starts somewhere else in the recording: two streams never run in step.
func _start(player: AudioStreamPlayer3D) -> void:
	player.play(_rng.randf() * player.stream.get_length())


func _looped(stream: AudioStream) -> AudioStream:
	var out := stream.duplicate() as AudioStream
	if out is AudioStreamOggVorbis:
		(out as AudioStreamOggVorbis).loop = true
	return out


func _on_ground(xz: Vector2) -> Vector3:
	return Vector3(xz.x, _layout.height_at(xz.x, xz.y), xz.y)
