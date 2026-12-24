shader_type spatial;
// Walls, houses and rocks: the colour of the palette in the vertices, and the relief of what
// they are made of (SurfaceKind, in the alpha), laid on each face down its own slope: thatch
// runs to the eaves. Two texture samples per pixel.
#include "res://resources/shaders/surface.gdshaderinc"

uniform float relief : hint_range(0.0, 2.0) = 1.3;
uniform float tone : hint_range(0.0, 1.0) = 0.9;
// Metres a surface spans before it repeats, from stone to path.
const float SPANS[7] = { 1.7, 1.5, 2.4, 2.4, 2.0, 7.0, 2.6 };

varying vec3 world;
varying flat float kind;

void vertex() {
	kind = floor((1.0 - COLOR.a) * 10.0 + 0.5);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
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
		vec3 bump = mat3(VIEW_MATRIX) * (side * slope.x + along * slope.y);
		NORMAL = normalize(NORMAL + bump);
		col *= mix(1.0, s.b * 2.0, tone) * mix(1.0, wear * 2.0, 0.45) * 1.08;
		AO = mix(0.75, 1.0, smoothstep(0.0, 0.5, s.a));
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.2;
}
