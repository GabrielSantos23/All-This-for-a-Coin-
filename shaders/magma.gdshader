shader_type spatial;
render_mode unshaded, cull_disabled;
// Magma de desenho: placas escuras boiando em dois tons de laranja, sem degradê.

vec2 hash(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

void fragment() {
	vec2 p = (UV - 0.5) * 11.0;
	p += 0.25 * vec2(sin(TIME * 0.5 + p.y * 1.7), cos(TIME * 0.4 + p.x * 1.3));
	vec2 cell = floor(p);
	float near = 9.0;
	float next = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 h = hash(cell + o);
			float d = distance(p, cell + o + 0.5 + 0.38 * sin(TIME * 0.35 + 6.28 * h));
			next = d < near ? near : min(next, d);
			near = min(near, d);
		}
	}
	float gap = next - near;
	vec3 color = mix(vec3(1.0, 0.72, 0.12), vec3(1.0, 0.3, 0.03), step(0.08, gap));
	ALBEDO = mix(color, vec3(0.42, 0.045, 0.02), step(0.24, gap));
}
