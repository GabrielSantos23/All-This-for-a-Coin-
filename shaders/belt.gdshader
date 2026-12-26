shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;
// Borracha da esteira: listras que andam pela distância percorrida (UV.y), inclusive nas curvas.
uniform float speed = 5.0;

void fragment() {
	float bar = step(0.78, fract((UV.y - TIME * speed) * 1.6));
	ALBEDO = mix(vec3(0.03, 0.024, 0.045), vec3(0.09, 0.08, 0.13), bar);
	ROUGHNESS = 0.3;
}
