shader_type spatial;
render_mode cull_disabled, unshaded;

const vec2 px = vec2(16, 8);
const vec3 blue = vec3(0, 0, 0.5);
const vec3 gold = vec3(1, 0.75, 0);

float random (vec2 point) {
	return fract(sin(dot(point, vec2(12.9898,78.233))) * 43758.5453123);
}

void vertex() {
	VERTEX.z += sin(UV.x * 6. + TIME * 1.2) * sqrt(UV.x) * 0.2;
}

void fragment() {
	vec2 tile = floor(UV * px);
	float rimdist = min(min(tile.x, tile.y), min(px.x - tile.x - 1., px.y - tile.y - 1.));
	bool rim = rimdist == 1.;
	ALBEDO = rim ? gold : blue;
	float glinttime = TIME * 3. + random(tile);
	float glinterp = mod(glinttime, 1.);
	float glint = random(tile * 100. + vec2(floor(glinttime)));
	glint += (random(tile * 100. + vec2(floor(glinttime) + 1.)) - glint) * glinterp;
	ALBEDO *= 0.9 + glint * (rim ? 0.4 : 0.2);
}
