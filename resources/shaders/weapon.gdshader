shader_type spatial;
// Weapons and shields seen close (DECISIONS/0030): the look's colours in the vertices, and in
// their alpha what each part is made of (WeaponModel.MADE_OF). The relief is laid in the
// weapon's own space, so it moves with it: a weapon lies along X, a shield faces Z.
#include "res://resources/shaders/surface.gdshaderinc"

uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
// Between these metres along X the wood goes from its colour to the charred one.
uniform vec2 fired = vec2(1000.0, 1001.0);
uniform vec3 charred : source_color = vec3(0.13, 0.1, 0.08);

varying vec3 at;
varying vec3 facing;
varying flat int made_of;

void vertex() {
	at = VERTEX;
	facing = NORMAL;
	made_of = int((1.0 - COLOR.a) * 10.0 + 0.5);
}

void fragment() {
	vec3 col = to_linear(COLOR.rgb);
	vec3 n = normalize(facing);
	// Flat on the side it faces most, but round a haft: there it goes along and about.
	vec3 a = abs(n);
	vec3 u = a.x > max(a.y, a.z) ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 v = a.y > max(a.x, a.z) ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	vec2 uv = vec2(dot(at, u), dot(at, v));
	float around = atan(at.z, at.y);
	vec2 slope = vec2(0.0);
	float tone = 1.0;
	float rough = roughness;
	float metal = 0.0;
	if (made_of == 1) {
		// Pecked all over with a harder stone; three sides blended, for it is round.
		vec3 w = pow(a, vec3(4.0));
		w /= w.x + w.y + w.z;
		vec4 x = texture(surfaces, vec3(at.zy * 1.9, ROCK));
		vec4 y = texture(surfaces, vec3(at.xz * 1.9 + 0.3, ROCK));
		vec4 z = texture(surfaces, vec3(at.xy * 1.9 + 0.6, ROCK));
		vec3 bump = w.x * vec3(0.0, x.g - 0.5, x.r - 0.5) + w.y * vec3(y.r - 0.5, 0.0, y.g - 0.5) + w.z * vec3(z.rg - 0.5, 0.0);
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX * bump * 2.2);
		float grain = dot(w, vec3(texture(surfaces, vec3(at.zy * 7.0, STONE)).b, texture(surfaces, vec3(at.xz * 7.0, STONE)).b, texture(surfaces, vec3(at.xy * 7.0, STONE)).b));
		tone = dot(w, vec3(x.b, y.b, z.b)) * 1.2 + grain * 0.8;
	} else if (made_of == 2 || made_of == 6) {
		// Long streaks down the grain: along the haft, or along the palm rods (Y).
		vec2 grain = made_of == 2 ? vec2(at.x * 0.35, around * 0.55) : vec2(at.y * 0.5, at.x * 9.0);
		float streak = texture(surfaces, vec3(grain, STONE)).b + texture(surfaces, vec3(grain * vec2(1.7, 3.0) + 0.4, STONE)).b;
		tone = clamp(1.0 + (streak - 1.0) * (made_of == 2 ? 3.2 : 1.8), 0.35, 1.6);
		slope = made_of == 2 ? vec2(0.0) : vec2((streak - 1.0) * 0.6, 0.0);
		// Dark with hands where it is held.
		tone *= made_of == 2 ? mix(0.75, 1.0, smoothstep(0.05, 0.2, abs(at.x - 0.02))) : 1.0;
		rough = roughness * 0.85;
		if (made_of == 2) {
			// Fire runs up the grain in tongues.
			float burnt = smoothstep(fired.x, fired.y, at.x + (streak - 1.0) * 0.45);
			col = mix(col, charred, burnt);
			tone = mix(tone, 0.6 + 0.4 * tone, burnt);
		}
	} else if (made_of == 3) {
		// Two strands twisted together.
		float strand = abs(fract(around * 5.0 + at.x * 75.0) * 2.0 - 1.0);
		tone = mix(0.55, 1.15, smoothstep(0.0, 0.7, strand)) * (0.7 + 0.6 * texture(weave, vec2(around, at.x * 9.0)).b);
	} else if (made_of == 4) {
		vec4 cloth = texture(weave, uv * 20.0);
		slope = (cloth.rg * 2.0 - 1.0) * 0.7;
		tone = (0.15 + 1.3 * cloth.b) * (0.3 + 0.95 * texture(surfaces, vec3(uv * 1.1, EARTH)).b);
		// Handled and knocked about: darker towards the rim.
		tone *= mix(1.0, 0.6, smoothstep(0.1, 0.22, length(at.xy) + 0.08 * (texture(surfaces, vec3(uv * 1.5, EARTH)).b - 0.5)));
	} else if (made_of == 5) {
		vec4 s = texture(surfaces, vec3(uv * 2.6, EARTH));
		slope = (s.rg * 2.0 - 1.0) * 0.5;
		tone = 0.55 + 0.9 * s.b;
		rough = roughness * 0.75;
	} else if (made_of == 7) {
		// Cast copper: small pits, brown where hands and blows do not reach, bright at the points.
		vec2 face = a.x > 0.35 ? at.yz : vec2(at.x, around * 0.06);
		vec4 pits = texture(surfaces, vec3(face * 6.5, ROCK));
		float stain = texture(surfaces, vec3(face * 1.7 + 0.2, EARTH)).b;
		float worn = clamp(smoothstep(0.045, 0.115, length(at.yz)) + (stain - 0.5) * 0.9, 0.0, 1.0);
		slope = (pits.rg * 2.0 - 1.0) * 0.13;
		if (a.x > 0.35) {
			u = vec3(0.0, 1.0, 0.0);
			v = vec3(0.0, 0.0, 1.0);
		}
		tone = mix(0.42, 1.1, worn) * (0.7 + 0.6 * pits.b);
		rough = mix(0.62, 0.36, worn);
		metal = mix(0.45, 0.8, worn);
	}
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * MODEL_NORMAL_MATRIX * (u * slope.x + v * slope.y));
	ALBEDO = col * tone;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.25;
}
