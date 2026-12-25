// The array of surfaces made by tools/textures/build_materials.py: RG slope, B tone, A height.
uniform sampler2DArray surfaces : filter_linear_mipmap_anisotropic, repeat_enable;

const float STONE = 0.0;
const float EARTH = 3.0;
const float GRASS = 4.0;
const float ROCK = 5.0;
const float PATH = 6.0;
const float HILLS = 7.0;
const float FIELDS = 8.0;

vec3 to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}
