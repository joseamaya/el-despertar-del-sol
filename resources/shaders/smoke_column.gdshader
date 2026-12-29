shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Smoke that rises, curls and comes apart (F15): one card that turns to the camera around its
// height. The thread is narrow and dense over the fire; it swings, widens and is eaten away by
// noise that climbs with it, faster at its heart. The side of the sun is lighter.

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec4 smoke_color : source_color = vec4(0.36, 0.33, 0.32, 1.0);
uniform vec3 light_color : source_color = vec3(0.86, 0.82, 0.78);
uniform vec3 to_sun = vec3(1.0, 0.3, 0.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.6;
uniform float column_height = 200.0;
// Share of the height the smoke climbs per second.
uniform float rise_speed = 0.03;
uniform float seed = 0.0;
// How far the wind carries the top, in metres.
uniform vec2 lean = vec2(0.0);
// Half of the card, as a share of the height.
uniform float reach = 0.55;
// The mist of a vision (MistVeil): how much thicker than at rest, and its colour.
uniform float mist = 0.0;
uniform vec3 mist_color : source_color = vec3(0.8);

varying float drift;
varying float sun_side;

void vertex() {
	vec3 to_eye = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	vec2 look = normalize(to_eye.xz + vec2(0.0001));
	vec3 right = vec3(look.y, 0.0, -look.x);
	vec3 world = MODEL_MATRIX[3].xyz + right * VERTEX.x + vec3(0.0, VERTEX.y, 0.0);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
	drift = dot(lean, right.xz) / column_height;
	sun_side = dot(normalize(to_sun), right);
}

float puffs(vec2 uv) {
	return texture(noise_map, uv).r * 0.6 + texture(noise_map, uv * 2.3 + 0.31).r * 0.28
			+ texture(noise_map, uv * 5.1 + 0.77).r * 0.12;
}

void fragment() {
	float y = 1.0 - UV.y;
	float x = (UV.x * 2.0 - 1.0) * reach;
	float t = TIME * rise_speed;
	float s = seed * 0.173;
	// The thread swings more the higher it is; slow waves that climb with the smoke.
	float swing = 0.3 * sin(y * 4.3 - t * 4.1 + seed) + 0.2 * sin(y * 7.9 - t * 6.7 + seed * 2.7);
	float curl = 0.3 * sin(y * 15.1 - t * 14.0 + seed * 1.9) + 0.2 * sin(y * 23.7 - t * 19.0 + seed * 4.1);
	float centre = drift * pow(y, 1.4) + swing * 0.62 * pow(y, 1.1) + curl * 0.16 * y;
	float width = 0.018 + 0.2 * pow(y, 0.85);
	float r = (x - centre) / width;
	// The puffs hang back at the sides. A fixed lag, not a slower climb: that would shear them
	// more every second, into threads.
	vec2 uv = vec2((x - centre) * 0.9 + s, y * 0.85 - t * 1.15 + 0.07 * min(r * r, 1.5));
	uv += (vec2(puffs(uv * 1.3), puffs(uv.yx * 1.3 + 0.4)) - 0.5) * 0.22 * (0.3 + y);
	float n = puffs(uv);
	float body = exp(-r * r * 1.5);
	// It frays as it climbs: more of the noise, less of the thread.
	float d = body * (1.15 - 0.45 * y) + (n - 0.5) * mix(1.7, 2.8, y) * smoothstep(0.02, 0.5, body);
	float dense = smoothstep(0.22, 1.05, d);
	float fade = smoothstep(0.0, 0.03, y) * pow(1.0 - y, 1.5);
	float shade = puffs(uv + vec2(sun_side * 0.05, 0.03));
	float light = clamp(0.45 + r * sun_side * 0.3 + (n - shade) * 3.0 + y * 0.25, 0.0, 1.0);
	ALBEDO = mix(smoke_color.rgb, light_color, light);
	ALBEDO = mix(mist_color, ALBEDO, exp(-length(VERTEX) * mist));
	ALPHA = opacity * dense * fade * smoothstep(1.0, 0.8, abs(x) / reach);
}
