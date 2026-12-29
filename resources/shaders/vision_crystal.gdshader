shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The crystal that falls into the spring (VisionCrystal): clear in the middle, with veins, and
// all its light at the edges and on the faces that turn to who looks.

uniform vec3 tint : source_color = vec3(0.8, 0.92, 1.0);
uniform float glow : hint_range(0.0, 16.0) = 4.0;

varying vec3 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 1.6);
	float vein = pow(1.0 - abs(sin(at.x * 41.0 + sin(at.z * 57.0) * 1.7)), 9.0);
	float glint = pow(facing, 14.0);
	vec3 clear = tint * vec3(0.1, 0.16, 0.24);
	ALBEDO = clear * (0.6 + 0.4 * glow) + tint * glow * (0.42 * rim + 0.16 * vein + 0.7 * glint);
}
