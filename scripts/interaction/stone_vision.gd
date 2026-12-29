class_name StoneVision
extends Node
## The vision at the huaca of Carmenca (F15, GDD §3.3): the fog comes up the slope over its
## standing stones (StandingStones), and while it lasts they are warriors of stone; when it
## clears they are stones, and nobody can say what he saw. Everything it touches (fog, sun,
## camera) is back as it was at the end.

const FOG_SHADER: String = "res://resources/shaders/fog_bank.gdshader"
const SOUND_BUS: StringName = &"SFX"
## Players for the blows: how many can sound at once.
const VOICES: int = 5
## Past this share of the fog the dim sun casts no shadow: nobody misses it, and it is what
## costs most here.
const SHADOWLESS: float = 0.7

var _tuning: StoneVisionTuning
var _stones: Array[MeshInstance3D] = []
var _mist: MistVeil
var _fog: ShaderMaterial
var _sun: DirectionalLight3D
var _sun_energy: float
var _sun_color: Color
var _sun_shadow: bool
var _camera: Camera3D
var _own_camera: Camera3D
var _shot: Transform3D
var _voices: Array[AudioStreamPlayer3D] = []
var _next_blow: float = 0.0
var _blows: int = 0
var _rng := RandomNumberGenerator.new()


## Plays it all; returns once the slope is as it was.
func play(
	tuning: StoneVisionTuning, level: SectorLevel, player: PlayerController, rig: CameraController
) -> void:
	_tuning = tuning
	_stones = StandingStones.of(level.sector)
	assert(not _stones.is_empty(), "StoneVision: the layout has no standing stones.")
	_mist = MistVeil.new(level.environment, level.sector)
	_sun = level.get_node_or_null(^"Sun") as DirectionalLight3D
	if _sun != null:
		_sun_energy = _sun.light_energy
		_sun_color = _sun.light_color
		_sun_shadow = _sun.shadow_enabled
	_rng.seed = 7
	_next_blow = tuning.wake_at
	_raise_banks(level, player)
	_raise_voices()
	_look(player, rig)
	if rig != null:
		_set_shot(level, rig.camera)
	var time := create_tween()
	time.tween_method(show_at, 0.0, tuning.duration, tuning.duration)
	await time.finished
	show_at(tuning.duration)


## The vision at `time` seconds from its start.
func show_at(time: float) -> void:
	var share: float = fog_at(time, _tuning)
	_mist.set_share(share, _tuning.fog_density, _tuning.fog_color)
	_fog.set_shader_parameter(&"opacity", _tuning.bank_opacity * share)
	if _sun != null:
		_sun.light_energy = _sun_energy * lerpf(1.0, _tuning.sun_share, share)
		_sun.light_color = _sun_color.lerp(_tuning.sun_color, share)
		_sun.shadow_enabled = _sun_shadow and share < SHADOWLESS
	for i: int in _stones.size():
		StandingStones.manifest(_stones[i], warrior_at(time, i, _tuning))
	_film(time)
	if time >= _next_blow and time < _tuning.sleep_at:
		_strike(time)


## How thick the fog is, 0 to 1: thinner while they stand, whole again as they sleep. Pure.
static func fog_at(time: float, t: StoneVisionTuning) -> float:
	var up: float = smoothstep(0.0, t.rise_time, time)
	var down: float = 1.0 - smoothstep(t.clear_at, t.duration, time)
	var opens: float = smoothstep(t.rise_time, t.rise_time + 1.5, time)
	opens *= 1.0 - smoothstep(t.sleep_at - 0.6, t.sleep_at + 0.2, time)
	return up * down * lerpf(1.0, t.fog_open, opens)


## How much of the warrior shows in the stone number `index`, 0 to 1. Pure.
static func warrior_at(time: float, index: int, t: StoneVisionTuning) -> float:
	var from: float = t.wake_at + index * t.stagger
	var wakes: float = smoothstep(from, from + t.wake_time, time)
	return wakes * (1.0 - smoothstep(t.sleep_at, t.sleep_at + t.sleep_time, time))


## Between the stones, on the ground plane.
static func centre(stones: Array[MeshInstance3D]) -> Vector3:
	var sum := Vector3.ZERO
	for stone: MeshInstance3D in stones:
		sum += stone.global_position
	return sum / stones.size()


func _look(player: PlayerController, rig: CameraController) -> void:
	if rig == null:
		return
	var to: Vector3 = centre(_stones) - player.global_position
	var yaw: float = atan2(-to.x, -to.z)
	var turn := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	turn.set_ease(Tween.EASE_IN_OUT)
	var rig_yaw: float = rig.yaw + wrapf(yaw - rig.yaw, -PI, PI)
	turn.tween_property(rig, ^"yaw", rig_yaw, _tuning.turn_time)
	turn.tween_property(rig, ^"pitch", _tuning.pitch, _tuning.turn_time)
	# The player's front is -Z, like the camera's.
	var body_yaw: float = player.rotation.y + wrapf(yaw - player.rotation.y, -PI, PI)
	turn.tween_property(player, ^"rotation:y", body_yaw, _tuning.turn_time)


