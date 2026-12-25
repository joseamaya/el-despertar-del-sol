shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Small things far away (the houses of the town in the valley): colour, sun and haze already
// baked in the vertices (BackdropBuilder), and the mist of a vision (MistVeil) over them.
#include "res://resources/shaders/surface.gdshaderinc"

// The mist of a vision (MistVeil): how much thicker than at rest, and its colour.
uniform float mist = 0.0;
uniform vec3 mist_color : source_color = vec3(0.8);

void fragment() {
	ALBEDO = mix(mist_color, to_linear(COLOR.rgb), exp(-length(VERTEX) * mist));
}
