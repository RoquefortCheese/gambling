shader_type spatial;
uniform float brightness;
const float seed = 1000.;

float random(vec3 point) {  // stolen and modified, but mostly stolen
	point = vec3(dot(point, vec3(127.1,311.7, 74.7)),
			dot(point, vec3(269.5,183.3,246.1)),
			dot(point ,vec3(113.5,271.9,124.6)));
	vec3 fr = fract(sin(point) * 43758.5453123);
	return fract(fr.x + fr.y + fr.z);
}

void fragment() {
	vec3 point = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	point = round(point) * 0.01;
	float dice = random(point);
	ALBEDO = vec3(0.5 + random(point) * 0.1);
}
