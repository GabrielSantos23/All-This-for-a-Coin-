shader_type spatial;
render_mode diffuse_toon, specular_toon;
// Terreno: o material vem de uma grade 3D, com a divisa entre dois tipos recortada à mão, e cada um tem o seu desenho.
// A normal de cada face sai das derivadas, então a malha só leva posição.
// Sem vertex() de propósito: nesta placa, ler a matriz do objeto lá quebra o depth prepass.
#include "res://shaders/lawn.gdshaderinc"

uniform sampler3D kinds : filter_nearest, repeat_disable;
uniform sampler2D stones : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 base[15] : source_color;

// Desenho de cada tipo: rachadura, contraste entre lajes, seixos, camadas deitadas.
const vec4 LOOK[15] = {
	vec4(0.0, 0.05, 0.75, 0.42), vec4(0.12, 0.1, 0.2, 0.5), vec4(0.8, 0.35, 0.0, 0.1), vec4(0.8, 0.3, 0.0, 0.1), vec4(0.8, 0.3, 0.0, 0.1),
	vec4(0.8, 0.4, 0.0, 0.12), vec4(0.8, 0.4, 0.0, 0.1), vec4(0.8, 0.4, 0.0, 0.1), vec4(0.45, 0.25, 0.15, 0.3), vec4(0.0, 0.0, 0.0, 0.1),
	vec4(0.5, 0.25, 0.1, 0.25), vec4(0.3, 0.2, 0.0, 0.12), vec4(0.4, 0.25, 0.0, 0.1), vec4(0.25, 0.3, 0.0, 0.12), vec4(0.6, 0.3, 0.2, 0.1)
};
// Rocha onde o minério está engastado; -1 = não é minério.
const int HOST[15] = { -1, -1, -1, 2, 2, -1, 5, 5, -1, -1, 8, -1, 11, -1, 13 };

