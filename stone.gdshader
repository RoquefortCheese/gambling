shader_type spatial;
const float seed = 1000.;
render_mode unshaded;

const int chunksize = 4;
varying vec3 normal;

float random(vec3 point) {  // stolen and modified, but mostly stolen
	point = vec3(dot(point, vec3(127.1,311.7, 74.7)),
			dot(point, vec3(269.5,183.3,246.1)),
			dot(point ,vec3(113.5,271.9,124.6)));
	vec3 fr = fract(sin(point) * 43758.5453123);
	return fract(fr.x + fr.y + fr.z);
}

void vertex() {
	normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 point = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	int closeaxis = -1;
	float mindist = 1.;
	for (int axis = 0; axis < 3; axis++) {
		float dist = -abs(fract(point[axis]) - 0.5);
		if (dist < mindist) {
			mindist = dist;
			closeaxis = axis;
		}
	}
	point[closeaxis] = round(point[closeaxis]);
	point = floor(point * 64.) / 64.;
	ALBEDO = vec3(0.9 + random(point * 0.01) * 0.1);
	ALBEDO *= 0.75 + dot(normal, normalize(vec3(4, 6, 3))) * 0.25;
}
