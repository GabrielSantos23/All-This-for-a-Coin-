shader_type spatial;
render_mode diffuse_toon, specular_disabled;
// Borracha da esteira: listras que andam no sentido de z do módulo.
varying float along;

void vertex() {
	along = VERTEX.z;
}

void fragment() {
	float bar = step(0.78, fract((along - TIME * 1.4) * 2.0));
	ALBEDO = mix(vec3(0.03, 0.024, 0.045), vec3(0.09, 0.08, 0.13), bar);
	ROUGHNESS = 0.3;
}
