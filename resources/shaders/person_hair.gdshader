shader_type spatial;
render_mode cull_disabled;
// Sheets of locks (B: tone, A: cover) and the brows, dyed by the look.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform vec4 dyes[2] : source_color;
// Loose and dusty (CharacterGarments.wear) instead of combed flat. 0: as it was.
uniform float wear : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D locks : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tufts : filter_linear_mipmap_anisotropic, repeat_disable;

// 0: a sheet of locks; 0.5: the coat under the tufts; 1: a tuft (tools/blender/tufts.py).
varying flat float card;
varying flat int dye;

void vertex() {
	dye = int(COLOR.r * 255.0 / 8.0);
	card = COLOR.b;
}

void fragment() {
	if (!IN_SHADOW_PASS && too_near(length(VERTEX), FRAGCOORD.xy)) {
		discard;
	}
	vec4 tex = texture(locks, UV);
	vec4 tuft = texture(tufts, UV);
	if (card > 0.25) {
		tex = card > 0.75 ? tuft : tex;
		// They have the normals of the head: the same from behind.
		NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
		// Each strand apart from the next.
		tex.b = max(tex.b * 1.45 - 0.2, 0.0);
	} else if (wear > 0.0) {
		// Strands part and end where they like.
		vec4 loose = texture(locks, UV * vec2(2.7, 1.0) + vec2(0.31, 0.0));
		tex.b = mix(tex.b, clamp(tex.b * 0.55 + loose.b * 0.75 - 0.12, 0.0, 1.0), wear);
		float parted = smoothstep(0.34, 0.24, loose.b) * smoothstep(0.35, 0.95, UV.y);
		tex.a *= 1.0 - wear * parted;
	}
	ALBEDO = dyes[clamp(dye, 0, 1)].rgb * (0.35 + 1.3 * tex.b);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	ROUGHNESS = 0.5 + 0.25 * (1.0 - tex.b);
	SPECULAR = 0.15;
}
