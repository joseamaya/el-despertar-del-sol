shader_type spatial;
render_mode depth_draw_never;
// The path (F15): trodden earth laid over the ground, that gives way to it at its edge clod by
// clod instead of ending in a line.
#include "res://resources/shaders/cloud_shadow.gdshaderinc"
#include "res://resources/shaders/surface.gdshaderinc"

uniform float relief : hint_range(0.0, 2.0) = 0.9;
// Half of the ribbon, half of the trodden width, and how far the edge wanders (m).
uniform float ribbon_half = 2.0;
uniform float path_half = 1.25;
uniform float edge_wander = 0.6;

varying vec3 world;
varying vec3 up;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec2 at = world.xz;
	float mid = texture(noise_map, at / 7.3).r;
	vec4 s = texture(surfaces, vec3(at / 2.9, PATH));
	float broad = texture(surfaces, vec3(at.yx / 17.0, PATH)).b;
	float from_centre = abs(UV.x * 2.0 - 1.0) * ribbon_half;
	float edge = path_half + (mid - 0.5) * 2.2 * edge_wander;
	// The line's ends are round and as ragged as its sides.
	float past = max(path_half - UV.y + (mid - 0.5) * edge_wander, 0.0);
	float off = length(vec2(from_centre, past * 1.1)) - edge;
	ALPHA = 1.0 - smoothstep(-0.55, 0.3, off + (s.a - 0.5) * 0.5);
	float worn = 1.0 - smoothstep(0.0, path_half, from_centre);
	vec3 col = to_linear(COLOR.rgb) * 1.35 * s.b * 2.0 * mix(0.8, 1.2, broad) * mix(1.0, 1.18, worn);
	vec2 slope = (s.rg * 2.0 - 1.0) * relief;
	vec3 dir = normalize(normalize(up) + vec3(slope.x, 0.0, slope.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(dir, 0.0)).xyz);
	ALBEDO = col * cloud_light(at);
	ROUGHNESS = 1.0;
	SPECULAR = 0.2;
}
