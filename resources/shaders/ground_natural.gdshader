shader_type spatial;
// Ground of a sector with ambience (F15): earth and dry grass with their own relief, mixed by
// height, so that the grass thins out between the clods; steep slopes show the rock below.
#include "res://resources/shaders/cloud_shadow.gdshaderinc"
#include "res://resources/shaders/surface.gdshaderinc"

uniform vec3 earth : source_color = vec3(0.45, 0.38, 0.31);
uniform vec3 grass : source_color = vec3(0.5, 0.48, 0.34);
uniform vec3 stone : source_color = vec3(0.5, 0.46, 0.42);
uniform float patch_size = 26.0;
// 1: the noise that eats the edge of the bare rock lies on the rock face itself. From above
// (0) it stretches into upright streaks, which on a long wall look like teeth.
uniform float edge_on_face : hint_range(0.0, 1.0) = 0.0;
// Share of the bare rock of the banks that is earth with grass on it instead.
uniform float soil_banks : hint_range(0.0, 1.0) = 0.0;
// Tussocks painted from where the real ones are no longer drawn.
uniform float far_tussocks : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tussock : source_color = vec3(0.78, 0.66, 0.4);
uniform float relief : hint_range(0.0, 2.0) = 1.0;

// How close the spot is to a wall, a house or a rock (SectorContact).
uniform sampler2D contact : filter_linear, repeat_disable, hint_default_black;
uniform float contact_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sector_size = vec2(1.0);
uniform vec2 sector_turn = vec2(1.0, 0.0);
// Where the middle of this ground is, in the frame of the level: not 0 for a neighbour.
uniform vec2 sector_at = vec2(0.0);

varying vec3 world;
varying vec3 up;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec2 at = world.xz;
	float wide = texture(noise_map, at / patch_size).r;
	float mid = texture(noise_map, at / 7.3).r;
	vec4 soil = texture(surfaces, vec3(at / 2.7, EARTH));
	vec4 turf = texture(surfaces, vec3(at.yx / 2.2, GRASS));
	// Much larger and turned: it breaks the repetition of both.
	float broad = texture(surfaces, vec3((at.x + at.y) / 19.0, (at.x - at.y) / 19.0, EARTH)).b;
	float n = wide * 0.6 + mid * 0.4 + (broad - 0.5) * 0.25;
	float cover = smoothstep(0.36, 0.62, n);
	float w = smoothstep(0.2, 0.8, cover + (turf.a - soil.a) * 0.45);
	vec3 u = normalize(up);
	float steep = 1.0 - smoothstep(0.62, 0.86, u.y);
	w *= 1.0 - steep * 0.65;
	// Dust and roots of the grass on the bare earth: never two colours side by side.
	vec3 bare_earth = mix(earth, grass, 0.35) * 1.25;
	vec3 col = mix(bare_earth * soil.b * 2.0, grass * turf.b * 2.0, w);
	vec2 slope = mix(soil.rg, turf.gr, w) * 2.0 - 1.0;
	vec3 dir = vec3(slope.x, 0.0, slope.y);
	if (steep > 0.01) {
		bool wide_x = abs(u.x) < abs(u.z);
		vec2 face = vec2(wide_x ? world.x : world.z, -world.y);
		vec4 cliff = texture(surfaces, vec3(face / 6.0, ROCK));
		float own = texture(noise_map, face / 9.0).r * 0.5 + texture(noise_map, face.yx / 3.7).r * 0.5;
		float edge = mix(n, own, edge_on_face);
		float bare = smoothstep(0.35, 0.75, steep * 0.8 + (cliff.a - 0.5) * 0.5 + (edge - 0.5));
		// Earth has slid over most of the bank; the rock shows only in some stretches.
		float slid = soil_banks * smoothstep(0.62, 0.38, own * 0.5 + wide * 0.5);
		vec3 slope_soil = mix(bare_earth, grass, 0.45 * smoothstep(0.35, 0.65, own)) * cliff.b * 2.0;
		vec3 rock = mix(stone, bare_earth, soil_banks * 0.35) * cliff.b * 2.0;
		col = mix(col, mix(rock, slope_soil, slid), bare);
		vec2 cut = cliff.rg * 2.0 - 1.0;
		dir = mix(dir, vec3(wide_x ? cut.x : 0.0, -cut.y, wide_x ? 0.0 : cut.x), bare);
	}
	if (far_tussocks > 0.0) {
		float away = smoothstep(28.0, 75.0, distance(world, CAMERA_POSITION_WORLD));
		float tufts = texture(surfaces, vec3(at / 9.0, HILLS)).b;
		float drift = smoothstep(0.36, 0.6, n) * (1.0 - steep * 0.5);
		float mask = smoothstep(0.42, 0.62, tufts) * drift * away * far_tussocks;
		col = mix(col * mix(1.0, 0.86, drift * away * far_tussocks), tussock, mask * 0.6);
	}
	if (contact_amount > 0.0) {
		vec2 own = vec2(at.x * sector_turn.x - at.y * sector_turn.y, at.x * sector_turn.y + at.y * sector_turn.x);
		float near = texture(contact, (own - sector_at) / sector_size + 0.5).r * contact_amount;
		float worn = smoothstep(0.1, 0.8, near + (soil.a - 0.5) * 0.5);
		col = mix(col, bare_earth * soil.b * 1.5, worn * 0.7);
		col *= 1.0 - 0.55 * near * near;
	}
	col *= 0.85 + 0.35 * wide;
	col *= mix(0.85, 1.15, broad);
	dir = normalize(u + dir * relief);
	NORMAL = normalize((VIEW_MATRIX * vec4(dir, 0.0)).xyz);
	ALBEDO = col * cloud_light(world.xz);
	ROUGHNESS = 1.0;
	// Far off and against the sun the shine broke into white sparks.
	SPECULAR = 0.2 * (1.0 - smoothstep(20.0, 60.0, distance(world, CAMERA_POSITION_WORLD)));
}
