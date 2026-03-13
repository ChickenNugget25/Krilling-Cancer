shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

vec3 hsv2rgb(vec3 c)
{
    return mix(vec3(1.),clamp((abs(fract(c.x+vec3(3,2,1)/3.)*6.-3.)-1.),0.,1.),c.y)*c.z;
}

vec3 hue2rgb(float normalizedHueAngle)
{
    return clamp(abs(fract(vec3(normalizedHueAngle)+vec3(3,2,1)/3.)*6.-3.)-1., 0., 1.);
}



void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
	//vec2 k = 2.*FRAGCOORD.xy*SCREEN_PIXEL_SIZE.xy - 1.;
	//float d = atan(k.y,k.x) + TIME;
	//float N = 2.+cos(TIME);
	//d -= TIME;
	//d *= N/PI;
	//
	//vec3 c = hsv2rgb(vec3(d,1.0,1.0));
	//vec3 m = vec3(c.r,c.g,c.b);
	vec3 c = hsv2rgb(vec3(UV.x + TIME + (UV.y * 0.4), 1.0, 1.0));

	COLOR = vec4(c * 0.3, 1.0) + texture(screen_texture, UV);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
