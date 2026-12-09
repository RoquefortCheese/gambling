shader_type spatial;
render_mode unshaded, cull_disabled, world_vertex_coords;

float random(vec2 point) {
	return fract(sin(dot(point, vec2(12.9898,78.233))) * 43758.5453123);
}

void vertex() {
	VERTEX.y = sin(TIME * 3. + random(VERTEX.xz) * TAU) * 0.4 - 0.5;
}

void fragment() {
	vec3 point = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec3 waterpoint = point / 100.;
	float ph = ((sin(waterpoint.x) + sin(waterpoint.y)) * 0.5 + 1.) * 0.5;
	ALBEDO = vec3(0, ph, 1);
	ALPHA = 0.5;
}
