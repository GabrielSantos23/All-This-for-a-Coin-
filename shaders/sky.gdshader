shader_type sky;
// Céu de desenho: três faixas de azul, clarão em volta do sol e nuvens finas pinceladas. De noite, lua e estrelas.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float night = 0.0;
uniform float dusk = 0.0;
uniform bool moon = false;

float star(vec2 at) {
	vec2 cell = floor(at);
	vec3 r = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	float d = length(at - cell - 0.2 - r.xy * 0.6);
	return step(0.86, r.z) * smoothstep(0.03 + 0.09 * r.x, 0.02, d) * (0.65 + 0.35 * sin(TIME * (1.0 + r.x * 2.0) + r.y * 40.0));
}

void sky() {
	float up = max(EYEDIR.y, 0.0);
	vec3 low = mix(mix(vec3(0.68, 0.83, 0.91), vec3(0.98, 0.62, 0.42), dusk), vec3(0.13, 0.19, 0.36), night);
	vec3 mid = mix(mix(vec3(0.33, 0.57, 0.8), vec3(0.66, 0.47, 0.62), dusk), vec3(0.06, 0.1, 0.25), night);
	vec3 high = mix(mix(vec3(0.15, 0.32, 0.6), vec3(0.24, 0.27, 0.52), dusk), vec3(0.025, 0.04, 0.13), night);
	vec3 c = mix(low, mid, smoothstep(0.0, 0.28, up));
	c = mix(c, high, smoothstep(0.22, 0.85, up));
	c = mix(c, vec3(1.0, 0.93, 0.78), 0.55 * exp(-up * 14.0) * (1.0 - night));   // calor no horizonte
	if (EYEDIR.y > 0.02) {
		vec2 at = EYEDIR.xz / (EYEDIR.y + 0.25);
		if (night > 0.01) {
			c += vec3(0.9, 0.95, 1.1) * star(at * 26.0) * night * smoothstep(0.04, 0.3, EYEDIR.y);
		}
		float streak = texture(brush, at * vec2(0.1, 0.16) + vec2(TIME * 0.0015, 0.0)).r * 0.6 + texture(brush, at * vec2(0.23, 0.4) + 0.3).g * 0.4;
		vec3 cloud = mix(mix(vec3(1.0), vec3(1.0, 0.78, 0.62), dusk), vec3(0.2, 0.26, 0.45), night);
		c = mix(c, cloud, smoothstep(0.52, 0.8, streak) * 0.5 * smoothstep(0.02, 0.2, EYEDIR.y));
	}
	if (LIGHT0_ENABLED) {
		float d = dot(EYEDIR, LIGHT0_DIRECTION);
		float shine = clamp(LIGHT0_ENERGY * 2.5, 0.0, 1.0);   // some quando a luz troca de lado
		if (moon) {
			c += vec3(0.35, 0.45, 0.75) * pow(max(d, 0.0), 60.0) * 0.35 * shine;
			float bite = smoothstep(0.9982, 0.9988, dot(EYEDIR, normalize(LIGHT0_DIRECTION + vec3(0.028, 0.02, 0.0))));
			c = mix(c, vec3(1.15, 1.15, 1.0), smoothstep(0.998, 0.9986, d) * (1.0 - bite * 0.88) * shine);
		} else {
			c += vec3(1.0, 0.82, 0.5) * (pow(max(d, 0.0), 24.0) * 0.28 + pow(max(d, 0.0), 220.0) * 0.5) * shine;
			c = mix(c, vec3(1.6, 1.45, 1.05), smoothstep(0.9975, 0.9985, d) * shine);
		}
	}
	COLOR = c;
}
