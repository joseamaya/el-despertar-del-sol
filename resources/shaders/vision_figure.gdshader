shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The figure of light of Susurpuquio (LightFigure): a person whose skin, clothes and hair are
// light, with their folds and features still there. It gathers from the water up, its hem never
// quite leaves it, and its clothes float as if under water.

const int CLOTHES = 0;
const int SKIN = 1;
const int HAIR = 2;

uniform int part = 0;
uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail : filter_linear_mipmap_anisotropic;
uniform sampler2D locks : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tufts : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
// Light in full, light in the folds, and the edge against the night.
uniform vec3 bright : source_color = vec3(1.0, 0.95, 0.84);
uniform vec3 shade : source_color = vec3(0.24, 0.38, 0.62);
uniform vec3 edge : source_color = vec3(0.8, 0.92, 1.0);
uniform float glow : hint_range(0.0, 8.0) = 1.0;
// 0: not there yet; 1: whole.
uniform float gather : hint_range(0.0, 1.0) = 0.0;
// Height of the water (world) and of the figure.
uniform float foot = 0.0;
uniform float tall = 2.3;
// Towards who looks at it (world).
uniform vec3 front = vec3(0.0, 0.0, 1.0);
uniform float sway : hint_range(0.0, 0.3) = 0.07;

varying vec3 world;
varying vec3 facing;
varying flat vec2 axis_at;
varying flat float card;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	card = COLOR.b;
	axis_at = MODEL_MATRIX[3].xz;
	float h = clamp((world.y - foot) / tall, 0.0, 1.0);
	// What hangs free moves most: the hem, the edges of the mantle, the ends of the hair.
	float loose = part == SKIN ? 0.0 : part == HAIR ? 0.35 * smoothstep(0.93, 0.6, h) : smoothstep(0.72, 0.0, h);
	float t = TIME * 0.9;
	vec3 drift = vec3(
		sin(t + world.y * 3.1 + world.x * 2.0) + 0.5 * sin(t * 1.7 + world.y * 5.3 + world.z * 4.0),
		0.0,
		cos(t * 0.8 + world.y * 2.7 + world.z * 2.3) + 0.5 * sin(t * 1.4 + world.y * 4.1 + world.x * 5.0)
	);
	vec3 axis = vec3(MODEL_MATRIX[3].x, world.y, MODEL_MATRIX[3].z);
	// And opens over the water.
	vec3 open = (world - axis) * 0.55 * pow(1.0 - h, 5.0) * (part == CLOTHES ? 1.0 : 0.0);
	world += drift * sway * loose + open;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
	facing = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	float h = (world.y - foot) / tall;
	float n = texture(noise_map, vec2(world.x + world.z, world.y * 0.6) * 0.55).r;
	float fine = texture(noise_map, vec2(world.x - world.z, world.y * 0.5) * 1.9 + vec2(0.0, TIME * 0.05)).r;
	float ahead = gather * 1.45 - 0.1 - h - (n - 0.5) * 0.4 - (fine - 0.5) * 0.12;
	if (ahead < 0.0) {
		discard;
	}
	// The hem frays into threads that run down to the water.
	float thread = texture(noise_map, vec2((world.x - world.z) * 1.6, world.y * 0.16 + TIME * 0.07)).r;
	if (part != SKIN && h < 0.17 && smoothstep(0.02, 0.17, h) < (thread - 0.3) * 1.9) {
		discard;
	}
	vec3 normal = normalize(FRONT_FACING ? facing : -facing);
	float body = 1.0;
	if (part == CLOTHES) {
		vec4 cloth = texture(weave, UV * 15.0);
		body = 1.0 + 0.6 * cloth.b;
		normal = normalize(normal + vec3(cloth.r - 0.5, 0.0, cloth.g - 0.5) * 0.35);
		// Heavy cloth hangs in folds that open downwards.
		vec2 round_ = world.xz - axis_at;
		float a = atan(round_.x, round_.y);
		float below = smoothstep(0.86, 0.3, h);
		float wander = (texture(noise_map, vec2(a * 0.5, world.y * 0.12)).r - 0.5) * 5.0;
		float fold = a * 13.0 + wander + sin(world.y * 1.7) * 0.6 + sin(TIME * 0.5 + world.y * 2.0) * 0.25;
		vec3 along = vec3(round_.y, 0.0, -round_.x) / max(length(round_), 0.01);
		normal = normalize(normal + along * cos(fold) * mix(0.25, 1.0, below));
		body *= mix(1.0, 0.45 + 0.55 * smoothstep(-0.9, 0.5, sin(fold)), mix(0.35, 0.9, below));
	} else if (part == HAIR) {
		vec4 tex = card > 0.75 ? texture(tufts, UV) : texture(locks, UV);
		// The roots thin out at the forehead instead of ending in a line.
		if (card > 0.25 && card < 0.75) {
			tex.a *= smoothstep(0.86, 0.6, UV.y + (fine - 0.5) * 0.35);
		}
		if (tex.a < 0.45) {
			discard;
		}
		float strand = texture(locks, UV * vec2(3.0, 0.6) + vec2(0.27, 0.0)).b;
		body = 0.75 + 1.7 * tex.b * (0.25 + 0.9 * strand);
	} else if (COLOR.r > 0.5) {
		// The texture has the skin's own colour divided out: a quarter is even skin.
		body = clamp(texture(detail, UV).g * 4.0, 0.0, 1.4);
		body = mix(1.0, body * body, 0.85);
	} else {
		body = 1.7;
	}
	vec3 view = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	// Lit from the water it stands on and from before; the folds keep some of the night.
	vec3 key = normalize(front * 0.8 + vec3(0.0, 0.3, 0.0) + cross(front, vec3(0.0, 1.0, 0.0)) * 0.95);
	float lit = clamp(dot(normal, key) * 0.7 + 0.3, 0.0, 1.0);
	lit = lit * lit * 0.85;
	float rim = pow(1.0 - clamp(abs(dot(normal, view)), 0.0, 1.0), 2.6);
	vec3 out_ = mix(shade, bright, lit) * body;
	out_ += edge * rim * 0.85;
	// Brighter towards the water, and where it is still gathering.
	out_ *= 0.8 + 0.7 * pow(1.0 - clamp(h, 0.0, 1.0), 2.0);
	out_ += edge * 2.2 * (1.0 - smoothstep(0.0, 0.11, ahead));
	ALBEDO = out_ * glow;
}
