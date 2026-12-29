class_name KitLlama
extends RefCounted
## The llama of levels with ambience (F15): its skin and its fleece, two surfaces with their
## own coat, which the shader also walks (`step`), for it has no skeleton.

const PIECE: String = "res://assets/environment/kit/llama.glb"
const SHADER: String = "res://resources/shaders/llama_coat.gdshader"
const TUFTS: String = "res://assets/characters/people/tufts.png"
## Metres it covers in a whole turn of its step.
const STEP_LENGTH: float = 1.15
## The alpha that tells the shader eyes and toenails from the coat.
const DARK_ALPHA: float = 0.25


## A mesh of its own for each animal: the coat and the step are in its materials.
static func mesh(wool: Color, tuning: LlamaPenTuning, index: int) -> ArrayMesh:
	var out := ArrayMesh.new()
	var scene: Node = (load(PIECE) as PackedScene).instantiate()
	var skin: Array = _surface(scene, "body", wool)
	var eyes: Array = _surface(scene, "eyes", Color(tuning.dark, DARK_ALPHA))
	_append(skin, eyes)
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, skin)
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _surface(scene, "wool", wool))
	scene.free()
	for i: int in 2:
		out.surface_set_material(i, _coat(tuning, index, i == 1))
	return out


## Puts the animal `walked` metres into its walk; `share` 0 is standing, 1 a full step.
static func step(llama: MeshInstance3D, walked: float, share: float) -> void:
	for i: int in llama.mesh.get_surface_count():
		var mat := llama.mesh.surface_get_material(i) as ShaderMaterial
		mat.set_shader_parameter(&"phase", fposmod(walked / STEP_LENGTH, 1.0))
		mat.set_shader_parameter(&"stride", share)


static func _coat(tuning: LlamaPenTuning, index: int, fleece: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER) as Shader
	mat.set_shader_parameter(&"tufts", load(TUFTS))
	mat.set_shader_parameter(&"noise_map", TilingNoise.texture())
	mat.set_shader_parameter(&"fleece", 1.0 if fleece else 0.0)
	mat.set_shader_parameter(&"dark", _rgb(tuning.dark))
	mat.set_shader_parameter(&"patch_color", _rgb(tuning.patch_color))
	var patches: float = 0.0
	if not tuning.patches.is_empty():
		patches = tuning.patches[index % tuning.patches.size()]
	mat.set_shader_parameter(&"patches", patches)
	mat.set_shader_parameter(&"seed", float(index))
	return mat


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


static func _surface(scene: Node, part: String, colour: Color) -> Array:
	var node := scene.get_node(part) as MeshInstance3D
	var source: Array = node.mesh.surface_get_arrays(0)
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	for kind: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]:
		out[kind] = source[kind]
	var colours := PackedColorArray()
	colours.resize((source[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colours.fill(colour)
	out[Mesh.ARRAY_COLOR] = colours
	return out


static func _append(to: Array, more: Array) -> void:
	var base: int = (to[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	for kind: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
		to[kind] = to[kind] + more[kind]
	var indices := to[Mesh.ARRAY_INDEX] as PackedInt32Array
	for i: int in more[Mesh.ARRAY_INDEX] as PackedInt32Array:
		indices.append(base + i)
	to[Mesh.ARRAY_INDEX] = indices
	# The skin is dyed by its place, not by a texture.
	to[Mesh.ARRAY_TEX_UV] = null
