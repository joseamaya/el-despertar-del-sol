class_name SpringTuning
extends Resource
## The spring at Susurpuquio (F11 task 3a): the pool of stone, its still water and the one
## local light that only shines during the vision (docs/rendimiento/2026-12-noche-f11.md).

const WATER_SHADER: String = "res://resources/shaders/water_still.gdshader"

@export_group("Pool")
## Inner radius of the pool and height of its stone rim above the ground.
@export_range(0.5, 4.0, 0.05, "suffix:m") var radius: float = 1.4
@export_range(0.2, 1.2, 0.05, "suffix:m") var rim_height: float = 0.45
## How far below the top of the rim the water lies.
@export_range(0.0, 0.5, 0.01, "suffix:m") var water_drop: float = 0.12

@export_group("Water")
@export var deep_color: Color = Color(0.02, 0.04, 0.06)
@export var sky_tint: Color = Color(0.25, 0.32, 0.5)
@export_range(0.5, 10.0, 0.1) var fresnel_power: float = 4.0
@export_range(0.0, 1.0, 0.01) var roughness: float = 0.06
@export var ripple_scale: float = 3.0
@export var ripple_speed: float = 0.15
@export_range(0.0, 1.0, 0.01) var ripple_strength: float = 0.06
## Colour of the light from within the water (the crystal, task 3b).
@export var inner_color: Color = Color(0.75, 0.9, 1.0)

@export_group("Vision light")
@export var light_color: Color = Color(0.75, 0.9, 1.0)
@export_range(0.0, 16.0, 0.1) var light_energy: float = 2.0
@export_range(1.0, 20.0, 0.5, "suffix:m") var light_range: float = 7.0
@export_range(0.0, 4.0, 0.05, "suffix:m") var light_height: float = 1.2


## The water's material, with this tuning's values.
func water_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(WATER_SHADER) as Shader
	mat.set_shader_parameter(&"deep_color", deep_color)
	mat.set_shader_parameter(&"sky_tint", sky_tint)
	mat.set_shader_parameter(&"fresnel_power", fresnel_power)
	mat.set_shader_parameter(&"roughness_value", roughness)
	mat.set_shader_parameter(&"ripple_scale", ripple_scale)
	mat.set_shader_parameter(&"ripple_speed", ripple_speed)
	mat.set_shader_parameter(&"ripple_strength", ripple_strength)
	mat.set_shader_parameter(&"inner_color", inner_color)
	mat.set_shader_parameter(&"inner_light", 0.0)
	return mat
