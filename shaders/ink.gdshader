shader_type spatial;
// Contorno de tinta: escurece onde a profundidade dá um salto. Um quadro na frente da câmera.
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 ink : source_color = vec3(0.13, 0.07, 0.06);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float far(ivec2 at, ivec2 size, mat4 inv) {
	at = clamp(at, ivec2(0), size - 1);
	vec4 p = inv * vec4((vec2(at) + 0.5) / vec2(size) * 2.0 - 1.0, texelFetch(depth_tex, at, 0).r, 1.0);
	return -p.z / p.w;
}

void fragment() {
	// Passos em pixels inteiros: frações leriam o pixel vizinho e riscariam a tela.
	ivec2 size = textureSize(depth_tex, 0);
	ivec2 here = ivec2(FRAGCOORD.xy);
	float c = far(here, size, INV_PROJECTION_MATRIX);
	int wide = max(int(round(mix(2.0, 1.0, smoothstep(4.0, 14.0, c)) * float(size.y) / 1080.0)), 1);
	float edge = 0.0;
	for (int i = 0; i < 4; i++) {
		ivec2 o = (i == 0 ? ivec2(1, 0) : i == 1 ? ivec2(0, 1) : i == 2 ? ivec2(1, 1) : ivec2(1, -1)) * wide;
		// Segunda diferença do inverso: vale zero em qualquer plano, por mais inclinado que seja.
		float a = 1.0 / far(here + o, size, INV_PROJECTION_MATRIX);
		float b = 1.0 / far(here - o, size, INV_PROJECTION_MATRIX);
		edge = max(edge, abs(a + b - 2.0 / c) * c);
	}
	ALBEDO = ink;
	ALPHA = smoothstep(0.02, 0.07, edge) * 0.92 * (1.0 - smoothstep(8.0, 32.0, c) * 0.7) * (1.0 - smoothstep(60.0, 90.0, c));
}
