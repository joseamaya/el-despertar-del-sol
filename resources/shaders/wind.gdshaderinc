// Plants moved by the wind (F15): gusts cross the field as waves of the noise, each plant
// shivers on its own, and the root stays put. Shared by the modelled plants (plant_wind) and
// the grass cards (grass_cards).
#include "res://resources/shaders/cloud_shadow.gdshaderinc"

uniform float sway = 0.16;
uniform float gust_size = 34.0;
uniform float gust_speed = 7.0;
uniform float flutter = 0.03;

// How far the wind moves `at`, a point of a plant at `h` of its height (0 root, 1 tip), in the
// plant's own frame.
vec3 wind_offset(mat4 model, vec3 at, float h) {
	vec3 root = model[3].xyz;
	float gust = textureLod(noise_map, (root.xz - wind_dir * gust_speed * TIME) / gust_size, 0.0).r;
	float phase = root.x * 1.7 + root.z * 2.3 + at.x * 6.0;
	vec2 push = wind_dir * sway * (0.25 + 1.75 * smoothstep(0.35, 0.7, gust));
	push += vec2(sin(TIME * 5.1 + phase), cos(TIME * 4.3 + phase)) * flutter * (0.4 + gust);
	// World push to the plant's own frame: it is only turned and scaled evenly.
	mat3 m = mat3(model);
	vec3 offset = vec3(push.x, -length(push) * 0.35, push.y) * h * h;
	return (transpose(m) * offset) / dot(m[0], m[0]);
}
