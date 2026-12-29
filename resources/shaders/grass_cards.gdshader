shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
// Clumps of grass drawn on crossed cards (tools/textures/build_grass.py), in the same wind as
// the modelled plants. R tone, G dryness, B light let through, A cover.
#include "res://resources/shaders/wind.gdshaderinc"

uniform sampler2D clumps : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 green : source_color = vec3(0.42, 0.43, 0.28);
uniform vec3 straw : source_color = vec3(0.78, 0.66, 0.4);
// Light of the sun seen through the blades, and where it comes from (world).
uniform vec3 glow : source_color = vec3(1.0, 0.8, 0.5);
uniform vec3 sun_dir = vec3(0.0, 0.3, 1.0);
uniform float through : hint_range(0.0, 2.0) = 0.6;
uniform vec3 sun_lean = vec3(0.0);
uniform float plant_height = 0.8;
// As they recede, plants take the colour of the ground.
uniform float far_blend : hint_range(0.0, 1.0) = 0.0;
uniform vec3 ground_tint : source_color = vec3(0.5, 0.48, 0.34);
// Straw of a roof: lit as the thatch it lies on, and as light at its root as at its tip.
uniform float on_roof : hint_range(0.0, 1.0) = 0.0;
uniform float cut : hint_range(0.0, 1.0) = 0.38;

varying float away;
varying float light;
varying float dry;
varying float facing;
varying vec3 up_view;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	VERTEX += wind_offset(MODEL_MATRIX, VERTEX, clamp(VERTEX.y / plant_height, 0.0, 1.3));
	vec3 slope = INSTANCE_CUSTOM.xyz;
	slope = dot(slope, slope) > 0.25 ? slope : vec3(0.0, 1.0, 0.0);
	// Between the ground's normal and the card's own: one light, but not a flat one.
	vec3 own = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 roof = own.y < 0.0 ? -own : own;
	vec3 lit = mix(slope + sun_lean + own * 0.35, roof, on_roof);
	up_view = (VIEW_MATRIX * vec4(normalize(lit), 0.0)).xyz;
	away = far_blend * smoothstep(14.0, 60.0, distance(root, CAMERA_POSITION_WORLD));
	float patch_ = textureLod(noise_map, root.xz / 5.7, 0.0).r;
	float wide = textureLod(noise_map, root.xz / 31.0, 0.0).r;
	// Per clump: worked out per pixel, some GPUs broke it into black dashes in the lit mist.
	facing = max(dot(normalize(root - CAMERA_POSITION_WORLD), normalize(sun_dir)), 0.0);
	light = (0.75 + 0.5 * patch_) * cloud_light(root.xz);
	dry = (wide - 0.5) * 1.4 + (patch_ - 0.5) * 0.5;
}

void fragment() {
	vec4 t = texture(clumps, UV);
	// Thin blades fade in the smaller mipmaps: give them back the cover they lose.
	float mip = max(textureQueryLod(clumps, UV).x, 0.0);
	ALPHA = clamp(t.a * (1.0 + mip * 0.14), 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = cut;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(clumps, 0));
	NORMAL = normalize(up_view);
	float tone = t.r;
	if (on_roof > 0.5) {
		tone /= 0.42 + 0.58 * clamp((t.b - 0.15) * 2.0, 0.0, 1.0);
	}
	vec3 own = mix(green, straw, clamp(t.g + dry, 0.0, 1.0)) * (0.12 + 1.25 * tone);
	ALBEDO = clamp(mix(own, ground_tint * (0.35 + 0.8 * t.r), away) * light, 0.0, 1.0);
	// Against the sun the tips light up.
	vec3 lit = own * glow * t.b * through * (1.0 - away) * (0.25 + facing * facing * facing);
	BACKLIGHT = clamp(lit, 0.0, 1.0);
	// No shine: with the light let through it broke into white and black sparks.
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
