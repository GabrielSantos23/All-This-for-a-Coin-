// Cor do gramado: a mesma no chão e na raiz de cada folha, para o tapete não ter emenda.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap_anisotropic;

vec3 lawn(vec2 at, vec2 dx, vec2 dy) {
	float wide = textureGrad(brush, at * 0.045, dx * 0.045, dy * 0.045).r;
	float fine = textureGrad(brush, at * 0.31 + 0.4, dx * 0.31, dy * 0.31).r;
	vec3 c = mix(vec3(0.09, 0.22, 0.055), vec3(0.2, 0.36, 0.09), smoothstep(0.25, 0.75, wide * 0.7 + fine * 0.3));
	return mix(c, vec3(0.29, 0.37, 0.11), smoothstep(0.62, 0.85, wide) * 0.35);   // manchas de sol
}
