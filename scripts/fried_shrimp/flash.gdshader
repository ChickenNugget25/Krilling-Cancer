shader_type canvas_item;

uniform float white_percent = 0.0;

void fragment() {
	// Called for every pixel the material is visible on.
	COLOR = mix(texture(TEXTURE, UV), vec4(1.0, 1.0, 1.0, 0.0), white_percent);
}
