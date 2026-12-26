shader_type spatial;
// Running water of a stream (F15): streaks that travel along the ribbon, pale foam where it
// frets at the banks, and a glossy skin that takes the sky. UV: across 0..1, along in metres.
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 water : source_color = vec3(0.36, 0.48, 0.55);
uniform vec3 foam : source_color = vec3(0.85, 0.9, 0.95);
uniform float width = 1.0;
uniform float flow = 0.9;
// How much foam it carries, and how fine its ripples are.
uniform float streaks = 1.0;
uniform float grain = 1.0;

void fragment() {
	float across = UV.x * width;
	float a = texture(noise_map, vec2(across / 2.2, (UV.y - TIME * flow) / 7.0) * grain).r;
	float b = texture(noise_map, vec2(across / 1.1 + 0.4, (UV.y - TIME * flow * 1.6) / 3.1) * grain).r;
	float ripple = a * 0.6 + b * 0.4;
	float bank = smoothstep(0.32, 0.5, abs(UV.x - 0.5));
	float white = smoothstep(0.66 - bank * 0.12, 0.76 - bank * 0.12, ripple);
	vec3 deep = water * mix(0.55, 1.0, bank * 0.5 + ripple * 0.6);
	ALBEDO = mix(deep, foam, white * 0.35 * streaks);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4((a - 0.5) * 0.5, 0.0, (b - 0.5) * 0.5, 0.0) * mix(0.3, 1.0, streaks)).xyz);
	ROUGHNESS = mix(0.18, 0.8, white);
	SPECULAR = 0.5;
}
