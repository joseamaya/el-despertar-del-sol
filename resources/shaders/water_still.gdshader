shader_type spatial;
// Still water in a pool (F11 task 3a): a dark, glossy surface. The engine adds the sky's
// reflection and the moon's highlight (low roughness); this shader darkens it towards
// the deep colour when seen from above, lifts it towards the sky tint at grazing angles
// and moves it with a very slow ripple. No screen or depth reads: cheap on Mobile.
// `inner_light` lights it from within (the crystal falling, task 3b).
render_mode blend_mix, cull_back, specular_schlick_ggx, shadows_disabled;

uniform vec4 deep_color : source_color = vec4(0.02, 0.04, 0.06, 1.0);
uniform vec4 sky_tint : source_color = vec4(0.25, 0.32, 0.5, 1.0);
uniform float fresnel_power : hint_range(0.5, 10.0) = 4.0;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.06;
uniform float ripple_scale = 3.0;
uniform float ripple_speed = 0.15;
uniform float ripple_strength : hint_range(0.0, 1.0) = 0.06;
uniform vec4 inner_color : source_color = vec4(0.75, 0.9, 1.0, 1.0);
uniform float inner_light : hint_range(0.0, 16.0) = 0.0;
uniform float pool_radius = 1.4;
// Seconds since something fell into it; before that, none.
uniform float struck = 100.0;

varying vec2 pool_xz;

void vertex() {
	// -1..1 across the pool, whatever the mesh's UVs.
	pool_xz = VERTEX.xz / pool_radius;
}

void fragment() {
	vec2 p = pool_xz * ripple_scale;
	float t = TIME * ripple_speed;
	vec2 slope = vec2(
		sin(p.x * 6.1 + t * 3.0) + sin(p.y * 4.3 - t * 2.1),
		cos(p.y * 5.7 + t * 2.6) + cos(p.x * 3.9 + t * 1.7)
	) * ripple_strength * 0.5;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(slope.x, 0.0, slope.y, 0.0)).xyz);
	// Rings from where it fell.
	float spread = length(pool_xz) - struck * 0.55;
	float ring = sin(spread * 26.0) * exp(-abs(spread) * 5.0) * exp(-struck * 0.7);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(normalize(pool_xz + vec2(0.0001)) * ring * 0.55, 0.0, 0.0).xzyw).xyz);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	// Brightest in the middle of the pool: the light comes from below, broken by the water.
	float r = length(pool_xz);
	float centre = 1.0 - smoothstep(0.0, 1.0, r);
	float net = 1.0;
	vec2 q = pool_xz * 3.4;
	for (int i = 0; i < 3; i++) {
		q += vec2(sin(q.y * 1.7 + TIME * 0.7), cos(q.x * 1.5 - TIME * 0.6)) * 0.75;
		net = min(net, abs(sin(q.x + q.y)));
	}
	net = pow(1.0 - net, 5.0);
	ALBEDO = mix(deep_color.rgb, sky_tint.rgb, fresnel);
	ROUGHNESS = roughness_value;
	METALLIC = 0.0;
	SPECULAR = 0.6;
	EMISSION = inner_color.rgb * inner_light * (0.05 + 0.3 * centre * centre + 0.5 * net * (0.25 + 0.75 * centre) + 0.5 * max(ring, 0.0));
}
