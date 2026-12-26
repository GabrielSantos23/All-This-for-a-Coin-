shader_type spatial;
render_mode diffuse_toon, specular_disabled;
// Terreno low-poly: a normal de cada face sai das derivadas, então a malha só leva posição e cor.
// Sem vertex() de propósito: nesta placa, ler a matriz do objeto lá quebra o depth prepass.

float hash(vec3 p) {
	p = fract(p * 0.3183 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(n, VIEW) < 0.0 ? -n : n;
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	float grain = hash(floor(world * 22.0));
	vec3 col = pow(COLOR.rgb, vec3(2.2)) * (0.96 + 0.08 * grain);
	float grass = smoothstep(-0.16, -0.08, world.y) * smoothstep(0.75, 0.95, up);
	vec3 green = mix(vec3(0.115, 0.33, 0.045), vec3(0.17, 0.43, 0.06), step(0.5, hash(floor(world * 1.5))) * 0.35 + grain * 0.3);
	ALBEDO = mix(col, green, grass);
	EMISSION = col * (1.0 - COLOR.a) * 2.0;
	ROUGHNESS = 0.45;   // no modo toon, a largura da passagem entre luz e sombra
}
