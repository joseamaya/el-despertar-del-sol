shader_type spatial;
// Skin and eyes. The texture has the skin's own colour divided out (a quarter: the look's
// colour as it is), so one body serves any tone. Red vertex colour: skin; none: the eyes. Green and blue place
// the face paint: a band across the eyes and lines on the cheeks.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform sampler2D detail : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tone : source_color = vec3(0.55, 0.36, 0.24);
uniform vec4 paint : source_color = vec4(0.0);
uniform vec4 cheeks : source_color = vec4(0.0);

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
		// Light goes a little way into skin and comes out red.
		BACKLIGHT = tone * vec3(0.22, 0.06, 0.03);
	} else {
		ALBEDO = tex;
		ROUGHNESS = 0.12;
		SPECULAR = 0.5;
	}
}