## A camera of its own, low before the stones: from the play camera the huaca may hide them.
func _set_shot(level: SectorLevel, own: Camera3D) -> void:
	_own_camera = own
	var middle: Vector3 = centre(_stones)
	var out: Vector3 = level.marker_position(&"Huaca") - middle
	out = Vector3(out.x, 0.0, out.z).normalized()
	var right: Vector3 = out.cross(Vector3.UP)
	var at: Vector3 = middle + out * _tuning.shot_place.x - right * _tuning.shot_place.y
	var local: Vector3 = level.sector.to_local(at)
	at.y = level.to_global_point(Vector2(local.x, local.z)).y + _tuning.shot_height
	var aim: Vector3 = middle + Vector3.UP * _tuning.shot_aim
	_shot = Transform3D(Basis.IDENTITY, at).looking_at(aim)
	_camera = Camera3D.new()
	_camera.fov = _tuning.shot_fov
	_camera.near = own.near
	_camera.far = own.far
	add_child(_camera)
	_camera.global_transform = _shot


func _film(time: float) -> void:
	if _camera == null:
		return
	var filming: bool = time >= _tuning.shot_from and time < _tuning.shot_until
	if filming:
		var share: float = inverse_lerp(_tuning.shot_from, _tuning.shot_until, time)
		_camera.global_position = _shot.origin - _shot.basis.z * _tuning.shot_advance * share
	if filming != _camera.current:
		(_camera if filming else _own_camera).make_current()


## Banks of fog lying on the ground, before and among the stones: cards in one MultiMesh.
func _raise_banks(level: SectorLevel, player: PlayerController) -> void:
	_fog = ShaderMaterial.new()
	_fog.shader = load(FOG_SHADER) as Shader
	_fog.set_shader_parameter(&"noise_map", TilingNoise.texture())
	_fog.set_shader_parameter(&"fog_color", _tuning.fog_color)
	_fog.set_shader_parameter(&"opacity", 0.0)
	var card := QuadMesh.new()
	card.size = _tuning.bank_size
	card.center_offset = Vector3(0.0, _tuning.bank_size.y * 0.5 - 0.5, 0.0)
	var cards := MultiMesh.new()
	cards.transform_format = MultiMesh.TRANSFORM_3D
	cards.mesh = card
	cards.instance_count = _tuning.banks
	var eye: Vector3 = level.sector.to_local(player.global_position)
	for i: int in _tuning.banks:
		var stone: Vector3 = _stones[i % _stones.size()].position
		# In front of a stone, towards Cusi, and to one side: nearer banks on the second round.
		var near: float = 0.12 + 0.3 * floorf(float(i) / _stones.size())
		var at: Vector3 = stone.lerp(eye, near) + Vector3(_rng.randf_range(-3.0, 3.0), 0.0, 0.0)
		at.y = level.layout.height_at(at.x, at.z)
		cards.set_instance_transform(i, Transform3D(Basis.IDENTITY, at))
	var banks := MultiMeshInstance3D.new()
	banks.name = "FogBanks"
	banks.multimesh = cards
	banks.material_override = _fog
	banks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(banks)
	banks.global_transform = level.sector.global_transform


func _raise_voices() -> void:
	for i: int in VOICES:
		var voice := AudioStreamPlayer3D.new()
		voice.bus = SOUND_BUS
		voice.unit_size = 14.0
		voice.max_distance = 120.0
		add_child(voice)
		_voices.append(voice)


## One blow, from one of the stones that have woken. Louder in the middle of the vision.
func _strike(time: float) -> void:
	_next_blow = time + _tuning.blow_every * _rng.randf_range(0.5, 1.8)
	if _tuning.blows.is_empty():
		return
	var middle: float = (_tuning.wake_at + _tuning.sleep_at) * 0.5
	var away: float = absf(time - middle) / (_tuning.sleep_at - middle)
	var voice: AudioStreamPlayer3D = _voices[_blows % VOICES]
	_blows += 1
	voice.stream = _tuning.blows[_rng.randi_range(0, _tuning.blows.size() - 1)]
	voice.global_position = _stones[_rng.randi_range(0, _stones.size() - 1)].global_position
	voice.pitch_scale = _tuning.blow_pitch * _rng.randf_range(0.85, 1.15)
	voice.volume_db = _tuning.blow_db - 12.0 * away * away
	voice.play()
