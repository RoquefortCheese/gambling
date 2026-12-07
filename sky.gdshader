shader_type sky;

const vec3 grey = vec3(0.6);
uniform vec3 sundir;
uniform sampler2D clouds;

void sky() {
	COLOR.rgb = grey;

	//float angle = atan(EYEDIR.y, length(EYEDIR.xz));
	//if (angle > 0.) {
	//	vec2 point = tan(PI * 0.5 - angle) * normalize(EYEDIR.xz);
	//	COLOR.rgb = texture(clouds, point * 0.01 + vec2(0.5)).rgb;
	//}
	
	COLOR.rgb += (vec3(1) - COLOR.rgb) * 1. / (pow(length(EYEDIR - normalize(sundir)) * 0.5 * 24., 3.) + 1.);
	
}
