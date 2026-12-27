// Someone who comes between the camera and Cusi thins out, dot by dot, instead of filling the
// screen (F15). `from_camera`: metres from the camera to the point.

const float GONE_AT = 0.9;
const float WHOLE_AT = 2.2;

bool too_near(float from_camera, vec2 pixel) {
	// Interleaved gradient noise: an even scatter of dots.
	float dots = fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
	return smoothstep(GONE_AT, WHOLE_AT, from_camera) <= dots * 0.999;
}
