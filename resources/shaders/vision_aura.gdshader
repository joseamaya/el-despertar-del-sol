shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Light standing over the spring behind the figure (LightFigure): one card that turns to the
// camera, with no rays nor ring (they would say who it is), only air that glows and stirs.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.7, 0.86, 1.0);
uniform float strength : hint_range(0.0, 2.0) = 0.0;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	vec2 look = normalize(CAMERA_POSITION_WORLD.xz - at.xz + vec2(0.0001));
	vec3 right = vec3(look.y, 0.0, -look.x);
	// Behind who stands in it, from wherever it is seen.
	vec3 world = at + right * VERTEX.x + vec3(0.0, VERTEX.y, 0.0) - vec3(look.x, 0.0, look.y) * 0.45;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float y = 1.0 - UV.y;
	float n = texture(noise_map, vec2(UV.x * 0.5, y * 0.35 - TIME * 0.035)).r;
	n = 0.45 + 1.1 * n * texture(noise_map, vec2(UV.x * 1.3 + 0.4, y * 0.6 - TIME * 0.06)).r * 1.6;
	// Wide at the water, closing upwards.
	float half_ = mix(0.85, 0.42, smoothstep(0.0, 0.8, y));
	float across = exp(-3.2 * (x * x) / (half_ * half_)) * (1.0 - smoothstep(0.75, 1.0, x));
	float up = smoothstep(0.0, 0.03, y) * pow(1.0 - y, 1.5);
	ALBEDO = tint * strength * across * up * n;
}
