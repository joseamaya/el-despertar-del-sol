shader_type spatial;
render_mode cull_disabled;
// Trees moved by the wind (F15). The colour's alpha says what is what, as in the scenery: under
// one it is bark, which only leans; the leaves also shiver. Their normals come from the crown's
// shape and are the same on both sides, or the back of each leaf would be a dark spot.
#include "res://resources/shaders/cloud_shadow.gdshaderinc"

uniform float sway = 0.16;
uniform float gust_size = 34.0;
uniform float gust_speed = 7.0;
uniform float flutter = 0.03;
uniform float plant_height = 8.0;
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);
// How much of the sun behind them the leaves let through.
uniform float through : hint_range(0.0, 1.0) = 0.35;

varying vec3 tint;
varying vec3 crown;
varying float leaf;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void vertex() {
	leaf = step(0.95, COLOR.a);
	vec3 root = MODEL_MATRIX[3].xyz;
	float h = clamp(VERTEX.y / plant_height, 0.0, 1.3);
	float gust = textureLod(noise_map, (root.xz - wind_dir * gust_speed * TIME) / gust_size, 0.0).r;
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = at.x * 2.1 + at.z * 2.7 + at.y * 1.9;
	vec2 push = wind_dir * sway * (0.3 + 1.6 * smoothstep(0.35, 0.7, gust)) * 1.6 * h * h;
	push += vec2(sin(TIME * 3.9 + phase), cos(TIME * 3.3 + phase)) * flutter * leaf * (0.5 + gust);
	mat3 m = mat3(MODEL_MATRIX);
	VERTEX += (transpose(m) * vec3(push.x, 0.0, push.y)) / dot(m[0], m[0]);
	crown = (VIEW_MATRIX * vec4(normalize(m * NORMAL), 0.0)).xyz;
	float own = textureLod(noise_map, root.xz / 5.7, 0.0).r;
	// Deep in the crown there is less light: the leaves of the rim and the top catch it.
	tint = vec3(mix(1.0, 0.75 + 0.45 * own, leaf)) * cloud_light(root.xz);
}

void fragment() {
	NORMAL = normalize(crown);
	vec3 sun = normalize((VIEW_MATRIX * vec4(to_sun, 0.0)).xyz);
	float behind = max(-dot(NORMAL, sun), 0.0) * leaf;
	ALBEDO = to_linear(COLOR.rgb) * tint;
	EMISSION = ALBEDO * vec3(1.0, 1.05, 0.6) * behind * through;
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
