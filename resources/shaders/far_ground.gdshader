shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// The valley and the hills beyond a sector. The vertices bring colour, sun and haze already
// baked (BackdropBuilder); here the gullies of the hills and the plots of the valley, which
// fade into the haze like the rest. Alpha of the vertices: how much of it is farmed.
#include "res://resources/shaders/surface.gdshaderinc"

uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);
uniform vec3 field_a : source_color = vec3(0.45, 0.5, 0.3);
uniform vec3 field_b : source_color = vec3(0.68, 0.56, 0.34);
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform float haze = 0.00045;
uniform float hills_span = 1800.0;
uniform float scrub_span = 310.0;
uniform float fields_span = 700.0;
// Snow above this height of the mesh (over 1: none).
uniform float snow_line = 100000.0;
// Colour of the air at the foot of an apu, and how much of it there and at the summit.
uniform vec3 air : source_color = vec3(0.7, 0.7, 0.75);
uniform vec2 air_share = vec2(0.0);
uniform vec3 snow : source_color = vec3(0.9, 0.92, 0.95);
// The mist of a vision (MistVeil): how much thicker than at rest, and its colour.
uniform float mist = 0.0;
uniform vec3 mist_color : source_color = vec3(0.8);
uniform float gullies : hint_range(0.0, 2.0) = 1.0;
// Under 1, drawn behind all the ground, however near it stands: the foot of an apu, of the
// colour of the air, showed through the dips of the hills like a hole.
uniform float depth_share : hint_range(0.01, 1.0) = 1.0;

// Tussocks and bushes of the near hills, over the colour of the ground: ichu / ground.
uniform vec3 tussock = vec3(1.0);
// What the light of the place does to these colours, which no lamp reaches: blue by night.
uniform vec3 tint : source_color = vec3(1.0);
uniform float tussocks : hint_range(0.0, 1.0) = 0.0;

varying vec3 at;
varying vec3 up;
varying float away;

void vertex() {
	at = VERTEX;
	up = NORMAL;
	vec4 seen = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	away = length(seen.xyz);
	POSITION = PROJECTION_MATRIX * seen;
	POSITION.z *= depth_share;
}

// Tufts seen from anywhere: the drawing doubles its size each time the distance does, so that
// there is always one to see, and never a blur.
float tufts_at(vec2 xz, float distance_) {
	float level = log2(max(distance_, 30.0) / 30.0);
	float span = 11.0 * exp2(floor(level));
	vec2 gx = dFdx(xz) * 0.5;
	vec2 gy = dFdy(xz) * 0.5;
	float fine = textureGrad(surfaces, vec3(xz / span, HILLS), gx / span, gy / span).b;
	span *= 2.0;
	float wide = textureGrad(surfaces, vec3(xz / span, HILLS), gx / span, gy / span).b;
	return mix(fine, wide, fract(level));
}

void fragment() {
	vec3 col = to_linear(COLOR.rgb) * tint;
	float clear = exp(-away * haze);
	vec3 n = normalize(up);
	vec4 hill = texture(surfaces, vec3(at.xz / hills_span, HILLS));
	vec4 scrub = texture(surfaces, vec3(at.zx / scrub_span, HILLS));
	float farmed = COLOR.a;
	vec2 slope = ((hill.rg - 0.5) * 2.0 + (scrub.rg - 0.5) * 0.8) * gullies * (1.0 - farmed * 0.9);
	// At hand the map of the hills is only a blur: there the tufts below take over.
	float far = snow_line > 2.5 ? smoothstep(150.0, 800.0, away) : 1.0;
	slope *= far;
	float lit = max(dot(normalize(n + vec3(slope.x, 0.0, slope.y)), to_sun), 0.0) + 0.3;
	float plain = max(dot(n, to_sun), 0.0) + 0.3;
	vec3 k = vec3(clamp(lit / plain, 0.35, 1.9)) * mix(1.0, hill.b + scrub.b, 0.8 * far);
	vec4 plot = texture(surfaces, vec3(at.xz / fields_span, FIELDS));
	vec3 crop = mix(field_a, field_b, plot.b) / (mix(field_a, field_b, 0.5) + 0.001);
	crop = mix(vec3(1.0), crop, 0.75) * mix(0.8, 1.0, plot.a) * (0.9 + 0.2 * plot.r);
	k = mix(k, crop, smoothstep(0.15, 0.6, farmed));
	col *= mix(vec3(1.0), k, clear);
	// Close by, tufts and clods; a street away they are already the colour of the hill.
	float close = 1.0 - smoothstep(120.0, 700.0, away);
	if (close > 0.0 && snow_line > 2.5) {
		float near = texture(surfaces, vec3(at.xz / 9.0, GRASS)).b * texture(surfaces, vec3(at.zx / 23.0, EARTH)).b;
		float tufts = texture(noise_map, at.xz / 61.0).r * 0.7 + texture(noise_map, at.xz / 17.0).r * 0.3;
		col *= mix(1.0, near * 4.0, close * 0.7) * mix(1.0, 0.45 + tufts * 1.1, close);
	}
	if (tussocks > 0.0 && snow_line > 2.5 && farmed < 0.95) {
		float drift = texture(noise_map, at.xz / 190.0).r * 0.6 + texture(noise_map, at.zx / 47.0).r * 0.4;
		float t = tufts_at(at.xz, away);
		float some = tussocks * (1.0 - farmed) * (1.0 - smoothstep(900.0, 1800.0, away));
		// Straw where the grass drifts, bare earth and dark bushes between.
		col *= mix(1.0, 0.95 + 0.3 * smoothstep(0.3, 0.7, drift), some);
		col *= mix(vec3(1.0), tussock, smoothstep(0.44, 0.62, t) * smoothstep(0.32, 0.6, drift) * some);
		col *= 1.0 - 0.24 * smoothstep(0.46, 0.38, t) * smoothstep(0.62, 0.4, drift) * some;
	}
	float white = smoothstep(snow_line, snow_line + 0.12, at.y + (hill.a - 0.5) * 0.3);
	white *= smoothstep(0.25, 0.6, n.y + (scrub.a - 0.5) * 0.5);
	ALBEDO = mix(col, snow * clamp(lit / 0.9, 0.45, 1.1), white * 0.9);
	ALBEDO = mix(ALBEDO, air, mix(air_share.x, air_share.y, smoothstep(0.1, 0.95, at.y)));
	ALBEDO = mix(mist_color, ALBEDO, exp(-away * mist));
}
