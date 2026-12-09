shader_type canvas_item;
uniform bool underwater;
uniform vec3 point;

void fragment() {
	COLOR.rgba = vec4(0);
	if (underwater) {
		vec3 waterpoint = point / 100.;
		float ph = ((sin(waterpoint.x) + sin(waterpoint.y)) * 0.5 + 1.) * 0.5;
		COLOR = vec4(0, ph, 1, 0.5);
	}
}
