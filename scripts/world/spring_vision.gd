class_name SpringVision
extends Node3D
## The vision at the spring of Susurpuquio (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md
## §3): plays the VISION steps of the slice. The first one lights the spring, drops the
## crystal into the water and brings up the figure of light over it; the figure's words
## are the DIALOGUE step that follows. The second VISION step fades the figure and the
## light, and leaves the crystal glowing at the bottom until Cusi takes it.

signal vision_done

@export var tuning: VisionTuning
@export var pool: SpringPool
@export var slice: SliceDirector
@export var level: SectorLevel
## The mannequin every character shares: the figure is it, all of it light.
@export var model_scene: PackedScene
## The figure faces this marker (where Cusi kneels).
@export var face_marker: StringName = &"Rezo"

var crystal: MeshInstance3D
var figure: Node3D
var _figure_material: StandardMaterial3D
var _crystal_material: StandardMaterial3D
## The figure has shown and not faded yet.
var _shown: bool = false
var _tween: Tween


func _ready() -> void:
	assert(tuning != null and pool != null and slice != null, "SpringVision: parts.")
	assert(level != null and model_scene != null, "SpringVision: level and model.")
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
	pool.set_vision_light(true)
	var water: Vector3 = pool.water_position()
	crystal.position = water + Vector3.UP * tuning.fall_height
	crystal.visible = true
	_set_crystal_glow(tuning.crystal_glow)
	_restart_tween()
	(
		_tween
		. tween_property(crystal, ^"position", _crystal_rest(), tuning.fall_time)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	_tween.tween_method(pool.set_inner_light, 0.0, tuning.inner_peak, 0.6)
	_tween.tween_interval(tuning.figure_delay)
	_tween.tween_callback(func() -> void: figure.visible = true)
	_tween.tween_method(_set_figure_fade, 0.0, 1.0, tuning.fade_in)
	_tween.tween_callback(vision_done.emit)


## Fades the figure and the light; the crystal stays at the bottom, faintly lit.
## `vision_done` once it is dark.
func vanish() -> void:
	_shown = false
	_restart_tween()
	_tween.set_parallel()
	_tween.tween_method(_set_figure_fade, 1.0, 0.0, tuning.fade_out)
	_tween.tween_method(pool.set_inner_light, tuning.inner_peak, tuning.inner_rest, tuning.fade_out)
	_tween.tween_method(
		_set_crystal_glow, tuning.crystal_glow, tuning.crystal_rest_glow, tuning.fade_out
	)
	_tween.chain().tween_callback(_after_vanish)


func _after_vanish() -> void:
	figure.visible = false
	pool.set_vision_light(false)
	vision_done.emit()


func _restart_tween() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()


func _crystal_rest() -> Vector3:
	return pool.water_position() + Vector3.DOWN * tuning.rest_depth


func _set_figure_fade(amount: float) -> void:
	_figure_material.albedo_color.a = tuning.figure_alpha * amount
	_figure_material.emission_energy_multiplier = tuning.figure_glow * amount


func _set_crystal_glow(energy: float) -> void:
	_crystal_material.emission_energy_multiplier = energy


func _build() -> void:
	_crystal_material = StandardMaterial3D.new()
	_crystal_material.albedo_color = tuning.crystal_color
	_crystal_material.emission_enabled = true
	_crystal_material.emission = tuning.crystal_color
	crystal = MeshInstance3D.new()
	crystal.name = "Crystal"
	var box := BoxMesh.new()
	box.size = tuning.crystal_size
	crystal.mesh = box
	crystal.material_override = _crystal_material
	crystal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crystal.visible = false
	add_child(crystal)
	_build_figure()


func _build_figure() -> void:
	_figure_material = StandardMaterial3D.new()
	_figure_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_figure_material.albedo_color = tuning.figure_color
	_figure_material.emission_enabled = true
	_figure_material.emission = tuning.figure_color
	figure = model_scene.instantiate() as Node3D
	figure.name = "Figure"
	add_child(figure)
	for node: Node in figure.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		mesh.material_override = _figure_material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	figure.position = pool.water_position() + Vector3.UP * tuning.figure_lift
	var to: Vector3 = level.marker_position(face_marker) - figure.position
	# The mannequin's front is +Z.
	figure.rotation.y = atan2(to.x, to.z)
	var anim := figure.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null and anim.has_animation(tuning.figure_clip):
		anim.play(tuning.figure_clip)
	_set_figure_fade(0.0)
	figure.visible = false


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
