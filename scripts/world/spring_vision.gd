class_name SpringVision
extends Node3D
## The vision at the spring of Susurpuquio (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md
## §3): plays the VISION steps of the slice. The first one lights the spring, drops the
## crystal into the water and brings up the figure of light over it; the figure's words
## are the DIALOGUE step that follows. The second VISION step fades the figure and the
## light, and leaves the crystal glowing at the bottom until Cusi takes it.

signal vision_done

## What Cusi lays down to pray, and how it lies: to his right, up, and behind him.
const ARMS: Dictionary[String, Transform3D] = {
	"Champi": Transform3D(Basis.IDENTITY, Vector3(0.75, 0.07, 0.1)),
	"Huallcanca": Transform3D(Basis.IDENTITY, Vector3(-0.85, 0.06, 0.15)),
}

@export var tuning: VisionTuning
@export var pool: SpringPool
@export var slice: SliceDirector
@export var level: SectorLevel
## The mannequin every character shares, whose skeleton and animations move the figure.
@export var model_scene: PackedScene
## The figure's body, clothes and hair (tools/blender/people.py, "figura").
@export var person: PackedScene
@export var animator: CharacterAnimator
@export var dialogue: DialoguePlayer
@export var camera_rig: CameraController
## The figure faces this marker (where Cusi kneels).
@export var face_marker: StringName = &"Rezo"

var crystal: VisionCrystal
var figure: LightFigure
## Its own camera; null if the vision is only to be looked at (the filming tools).
var camera: VisionCamera
## Off, nobody's view is taken.
var films: bool = true
## The figure has shown and not faded yet.
var _shown: bool = false
var _tween: Tween
var _cusi: KneelingPose
var _laid: Array[Node3D] = []
var _moon: DirectionalLight3D
var _moon_energy: float = 0.0
var _sky_energy: float = 0.0


func _ready() -> void:
	assert(tuning != null and pool != null and slice != null, "SpringVision: parts.")
	assert(level != null and model_scene != null, "SpringVision: level and model.")
	assert(person != null, "SpringVision: the figure's person.")
	if dialogue != null:
		dialogue.line_shown.connect(film_line)
	slice.step_started.connect(_on_step_started)
	# After the pool, which is built once the level has made the sector.
	_build.call_deferred()


## Whether the figure is over the spring.
func is_shown() -> bool:
	return _shown


