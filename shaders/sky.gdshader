shader_type sky;
// Céu de desenho: três faixas de azul, clarão em volta do sol e nuvens finas pinceladas.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;

void sky() {
	float up = max(EYEDIR.y, 0.0);
	vec3 c = mix(vec3(0.62, 0.86, 0.98), vec3(0.2, 0.55, 0.93), smoothstep(0.0, 0.28, up));
	c = mix(c, vec3(0.055, 0.27, 0.74), smoothstep(0.22, 0.85, up));
	c = mix(c, vec3(1.0, 0.93, 0.78), 0.55 * exp(-up * 14.0));   // calor no horizonte
	if (EYEDIR.y > 0.02) {
		vec2 at = EYEDIR.xz / (EYEDIR.y + 0.25);
		float streak = texture(brush, at * vec2(0.1, 0.16) + vec2(TIME * 0.0015, 0.0)).r * 0.6 + texture(brush, at * vec2(0.23, 0.4) + 0.3).g * 0.4;
		c = mix(c, vec3(1.0), smoothstep(0.52, 0.8, streak) * 0.5 * smoothstep(0.02, 0.2, EYEDIR.y));
	}
	if (LIGHT0_ENABLED) {
		float d = dot(EYEDIR, LIGHT0_DIRECTION);
		c += vec3(1.0, 0.82, 0.5) * (pow(max(d, 0.0), 24.0) * 0.28 + pow(max(d, 0.0), 220.0) * 0.5);
		c = mix(c, vec3(1.6, 1.45, 1.05), smoothstep(0.9975, 0.9985, d));
	}
	COLOR = c;
}
