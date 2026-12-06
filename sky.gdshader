shader_type sky;

const vec3 grey = vec3(0.6);
uniform vec3 sundir = vec3(0.5);

void sky() {
	COLOR.rgb = grey;
	COLOR.rgb += (vec3(1) - COLOR.rgb) * 1. / (pow(length(EYEDIR - normalize(sundir)) * 0.5 * 24., 3.) + 1.);
}
