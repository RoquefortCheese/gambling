shader_type spatial;
render_mode unshaded, cull_disabled, world_vertex_coords;

float random(vec2 point) {
	return fract(sin(dot(point, vec2(12.9898,78.233))) * 43758.5453123);
}

void vertex() {
	VERTEX.y = sin(TIME * 3. + random(VERTEX.xz) * TAU) * 0.4 - 0.5;
}

void fragment() {
	ALBEDO = vec3(0, 0.75, 1);
	ALPHA = 0.5;
}
