shader_type canvas_item;

uniform float percent = 0.0;
uniform vec3 color = vec3(0, 0, 0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	
	if ((1.0 - UV.y) >= percent) {
		COLOR = vec4(mix(COLOR.rgb, color, 0.8), COLOR.a);
	}
	
	
}
