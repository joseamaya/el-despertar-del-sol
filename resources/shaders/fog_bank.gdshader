shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A bank of fog lying on the ground (StoneVision): a card that turns to the camera around its
// height, soft at every edge, torn by noise that drifts across the slope.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 fog_color : source_color = vec3(0.7, 0.75, 0.8);
uniform float opacity : hint_range(0.0, 1.0) = 0.0;
// Metres per second it drifts, and metres its noise spans before it repeats.
uniform float drift = 0.7;
uniform float span = 17.0;
// Metres from the camera at which a bank starts to show and shows in full.
uniform vec2 near_fade = vec2(2.0, 7.0);
// 1: gone before its upper edge.
uniform float top_fade : hint_range(0.0, 1.0) = 0.0;

varying vec2 lie;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	vec2 look = normalize(CAMERA_POSITION_WORLD.xz - at.xz + vec2(0.0001));
	vec3 right = vec3(look.y, 0.0, -look.x);
	vec3 world = at + right * VERTEX.x + vec3(0.0, VERTEX.y, 0.0);
	lie = vec2(VERTEX.x + at.x * 3.7 + at.z * 1.9, VERTEX.y * 1.8);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	vec2 uv = lie / span;
	float t = TIME * drift / span;
	float n = texture(noise_map, uv + vec2(t, 0.0)).r * 0.62;
	n += texture(noise_map, uv * 2.3 + vec2(t * 1.7, t * 0.5)).r * 0.38;
	float x = abs(UV.x * 2.0 - 1.0);
	float y = 1.0 - UV.y;
	float edge = (1.0 - smoothstep(0.25, 1.0, x)) * smoothstep(0.04, 0.42, y);
	// Its top is ragged: the noise says how high it reaches.
	edge *= 1.0 - smoothstep(0.1, 0.9, y - (n - 0.5) * 1.2);
	// A low card would show its upper edge, straight as a ruler.
	edge *= 1.0 - top_fade * smoothstep(0.72, 0.98, y);
	// Never a card across the face of the camera.
	edge *= smoothstep(near_fade.x, near_fade.y, length(VERTEX));
	ALBEDO = fog_color * (0.72 + 0.2 * n);
	ALPHA = opacity * edge * smoothstep(0.18, 0.7, n + 0.15);
}
