// Material de "mapa cinza": cor base com uma grade em coordenadas do mundo.
// A grade ajuda a perceber escala e velocidade enquanto não há arte final.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec3 base_color : source_color = vec3(0.5, 0.5, 0.5);
uniform vec3 line_color : source_color = vec3(0.35, 0.35, 0.35);
uniform float cell_size = 2.0;
uniform float major_every = 5.0;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Escolhe o plano de projeção da grade pela direção da superfície.
vec2 plane_coords(vec3 p, vec3 n) {
	vec3 a = abs(n);
	if (a.y >= a.x && a.y >= a.z) {
		return p.xz;
	}
	if (a.x >= a.z) {
		return p.zy;
	}
	return p.xy;
}

// 1.0 sobre a linha da grade, 0.0 fora dela (com suavização de borda).
float grid_line(vec2 coord, vec2 width) {
	vec2 dist = abs(fract(coord - 0.5) - 0.5) / max(width, vec2(0.0001));
	return 1.0 - clamp(min(dist.x, dist.y), 0.0, 1.0);
}

void fragment() {
	vec2 uv = plane_coords(world_pos, normalize(world_normal));
	vec2 minor_coord = uv / cell_size;
	vec2 major_coord = uv / (cell_size * major_every);
	float minor = grid_line(minor_coord, fwidth(minor_coord));
	float major = grid_line(major_coord, fwidth(major_coord));
	vec3 color = mix(base_color, line_color, minor * 0.6);
	color = mix(color, line_color * 0.75, major);
	ALBEDO = color;
	ROUGHNESS = 0.95;
}
