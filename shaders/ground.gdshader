shader_type spatial;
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
	vec3 col = pow(COLOR.rgb, vec3(2.2)) * (0.9 + 0.2 * grain);
	float grass = smoothstep(-0.16, -0.08, world.y) * smoothstep(0.75, 0.95, up);
	vec3 green = mix(vec3(0.09, 0.2, 0.035), vec3(0.13, 0.26, 0.05), grain);
	ALBEDO = mix(col, green, grass);
	EMISSION = col * (1.0 - COLOR.a) * 2.0;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
