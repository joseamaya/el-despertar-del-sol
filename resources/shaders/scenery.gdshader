shader_type spatial;
// Walls, houses and rocks: the colour of the palette in the vertices, and the relief of what
// they are made of (SurfaceKind, in the alpha), laid on each face down its own slope: thatch
// runs to the eaves. Two texture samples per pixel.
#include "res://resources/shaders/surface.gdshaderinc"

uniform float relief : hint_range(0.0, 2.0) = 1.3;
uniform float tone : hint_range(0.0, 1.0) = 0.9;
// Metres a surface spans before it repeats, from stone to path.
const float SPANS[7] = { 1.7, 1.5, 2.4, 2.4, 2.0, 7.0, 2.6 };

// Damp and dust at the foot of what stands on the ground (SectorContact). 0: none.
uniform float grime : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D ground_height : filter_linear, repeat_disable;
uniform vec2 sector_size = vec2(1.0);
uniform vec2 sector_turn = vec2(1.0, 0.0);

// Cloth: the weave of people's clothes, and its threads to the metre.
uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float yarn = 24.0;

varying vec3 world;
varying float foot;
varying flat float kind;

void vertex() {
	kind = floor((1.0 - COLOR.a) * 10.0 + 0.5);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	foot = 9.0;
	if (grime > 0.0) {
		// Read a little in front of the wall: behind it the terrace may be higher.
		vec2 at = world.xz + normalize(MODEL_NORMAL_MATRIX * NORMAL).xz * 0.9;
		vec2 own = vec2(at.x * sector_turn.x - at.y * sector_turn.y, at.x * sector_turn.y + at.y * sector_turn.x);
		vec2 uv = own / sector_size + 0.5;
		if (all(greaterThan(uv, vec2(0.0))) && all(lessThan(uv, vec2(1.0)))) {
			foot = world.y - textureLod(ground_height, uv, 0.0).r;
		}
	}
}

void fragment() {
	vec3 col = to_linear(COLOR.rgb);
	if (kind > 0.5 && kind < 7.5) {
		// The face itself, not its normals: on a rounded stone they fan out.
		vec3 n = normalize(cross(dFdy(world), dFdx(world)));
		vec3 side = vec3(1.0, 0.0, 0.0);
		vec3 along = vec3(0.0, 0.0, 1.0);
		vec2 uv = world.xz;
		float lean = length(n.xz);
		if (lean > 0.3) {
			// In steps, so that faces a little askew share one lie.
			float yaw = floor(atan(n.x, n.z) / 0.2618 + 0.5) * 0.2618;
			float tilt = floor(lean * 8.0 + 0.5) / 8.0;
			float run = sqrt(max(1.0 - tilt * tilt, 0.0));
			side = vec3(cos(yaw), 0.0, -sin(yaw));
			along = vec3(sin(yaw) * run, -tilt, cos(yaw) * run);
			// Each side starts elsewhere: no two alike.
			uv = vec2(dot(world, side), -world.y / tilt) + floor(yaw * 7.0) * vec2(0.37, 0.61);
		}
		float layer = floor(kind + 0.5) - 1.0;
		uv /= SPANS[int(layer)];
		vec4 s = texture(surfaces, vec3(uv, layer));
		// The same surface much larger: stains and wear that hide the repetition.
		float wear = texture(surfaces, vec3(uv.yx * 0.17, layer)).b;
		vec2 slope = (s.rg * 2.0 - 1.0) * relief;
		// Plaster smoothed by hand: under a low sun its full relief looks like gravel.
		slope *= layer == 2.0 ? 1.0 - 0.5 * grime : 1.0;
		vec3 bump = mat3(VIEW_MATRIX) * (side * slope.x + along * slope.y);
		NORMAL = normalize(NORMAL + bump);
		col *= mix(1.0, s.b * 2.0, tone) * mix(1.0, wear * 2.0, 0.45) * 1.08;
		if (grime > 0.0) {
			// It climbs unevenly, and most into what is already worn.
			float low = 1.0 - smoothstep(0.0, 0.55 + wear * 0.9, foot);
			col = mix(col, vec3(0.16, 0.115, 0.075) * (0.5 + s.b), low * grime * 0.55);
			col *= 1.0 - 0.45 * grime * (1.0 - smoothstep(-0.05, 0.3, foot));
			// Rain runs from the eaves down the plaster.
			float runs = texture(surfaces, vec3(uv.x * 0.9, uv.y * 0.06, layer)).b;
			col *= mix(1.0, 0.72 + 0.56 * runs, grime * 0.5);
		}
		AO = mix(0.75, 1.0, smoothstep(0.0, 0.5, s.a));
	}
	if (kind > 9.5) {
		vec3 face = abs(INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		// On its flattest side; the threads run level and upright.
		bool lies = face.y > max(face.x, face.z);
		vec3 across = face.x > face.z && !lies ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		vec3 up = lies ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
		vec2 uv = vec2(dot(world, across), dot(world, up));
		vec4 cloth = texture(weave, uv * yarn);
		// Hand-dyed, and dirty from the road; the stains run on from one side to the next.
		vec2 stain = vec2(world.x + world.z, world.y + 0.5 * (world.x - world.z));
		float dyeing = texture(surfaces, vec3(stain * 0.6, EARTH)).b;
		vec2 slope = (cloth.rg * 2.0 - 1.0) * 0.8;
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (across * slope.x + up * slope.y));
		col *= (0.25 + 1.3 * cloth.b) * (0.62 + 0.45 * dyeing);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
	// Far off and against the sun the shine broke into white sparks.
	SPECULAR = 0.2 * (1.0 - smoothstep(20.0, 60.0, distance(world, CAMERA_POSITION_WORLD)));
}
