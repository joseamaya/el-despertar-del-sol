shader_type spatial;
// Clouds as a dome around the camera (F15), behind everything. Not in the sky shader: one
// that uses TIME redraws the sky's reflections every frame (docs/rendimiento, F13 base).
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled,
	skip_vertex_transform;

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 lit : source_color = vec3(1.0, 0.98, 0.94);
uniform vec3 shade : source_color = vec3(0.7, 0.75, 0.82);
uniform vec2 wind_dir = vec2(1.0, 0.0);
uniform vec2 sun_dir = vec2(1.0, 0.0);
uniform vec2 offset = vec2(0.0);
uniform float drift = 0.004;
uniform float cloud_scale = 0.13;
uniform float cover : hint_range(0.0, 1.0) = 0.45;
// The mist of a vision (MistVeil) over the sky.
uniform float mist_sky : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.85;

varying vec3 dir;

// Large banks first; the smaller scales eat their edges into billows.
float field(vec2 uv) {
	float banks = texture(noise_map, uv).r;
	float puffs = texture(noise_map, uv * 3.1 + vec2(0.37, 0.11)).r;
	float curls = texture(noise_map, uv * 8.7 + vec2(0.71, 0.53)).r;
	return banks * 0.62 + puffs * 0.27 + curls * 0.11;
}

void vertex() {
	dir = VERTEX;
	vec4 clip = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX, 1.0);
	// Reversed Z: just in front of the far plane.
	POSITION = vec4(clip.xy, clip.w * 0.0000001, clip.w);
}

void fragment() {
	vec3 d = normalize(dir);
	float height = max(d.y, 0.0);
	vec2 uv = d.xz / (height + 0.24) * cloud_scale + offset - wind_dir * drift * TIME;
	float n = field(uv);
	float edge = mix(0.66, 0.4, cover);
	float body = smoothstep(edge, edge + 0.16, n);
	// Lit on the side of the sun: less cloud that way means more light here. The thick of a
	// cloud is grey underneath, and its thin edges glow.
	float towards = field(uv + sun_dir * 0.03);
	float thick = smoothstep(edge + 0.02, edge + 0.24, n);
	float light = clamp(0.72 + (n - towards) * 5.0 - thick * 0.42, 0.0, 1.0);
	ALBEDO = mix(shade, lit, light);
	ALPHA = body * mix(0.75, 1.0, thick) * opacity * smoothstep(0.02, 0.22, d.y) * (1.0 - mist_sky);
}
