// Cor do gramado: a mesma no chão e na raiz de cada folha, para o tapete não ter emenda.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap_anisotropic;

vec3 lawn(vec2 at) {
	float wide = texture(brush, at * 0.045).r;
	float fine = texture(brush, at * 0.31 + 0.4).r;
	vec3 c = mix(vec3(0.075, 0.27, 0.035), vec3(0.2, 0.46, 0.05), smoothstep(0.25, 0.75, wide * 0.7 + fine * 0.3));
	return mix(c, vec3(0.3, 0.45, 0.06), smoothstep(0.62, 0.85, wide) * 0.35);   // manchas de sol
}
