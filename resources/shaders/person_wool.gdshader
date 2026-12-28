shader_type spatial;
render_mode cull_disabled;
// Clothes and what goes over them (docs/fases/F15-personajes.md). One mesh per person: the
// vertex colour says which of the look's dyes paints each part (red) and what it is made of
// (green: wool, metal, or smooth hide and feathers). UV is the flat cloth, in metres.

#include "res://resources/shaders/near_camera.gdshaderinc"

uniform vec4 dyes[24] : source_color;
// tools/textures/build_people.py: RG slope, B tone, A height.
uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float yarn = 15.0;
// Worn in the open (CharacterGarments.wear): faded dyes, dust from the hem up. 0: as new.
uniform float wear : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust : source_color = vec3(0.45, 0.35, 0.25);

varying flat int dye;
varying flat int made_of;
varying float height;

void vertex() {
	dye = int(COLOR.r * 255.0 / 8.0);
	made_of = int(COLOR.g * 255.0 / 64.0);
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - MODEL_MATRIX[3].y;
}

void fragment() {
	if (!IN_SHADOW_PASS && too_near(length(VERTEX), FRAGCOORD.xy)) {
		discard;
	}
	vec3 base = dyes[clamp(dye, 0, 23)].rgb;
	if (made_of == 1) {
		ALBEDO = base;
		METALLIC = 0.75;
		ROUGHNESS = 0.38;
	} else if (made_of == 2) {
		ALBEDO = base * (0.8 + 0.4 * texture(weave, UV * 3.0).b);
		ROUGHNESS = 0.65;
	} else {
		vec4 cloth = texture(weave, UV * yarn);
		// Hand-dyed wool is never one even colour.
		float dyeing = texture(weave, UV * 0.37 + 0.3).b + texture(weave, UV.yx * 0.9).b;
		if (wear > 0.0) {
			// Cochineal and earths, not modern reds: under the low sun a pure dye glows.
			float grey = dot(base, vec3(0.3, 0.55, 0.15));
			base = mix(base, vec3(grey), 0.2 * wear) * mix(1.0, 0.82, wear);
			float stain = texture(weave, UV * 1.3 + 0.17).b * 0.6 + dyeing * 0.35;
			float low = 1.0 - smoothstep(0.35, 1.25, height + (stain - 0.6) * 0.9);
			base = mix(base, dust * (0.6 + 0.5 * stain), wear * (0.04 + 0.32 * low));
		}
		ALBEDO = base * (0.35 + 1.3 * cloth.b) * (0.7 + 0.3 * dyeing);
		NORMAL_MAP = vec3(cloth.rg, 1.0);
		NORMAL_MAP_DEPTH = 0.9;
		ROUGHNESS = 0.95;
		SPECULAR = 0.0;
		// Loose fibre catches the light at the edges.
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		ALBEDO += base * rim * mix(0.35, 0.18, wear);
	}
}
