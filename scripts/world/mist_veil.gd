class_name MistVeil
extends RefCounted
## Thickens and lifts the mist of a sector (F15): the engine's fog for what is near, and the
## same mist for the backdrop, the clouds and the far smoke, which are drawn without fog.
## Without it the ground turned white in front of hills that stayed clear.

const AIR: Array[StringName] = [&"mist", &"mist_color", &"mist_sky"]

var _env: Environment
var _materials: Array[ShaderMaterial] = []
var _density: float
var _color: Color
var _sky: float
var _scatter: float


## Takes the environment as it is now for the rest state, and what stands under `root`.
func _init(env: Environment, root: Node) -> void:
	_env = env
	_density = env.fog_density
	_color = env.fog_light_color
	_sky = env.fog_sky_affect
	_scatter = env.fog_sun_scatter
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var mat := (node as GeometryInstance3D).material_override as ShaderMaterial
		if mat != null and takes_mist(mat) and not _materials.has(mat):
			_materials.append(mat)


## The far materials it covers. For tests.
func materials() -> Array[ShaderMaterial]:
	return _materials


static func takes_mist(mat: ShaderMaterial) -> bool:
	if mat.shader == null:
		return false
	for uniform: Dictionary in mat.shader.get_shader_uniform_list():
		if AIR.has(StringName(uniform.name as String)):
			return true
	return false


## `share` from 0 (as it was) to 1 (`density` and `color`). The density grows by ratio: mist
## is seen by its thickness, so growing in a line it would hide the valley at the first step.
func set_share(share: float, density: float, color: Color) -> void:
	var start: float = maxf(_density, 0.0001)
	var now: float = start * pow(maxf(density, start) / start, share) if share > 0.0 else _density
	# The sky has no distance: it goes ahead, to be as white as the hills in front of it.
	var sky: float = 1.0 - pow(1.0 - share, 3.0)
	_env.fog_density = now
	_env.fog_light_color = _color.lerp(color, share)
	_env.fog_sky_affect = lerpf(_sky, 1.0, sky)
	# Mist this thick has no sun in it; and only the near one had it, so the hills stood out.
	_env.fog_sun_scatter = lerpf(_scatter, 0.0, sky)
	for mat: ShaderMaterial in _materials:
		mat.set_shader_parameter(&"mist", now - _density)
		mat.set_shader_parameter(&"mist_color", _env.fog_light_color)
		mat.set_shader_parameter(&"mist_sky", sky)
