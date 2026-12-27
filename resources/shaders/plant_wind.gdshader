shader_type spatial;
render_mode cull_disabled;
// Ichu, shrubs and other plants moved by the wind (F15): gusts cross the field as waves of
// the noise, each plant shivers on its own, and the root stays put.
#include "res://resources/shaders/cloud_shadow.gdshaderinc"

uniform float sway = 0.16;
uniform float gust_size = 34.0;
uniform float gust_speed = 7.0;
uniform float flutter = 0.03;
// Blades take the light of the ground they grow on; shrubs keep their facets.
uniform float up_normal : hint_range(0.0, 1.0) = 1.0;
// Leans that normal towards the sun, as if its light came through the blades.
uniform vec3 sun_lean = vec3(0.0);
uniform float root_dark : hint_range(0.0, 1.0) = 0.3;
uniform float plant_height = 0.8;

// As they recede, plants take the colour of the ground.
uniform float far_blend : hint_range(0.0, 1.0) = 0.0;
uniform vec3 ground_tint : source_color = vec3(0.5, 0.48, 0.34);
uniform float dye : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dye_color : source_color = vec3(0.78, 0.66, 0.4);

varying vec3 tint;
varying float away;
varying vec3 up_view;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float h = clamp(VERTEX.y / plant_height, 0.0, 1.3);
	float gust = textureLod(noise_map, (root.xz - wind_dir * gust_speed * TIME) / gust_size, 0.0).r;
	float phase = root.x * 1.7 + root.z * 2.3 + VERTEX.x * 6.0;
	vec2 push = wind_dir * sway * (0.25 + 1.75 * smoothstep(0.35, 0.7, gust));
	push += vec2(sin(TIME * 5.1 + phase), cos(TIME * 4.3 + phase)) * flutter * (0.4 + gust);
	// World push to the plant's own frame: it is only turned and scaled evenly.
	mat3 m = mat3(MODEL_MATRIX);
	vec3 offset = vec3(push.x, -length(push) * 0.35, push.y) * h * h;
	VERTEX += (transpose(m) * offset) / dot(m[0], m[0]);
	// The slope the plant stands on, if its MultiMesh carries it (SectorVegetation).
	vec3 slope = INSTANCE_CUSTOM.xyz;
	slope = dot(slope, slope) > 0.25 ? slope : vec3(0.0, 1.0, 0.0);
	up_view = (VIEW_MATRIX * vec4(normalize(slope + sun_lean), 0.0)).xyz;
	away = far_blend * smoothstep(10.0, 55.0, distance(root, CAMERA_POSITION_WORLD));
	float own = textureLod(noise_map, root.xz / 5.7, 0.0).r;
	tint = vec3(mix(1.0 - root_dark, 1.0, clamp(h * 1.4, 0.0, 1.0)));
	tint *= 0.88 + 0.36 * own;
	tint *= cloud_light(root.xz);
}

void fragment() {
	// Here and not in the vertex: the back of a blade would turn it upside down.
	NORMAL = normalize(mix(NORMAL, up_view, up_normal));
	vec3 own = mix(to_linear(COLOR.rgb), dye_color * (0.7 + 0.5 * COLOR.g), dye);
	ALBEDO = mix(own, ground_tint, away) * tint;
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
