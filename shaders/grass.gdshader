shader_type spatial;
// Tapete de grama. Fica na fila transparente para não entrar na profundidade que o contorno lê: cada folha viraria um risco preto.
render_mode diffuse_toon, specular_disabled, cull_disabled, depth_draw_always, skip_vertex_transform;
#include "res://shaders/lawn.gdshaderinc"

uniform sampler2D turf : filter_linear, repeat_disable;   // onde o gramado de cima ainda não foi cavado
varying flat vec3 tone;
varying float tip;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	tip = UV.y;
	tone = lawn(root.xz, vec2(0.02), vec2(0.02));   // a mesma na folha toda
	vec2 at = (root.xz + 8.0) / 16.0;
	float keep = any(greaterThan(abs(root.xz), vec2(7.9))) ? 1.0 : step(0.8, texture(turf, (at * 32.0 + 0.5) / 33.0).r);
	float gust = texture(brush, root.xz * 0.02 + TIME * vec2(0.035, 0.02)).r - 0.4;
	float sway = (gust * 0.5 + 0.06 * sin(TIME * 2.6 + root.x * 1.7 + root.z)) * tip * tip;
	VERTEX *= keep;
	VERTEX = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(sway, -abs(sway) * 0.3, sway * 0.6) * 0.32 * keep;
	VERTEX = (VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;   // recebe luz como o chão
}

void fragment() {
	vec3 c = tone;
	ALBEDO = mix(c * 0.8, c * 1.25 + vec3(0.03, 0.04, 0.0), tip);
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ROUGHNESS = 0.45;
	ALPHA = 1.0;
}
