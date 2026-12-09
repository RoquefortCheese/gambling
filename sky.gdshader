shader_type sky;

const vec3 grey = vec3(0.6);
const vec3 skycol = vec3(0, 0.25, 1);
const vec3 horicol = vec3(0.75, 0.875, 1);
uniform vec3 sundir;

void sky() {
	COLOR.rgb = horicol;
	COLOR.rgb += (skycol - COLOR.rgb) * pow(max(0, EYEDIR.y), 1.);
	COLOR.rgb += (vec3(1) - COLOR.rgb) * 1. / (pow(length(EYEDIR - normalize(sundir)) * 0.5 * 24., 3.) + 1.);
	
}
