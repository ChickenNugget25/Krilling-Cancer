shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform float speed     = 0.2;
uniform float frequency = 8.0;

vec2 shift( vec2 p ) {                        
    float d = TIME*speed;
    vec2 f = frequency * (p + d);
    vec2 q = cos( vec2(                        
       cos(f.x-f.y)*cos(f.y),                       
       sin(f.x+f.y)*sin(f.y) ) );                   
    return q;                                  
}                                             

//void mainImage( out vec4 fragColor, in vec2 fragCoord ) {                                 
    //vec2 r = fragCoord.xy / iResolution.xy;                      
    //vec2 p = shift( r );             
    //vec2 q = shift(r + 1.0);                        
    //float amplitude = 2.0 / iResolution.x;   
    //vec2 s = r + amplitude * (p - q);
    //s.y = 1. - s.y; // flip Y axis for ShaderToy
    //fragColor = texture( iChannel0, s );
//}

void fragment() {
	// Called for every pixel the material is visible on.
	vec2 r = FRAGCOORD.xy * SCREEN_PIXEL_SIZE.xy;
	vec2 p = shift(r);
	vec2 q = shift(r + 1.0);
	float amplitude =  40.0 * SCREEN_PIXEL_SIZE.x;
	vec2 s = r + amplitude * (p - q);
	
	COLOR = texture(screen_texture, s); //* vec4(clamp(sin(TIME), 1., .6),clamp(cos(TIME), 1., .6),clamp(sin(TIME), 1., .6),1.0);
	
	// vec2 p = 2.
	
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
