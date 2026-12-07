shader_type canvas_item;
uniform bool underwater;

void fragment() {
	COLOR.rgba = vec4(0);
	if (underwater) {
		COLOR.rgba = vec4(0, 0.75, 1, 0.5);
	}
}
