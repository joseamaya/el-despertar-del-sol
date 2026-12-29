shader_type spatial;
render_mode cull_disabled;
// A llama (KitLlama): skin and cards of fleece dyed by its vertex colour, with paler belly and
// darker muzzle and shanks, and the legs, neck and tail moved here: it has no skeleton.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform sampler2D tufts : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
// 1: cards of fleece; 0: the skin under them.
uniform float fleece = 0.0;
uniform vec3 dark = vec3(0.2, 0.16, 0.13);
uniform vec3 patch_color = vec3(0.85, 0.8, 0.72);
// How much of the coat is of the other colour.
uniform float patches : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;
// The walk: how far into the step (in turns) and how long the step is (0: standing).
uniform float phase = 0.0;
uniform float stride : hint_range(0.0, 1.0) = 0.0;

varying vec3 rest;

vec3 to_linear(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

vec3 swing(vec3 p, vec2 pivot, float angle) {
	vec2 d = p.yz - pivot;
	return vec3(p.x, pivot + vec2(d.x * cos(angle) - d.y * sin(angle), d.x * sin(angle) + d.y * cos(angle)));
}

void vertex() {
	rest = VERTEX;
	vec3 p = VERTEX;
	// Head and tail are +Z and -Z. A walk: hind and fore of a side half a step apart.
	float front = step(0.0, p.z);
	float side = step(0.0, p.x);
	float turn = TAU * (phase + side * 0.5 + front * 0.25);
	float leg = smoothstep(0.92, 0.66, p.y) * smoothstep(0.02, 0.07, abs(p.x)) * stride;
	float hip = front > 0.5 ? 0.37 : -0.40;
	// The belly between them stays where it is.
	leg *= max(smoothstep(0.72, 0.64, p.y), smoothstep(0.27, 0.13, abs(p.z - hip)));
	// The knee gives as the foot comes forward.
	float lifts = max(cos(turn), 0.0);
	float shank = smoothstep(0.50, 0.40, p.y) * leg;
	p = swing(p, vec2(0.44, front > 0.5 ? 0.37 : -0.52), (front > 0.5 ? 0.75 : 0.55) * lifts * shank);
	p = swing(p, vec2(0.92, hip), -0.38 * sin(turn) * leg);
	p.y += 0.018 * cos(turn * 2.0) * stride * smoothstep(0.6, 1.0, p.y);
	// The neck: it nods with the step; standing, it looks about, slowly.
	float neck = smoothstep(1.12, 1.70, p.y) * smoothstep(0.30, 0.55, p.z);
	float time = TIME + seed * 7.0;
	float look = (sin(time * 0.31) + sin(time * 0.73 + 1.7)) * 0.16 * (1.0 - stride);
	p = swing(p, vec2(1.10, 0.45), neck * (0.05 * sin(TAU * phase * 2.0) * stride + 0.02 * sin(time * 0.9)));
	vec2 about = p.xz - vec2(0.0, 0.62);
	float yaw = look * neck;
	p.xz = vec2(0.0, 0.62) + vec2(about.x * cos(yaw) + about.y * sin(yaw), about.y * cos(yaw) - about.x * sin(yaw));
	// An ear turns now and then.
	float ear = smoothstep(1.80, 1.93, rest.y) * step(0.0, rest.x * (sin(time * 0.21) > 0.0 ? 1.0 : -1.0));
	p.x += ear * 0.018 * max(sin(time * 2.6), 0.0) * step(0.6, sin(time * 0.47));
	// It breathes.
	p.x *= 1.0 + 0.012 * sin(time * 1.9) * smoothstep(0.7, 0.9, p.y) * smoothstep(1.3, 1.1, p.y);
	VERTEX = p;
}

void fragment() {
	if (!IN_SHADOW_PASS && too_near(length(VERTEX), FRAGCOORD.xy)) {
		discard;
	}
	vec3 coat = COLOR.rgb;
	vec2 lie = vec2(rest.z * 0.9 + rest.x * 0.8, rest.y) + seed * vec2(0.31, 0.17);
	vec2 wide = lie * vec2(0.42, 0.26);
	float blotch = texture(noise_map, wide).r * 0.75 + texture(noise_map, wide * 2.7).r * 0.25;
	// The head, of one colour.
	blotch += smoothstep(1.50, 1.62, rest.y);
	if (patches > 0.0) {
		float ragged = (texture(noise_map, lie * 9.0).r - 0.5) * 0.09;
		coat = mix(coat, patch_color, smoothstep(0.035, -0.035, blotch + ragged - mix(0.2, 0.8, patches)));
	}
	// Paler under the belly; dusty, uneven wool.
	coat = mix(coat, coat * 1.12 + 0.03, smoothstep(0.95, 0.75, rest.y) * smoothstep(0.5, 0.7, rest.y));
	coat *= 0.86 + 0.28 * texture(noise_map, lie * 1.7).r;
	// The face is short hair: darker to the nose; the shanks, with the dirt of the pen.
	float muzzle = smoothstep(0.77, 0.92, rest.z) * step(1.5, rest.y);
	coat = mix(coat, dark, muzzle * 0.8);
	coat = mix(coat, dark * 1.5, smoothstep(0.42, 0.05, rest.y) * 0.45);
	bool eyes = COLOR.a < 0.5;
	if (eyes) {
		coat = dark * 0.35;
	}
	if (fleece > 0.5) {
		vec4 tuft = texture(tufts, UV);
		// Deep between the locks, pale at their tips; the roots fade into the lock above.
		float along = fract(UV.y * 3.0);
		coat *= 0.66 + 0.62 * tuft.b;
		float root = texture(noise_map, vec2(UV.x * 1.3 + rest.z * 5.0, rest.x * 5.0)).r;
		ALPHA = tuft.a * smoothstep(0.0, 0.12, along - 0.45 * root + 0.06);
		ALPHA_SCISSOR_THRESHOLD = 0.42;
		NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	} else if (!eyes) {
		// Fine hair lying down the skin.
		float hair = texture(noise_map, vec2((rest.z + rest.x) * 14.0, rest.y * 5.0)).r;
		coat *= 0.88 + 0.24 * hair;
	}
	ALBEDO = to_linear(coat);
	ROUGHNESS = eyes ? 0.12 : 0.95;
	SPECULAR = eyes ? 0.6 : 0.1;
	if (!eyes) {
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		ALBEDO += ALBEDO * rim * 0.5;
	}
}
