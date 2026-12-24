shader_type spatial;
// Ground and path of a sector with ambience (F15). The baked colour of each facet gives way
// to patches of earth and dry grass that ignore the grid; steep slopes show more earth.
// As a path, a trodden strip whose edge is eaten away by the same noise.
#include "res://resources/shaders/cloud_shadow.gdshaderinc"

uniform vec3 earth : source_color = vec3(0.45, 0.38, 0.31);
uniform vec3 grass : source_color = vec3(0.5, 0.48, 0.34);
uniform float patch_size = 26.0;
// How much of the facet's own baked colour stays.
uniform float facet : hint_range(0.0, 1.0) = 0.2;
uniform float grain : hint_range(0.0, 1.0) = 0.16;
uniform bool is_path = false;
// Path only: half of the ribbon, half of the trodden width, and how far the edge wanders (m).
uniform float ribbon_half = 2.0;
uniform float path_half = 1.25;
uniform float edge_wander = 0.6;

varying vec3 world;
varying float up;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
}

void fragment() {
	float mid = texture(noise_map, world.xz / 7.3).r;
	float fine = texture(noise_map, world.zx / 1.9).r;
	vec3 base = to_linear(COLOR.rgb);
	vec3 col;
	if (is_path) {
		float from_centre = abs(UV.x * 2.0 - 1.0) * ribbon_half;
		float edge = path_half + (mid - 0.5) * 2.2 * edge_wander + (fine - 0.5) * 0.25;
		// The line's ends are round and as ragged as its sides.
		float past = max(path_half - UV.y + (mid - 0.5) * edge_wander, 0.0);
		if (length(vec2(from_centre, past * 1.1)) > edge) {
			discard;
		}
		// Paler where it is trodden, darker towards the edge.
		float worn = 1.0 - smoothstep(0.0, path_half, from_centre);
		col = base * mix(0.96, 1.2, worn * smoothstep(0.3, 0.7, mid));
	} else {
		// Three flat tones with short, broken borders: painted patches, not a blur.
		float wide = texture(noise_map, world.xz / patch_size).r;
		float n = wide * 0.6 + mid * 0.3 + fine * 0.1;
		float dry = smoothstep(0.43, 0.47, n) * 0.5 + smoothstep(0.54, 0.58, n) * 0.5;
		// Bare earth and gullies running down the slopes.
		float steep = 1.0 - smoothstep(0.7, 0.93, up);
		float gully = texture(noise_map, vec2(world.z / 9.0, world.y / 60.0)).r;
		dry = mix(dry, smoothstep(0.44, 0.5, gully * 0.6 + n * 0.4) * 0.8, steep);
		col = mix(mix(earth, grass, dry), base, facet);
	}
	col *= 1.0 + (fine - 0.5) * 2.0 * grain;
	ALBEDO = col * cloud_light(world.xz);
	ROUGHNESS = 1.0;
	SPECULAR = 0.2;
}
