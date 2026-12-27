shader_type spatial;
// Água da enchente: cor chapada com riscos claros que se mexem, como no desenho.
render_mode unshaded, cull_disabled, shadows_disabled;

void fragment() {
	vec2 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;
	p += vec2(sin(p.y * 1.7 + TIME * 0.9), cos(p.x * 1.5 + TIME * 0.7)) * 0.35;
	float wave = sin(p.x * 2.3 + TIME * 0.6) * sin(p.y * 2.9 - TIME * 0.5);
	float line = smoothstep(0.05, 0.02, abs(wave - 0.35));
	ALBEDO = pow(mix(vec3(0.16, 0.52, 0.72), vec3(0.75, 0.95, 1.0), line), vec3(2.2));
	ALPHA = mix(0.72, 0.95, line);
}