## Lights the spring, drops the crystal and brings up the figure; `vision_done` once it
## stands there.
func appear() -> void:
	_shown = true
	_kneel()
	_film(tuning.fall_shot)
	var water: Vector3 = pool.water_position()
	crystal.position = water + Vector3.UP * tuning.fall_height
	crystal.visible = true
	crystal.set_glow(tuning.crystal_glow)
	figure.visible = true
	figure.set_eyes(0.0)
	_restart_tween()
	(
		_tween
		. tween_property(crystal, ^"position", _crystal_rest(), tuning.fall_time)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	_tween.parallel().tween_method(_turn_crystal, 0.0, 1.0, tuning.fall_time)
	_tween.tween_callback(_on_crystal_landed)
	_tween.tween_method(pool.set_inner_light, 0.0, tuning.inner_peak, 0.6)
	_tween.parallel().tween_method(_set_night, 0.0, 1.0, tuning.figure_delay + 0.6)
	_tween.parallel().tween_method(figure.set_air, 0.0, 1.0, tuning.figure_delay + 0.6)
	_tween.tween_callback(_film.bind(tuning.gather_shot))
	_tween.tween_callback(_look_up)
	_tween.tween_method(_set_figure, 0.0, 1.0, tuning.fade_in)
	_tween.tween_callback(vision_done.emit)
	_tween.tween_method(figure.set_eyes, 0.0, 1.0, tuning.eyes_time)


## The figure goes back to the water and the light with it; the crystal stays at the bottom,
## faintly lit. `vision_done` once it is dark.
func vanish() -> void:
	_shown = false
	_film(tuning.leave_shot)
	_restart_tween()
	_tween.set_parallel()
	_tween.tween_method(_set_figure, 1.0, 0.0, tuning.fade_out)
	_tween.tween_method(figure.set_air, 1.0, 0.0, tuning.fade_out)
	_tween.tween_method(_set_night, 1.0, 0.0, tuning.fade_out)
	_tween.tween_method(pool.set_inner_light, tuning.inner_peak, tuning.inner_rest, tuning.fade_out)
	_tween.tween_method(
		crystal.set_glow, tuning.crystal_glow, tuning.crystal_rest_glow, tuning.fade_out
	)
	_tween.tween_callback(pool.strike).set_delay(tuning.fade_out * 0.7)
	_tween.chain().tween_callback(_after_vanish)


## Cuts to the shot of the figure's line `index`.
func film_line(index: int) -> void:
	if _shown and index < tuning.line_shots.size():
		_film(tuning.line_shots[index])


func _turn_crystal(share: float) -> void:
	crystal.basis = VisionCrystal.turn_at(share)


func _on_crystal_landed() -> void:
	crystal.strike(pool.water_position())
	pool.strike()
	pool.set_vision_light(true)


func _after_vanish() -> void:
	figure.visible = false
	pool.set_vision_light(false)
	if animator != null and films:
		animator.stop_attack()
		_lay_arms(false)
		if _cusi != null:
			_cusi.amount = 0.0
	if camera != null and camera_rig != null:
		camera.cut_to(camera_rig.camera)
	vision_done.emit()


## Cusi on his knees before the water, wherever he was when he prayed: the cut hides the step.
func _kneel() -> void:
	if animator == null or not films:
		return
	level.place_player_at(face_marker, level.sector.global_basis.inverse() * -_front())
	animator.play_and_hold(tuning.kneel_clip, tuning.kneel_speed, tuning.kneel_at)
	if _cusi == null:
		_cusi = KneelingPose.new()
		_cusi.name = "KneelingPose"
		_cusi.degrees = tuning.look_up
		level.player.find_child(CharacterGarments.SKELETON, true, false).add_child(_cusi)
	_lay_arms(true)


func _look_up() -> void:
	if _cusi != null:
		var lift: Tween = create_tween()
		lift.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lift.tween_property(_cusi, ^"amount", 1.0, tuning.look_up_time)


## His mace and shield on the ground beside him while he prays, and back on him after.
func _lay_arms(down: bool) -> void:
	for piece: Node3D in _laid:
		piece.queue_free()
	_laid.clear()
	var right: Vector3 = Vector3.UP.cross(_front())
	for title: String in ARMS:
		var worn := level.player.find_child(title, true, false) as Node3D
		if worn == null:
			continue
		worn.visible = not down
		if down:
			var place: Transform3D = ARMS[title]
			var copy: Node3D = _bare(worn)
			add_child(copy)
			var ground := Basis(right, Vector3.UP, _front())
			copy.global_basis = ground * place.basis
			var at: Vector3 = level.marker_position(face_marker) + ground * place.origin
			copy.global_position = at
			_laid.append(copy)


## The meshes of `piece`, without what moves them or hits.
func _bare(piece: Node3D) -> Node3D:
	var out := Node3D.new()
	var inverse: Transform3D = piece.global_transform.affine_inverse()
	for node: Node in [piece] + piece.find_children("*", "MeshInstance3D", true, false):
		var source := node as MeshInstance3D
		if source == null or source.mesh == null:
			continue
		var copy := MeshInstance3D.new()
		copy.mesh = source.mesh
		copy.material_override = source.material_override
		copy.transform = inverse * source.global_transform
		out.add_child(copy)
	return out


func _film(shot: VisionShot) -> void:
	if films and shot != null and camera_rig != null:
		camera.film(shot)


## How much of the figure is there, and its light with it.
func _set_figure(share: float) -> void:
	figure.set_amount(share)
	var at: Vector3 = Vector3.UP * tuning.cast_height + _front() * 0.35
	pool.set_cast(share, tuning.figure_color, tuning.cast_light, tuning.cast_range, at)


## How far the night has drawn back before the figure, 0 to 1.
func _set_night(share: float) -> void:
	if _moon != null:
		_moon.light_energy = _moon_energy * lerpf(1.0, tuning.moon_share, share)
	level.environment.ambient_light_energy = (_sky_energy * lerpf(1.0, tuning.sky_share, share))


## From the water to where Cusi kneels, on the ground.
func _front() -> Vector3:
	var to: Vector3 = level.marker_position(face_marker) - pool.water_position()
	return Vector3(to.x, 0.0, to.z).normalized()


func _restart_tween() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()


func _crystal_rest() -> Vector3:
	return pool.water_position() + Vector3.DOWN * tuning.rest_depth


func _build() -> void:
	crystal = VisionCrystal.new()
	crystal.name = "Crystal"
	add_child(crystal)
	crystal.build(tuning.crystal_size, tuning.crystal_color)
	crystal.visible = false
	_build_figure()


func _build_figure() -> void:
	_moon = level.get_node_or_null(^"Sun") as DirectionalLight3D
	if _moon != null:
		_moon_energy = _moon.light_energy
	_sky_energy = level.environment.ambient_light_energy
	figure = LightFigure.new()
	figure.name = "Figure"
	add_child(figure)
	figure.global_position = pool.water_position() + Vector3.UP * tuning.figure_lift
	figure.build(tuning, model_scene, person, _front())
	figure.visible = false
	camera = VisionCamera.new()
	camera.name = "Shot"
	add_child(camera)
	camera.set_stage(pool.water_position(), level.marker_position(face_marker))


## Once Cusi has taken the crystal, it leaves the water and the water goes dark.
func _sync_to_flags() -> void:
	if crystal.visible and slice.has_flag(tuning.taken_flag):
		crystal.visible = false
		pool.set_inner_light(0.0)


func _on_step_started(step: SliceStep) -> void:
	if crystal == null:
		return
	if step.kind == SliceStep.Kind.VISION:
		if _shown:
			vanish()
		else:
			appear()
	else:
		_sync_to_flags()
