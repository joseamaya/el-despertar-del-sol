shader_type spatial;
// Skin and eyes. The texture has the skin's own colour divided out (a quarter: the look's
// colour as it is), so one body serves any tone. Red vertex colour: skin; none: the eyes. Green and blue place
// the face paint: a band across the eyes and lines on the cheeks.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform sampler2D detail : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tone : source_color = vec3(0.55, 0.36, 0.24);
uniform vec4 paint : source_color = vec4(0.0);
uniform vec4 cheeks : source_color = vec4(0.0);
// Out in the open (CharacterGarments.wear): pores, a little oil and uneven tan. 0: smooth.
uniform float wear : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable, hint_default_black;

void fragment() {
	if (!IN_SHADOW_PASS && too_near(length(VERTEX), FRAGCOORD.xy)) {
		discard;
	}
	vec3 tex = texture(detail, UV).rgb;
	if (COLOR.r > 0.5) {
		// The warm light of the levels adds its own red: the tone alone would turn orange.
		vec3 own = mix(vec3(dot(tone, vec3(0.3, 0.55, 0.15))), tone, 0.82);
		ALBEDO = tex * 4.0 * own;
		float band = smoothstep(0.072, 0.052, abs(COLOR.g - 0.5)) * step(0.28, COLOR.b);
		// Worn off here and there.
		band *= smoothstep(0.05, 0.16, tex.g);
		ALBEDO = mix(ALBEDO, paint.rgb, band * paint.a * 0.9);
		// Two short lines down each cheek.
		float side = abs(abs(COLOR.b - 0.52) - 0.03);
		float lines = smoothstep(0.017, 0.012, side) * smoothstep(0.065, 0.055, abs(COLOR.g - 0.27));
		ALBEDO = mix(ALBEDO, cheeks.rgb, lines * cheeks.a * 0.85);
		// Hardly any shine: against a low sun it breaks into sparks along the edges.
		ROUGHNESS = 0.75;
		SPECULAR = 0.12;
		if (wear > 0.0) {
			float pores = texture(grain, UV * 38.0).r - 0.5;
			float tan_ = texture(grain, UV * 5.0).r - 0.5;
			ALBEDO *= 1.0 + wear * (0.16 * pores + 0.28 * tan_);
			// Relief from the detail itself: wrinkles, lips and lids catch the low sun.
			vec2 px = 1.0 / vec2(textureSize(detail, 0));
			float here = tex.g;
			vec2 bump = vec2(texture(detail, UV + vec2(px.x, 0.0)).g, texture(detail, UV + vec2(0.0, px.y)).g) - here;
			NORMAL_MAP = vec3(clamp(0.5 - bump * 2.6 - vec2(pores, tan_) * 0.05, 0.0, 1.0), 1.0);
			NORMAL_MAP_DEPTH = wear;
			ROUGHNESS = mix(0.75, 0.62 + 0.2 * pores, wear);
			SPECULAR = mix(0.12, 0.2, wear);
		}
		// Light goes a little way into skin and comes out red.
		BACKLIGHT = tone * vec3(0.22, 0.06, 0.03);
	} else {
		ALBEDO = tex;
		ROUGHNESS = 0.12;
		SPECULAR = 0.5;
	}
}
