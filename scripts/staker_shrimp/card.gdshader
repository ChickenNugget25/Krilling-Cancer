shader_type canvas_item;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	COLOR.rgb = vec3(COLOR.r + COLOR.g + COLOR.b) * modulate.rgb;
}