// Quase toda parede olha para um lado só: pular os lados sem peso poupa dois terços das leituras.
// textureGrad porque, dentro de um if, a placa não sabe escolher o mipmap.
vec4 paint(sampler2D t, vec3 p, vec3 dx, vec3 dy, vec3 w) {
	vec4 c = vec4(0.0);
	if (w.x > 0.0) {
		c += textureGrad(t, p.zy, dx.zy, dy.zy) * w.x;
	}
	if (w.y > 0.0) {
		c += textureGrad(t, p.xz, dx.xz, dy.xz) * w.y;
	}
	if (w.z > 0.0) {
		c += textureGrad(t, p.xy, dx.xy, dy.xy) * w.z;
	}
	return c;
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	n = dot(n, VIEW) < 0.0 ? -n : n;
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz;
	vec3 dx = dFdx(world);
	vec3 dy = dFdy(world);
	vec3 w = pow(abs(wn), vec3(5.0));
	w = max(w / (w.x + w.y + w.z) - 0.03, 0.0);
	w /= w.x + w.y + w.z;
	vec4 soft = paint(brush, world * 0.42, dx * 0.42, dy * 0.42, w);
	vec4 rock = paint(stones, world * 0.36, dx * 0.36, dy * 0.36, w);

	// Os pontos da grade ficam a cada 0,5 m; o ruído entorta a divisa.
	vec3 cell = vec3((world.x + 8.0) * 2.0, (world.z + 8.0) * 2.0, (0.75 - world.y) * 2.0) + (vec3(soft.r, rock.a, soft.r * 0.5 + rock.a * 0.5) - 0.5) * vec3(1.7, 0.9, 1.3);
	vec3 size = vec3(textureSize(kinds, 0));
	int kind = int(texture(kinds, (clamp(floor(cell + 0.5), vec3(0.0, 0.0, 2.0), size - 1.0) + 0.5) / size).r * 255.0 + 0.5);
	vec4 look = LOOK[kind];
	vec4 tint = base[kind];
	float ore = 1.0;
	if (HOST[kind] >= 0) {   // pepitas: parte das lajes é minério, o resto é a rocha em volta
		ore = step(0.36, rock.a) * smoothstep(0.35, 0.6, rock.b);
		tint = mix(vec4(base[HOST[kind]].rgb, 1.0), tint, ore);
	}

	vec3 col = tint.rgb * (1.0 + (rock.a - 0.5) * look.y);
	col *= 0.86 + 0.28 * soft.r;
	col *= 1.0 + (soft.g - 0.5) * look.w * 1.6;   // pinceladas deitadas, como camadas de terra
	if (look.z > 0.0) {   // seixos, só em alguns bolsões
		vec2 slant = vec2(0.07, 0.07);
		float pebble = smoothstep(0.3, 0.5, soft.b) * smoothstep(0.56, 0.7, textureGrad(brush, world.xz * 0.11 + world.y * 0.07, dx.xz * 0.11 + dx.y * slant, dy.xz * 0.11 + dy.y * slant).r) * look.z;
		col = mix(col, mix(col, vec3(0.42, 0.33, 0.28), 0.65) * (0.62 + 0.45 * soft.b), pebble);
	}
	float crack = (1.0 - smoothstep(0.05, 0.75, rock.b)) * look.x;
	col = mix(col, col * col * 0.6 + tint.rgb * 0.06, crack);
	vec2 bump = (rock.rg - 0.5) * look.x;
	float shine = 0.0;

	if (kind == 11 || kind == 12) {
		col *= 0.82;
	}
	if (kind == 9) {   // ladrilho: fiadas de tijolo com o canto gasto
		vec2 at = w.y > 0.5 ? world.xz : (w.x > w.z ? world.zy : world.xy);
		at = at * vec2(1.6, 3.2) + (soft.rg - 0.5) * 0.12;
		at.x += 0.5 * mod(floor(at.y), 2.0);
		vec2 edge = min(fract(at), 1.0 - fract(at)) / vec2(1.6, 3.2);
		float joint = smoothstep(0.008, 0.03, min(edge.x, edge.y));
		float each = fract(sin(dot(floor(at), vec2(12.9898, 78.233))) * 43758.5453);
		col = mix(col * 0.32, col * (0.78 + 0.4 * each), joint);
	} else if (kind == 11 || kind == 12) {   // gelo: veios brancos, brilho e borda clara
		col = mix(col, vec3(0.9, 0.98, 1.0), soft.a * 0.75 * (1.0 - ore * float(kind == 12)));
		shine = 0.6;
	} else if (kind == 13) {   // musgo: tufos claros sobre pedra úmida
		col = mix(col * 0.62, col * vec3(1.15, 1.3, 0.8), smoothstep(0.38, 0.62, soft.r * 0.6 + rock.a * 0.4));
	} else if (HOST[kind] >= 0) {
		shine = ore * 0.7;
	}

	// Grama: em cima e escorrendo pela beirada, com uma faixa de terra escura logo abaixo.
	float grass = 0.0;
	if (world.y > -1.2) {
		float ragged = soft.r * 0.6 + soft.b * 0.25;
		grass = max(smoothstep(-0.16, -0.08, world.y) * smoothstep(0.7, 0.9, wn.y), smoothstep(-0.02, 0.0, world.y + 0.04 + 0.42 * ragged * ragged) * step(wn.y, 0.9));
		float humus = smoothstep(-0.75, -0.3, world.y + (ragged - 0.4) * 0.5) * (1.0 - grass);
		col = mix(col, col * vec3(0.5, 0.44, 0.42), humus);
		if (grass > 0.0) {
			col = mix(col, lawn(world.xz, dx.xz, dy.xz), grass);
		}
	}

	NORMAL = n;
	if (grass < 0.5) {
		vec3 lift = vec3(0.0, bump.y, bump.x) * w.x + vec3(bump.x, 0.0, bump.y) * w.y + vec3(bump.x, bump.y, 0.0) * w.z;
		NORMAL = normalize(n + (VIEW_MATRIX * vec4(lift, 0.0)).xyz * 1.3 * (1.0 - smoothstep(8.0, 22.0, -VERTEX.z)));
	}
	ALBEDO = col;
	EMISSION = tint.rgb * (1.0 - tint.a) * 2.6 * (1.0 - grass) * ore * (0.55 + 0.6 * soft.r);
	SPECULAR = shine * (1.0 - grass);
	ROUGHNESS = 0.45;   // no modo toon, a largura da passagem entre luz e sombra
}
