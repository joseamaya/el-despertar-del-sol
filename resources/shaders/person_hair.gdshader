shader_type spatial;
render_mode cull_disabled;
// Sheets of locks (B: tone, A: cover) and the brows, dyed by the look.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform vec4 dyes[2] : source_color;
uniform sampler2D locks : filter_linear_mipmap_anisotropic, repeat_enable;

varying flat int dye;

void vertex() {
	dye = int(COLOR.r * 255.0 / 8.0);
}

void fragment() {
	if (!IN_SHADOW_PASS && too_near(length(VERTEX), FRAGCOORD.xy)) {
		discard;
	}
	vec4 tex = texture(locks, UV);
	ALBEDO = dyes[clamp(dye, 0, 1)].rgb * (0.35 + 1.3 * tex.b);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	ROUGHNESS = 0.5 + 0.25 * (1.0 - tex.b);
	SPECULAR = 0.15;
}
