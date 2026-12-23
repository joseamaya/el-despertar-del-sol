// Shadows of the clouds drifting over the ground (F15): how much light is left at a world
// position. The same field for the ground and the plants, so a shadow crosses both at once.
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec2 wind_dir = vec2(1.0, 0.0);
uniform float cloud_shade : hint_range(0.0, 1.0) = 0.0;
uniform float cloud_shadow_size = 220.0;
uniform float cloud_drift = 4.0;

float cloud_light(vec2 world_xz) {
	vec2 uv = (world_xz - wind_dir * cloud_drift * TIME) / cloud_shadow_size;
	float n = textureLod(noise_map, uv, 0.0).r;
	return 1.0 - cloud_shade * smoothstep(0.5, 0.62, n);
}
