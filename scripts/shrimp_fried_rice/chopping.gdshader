shader_type canvas_item;

uniform float percent_total_cut = 0.0;
uniform float percent_cut_at = 0.5;
uniform float cut_amount = 0.02;

void fragment() {
	// Called for every pixel the material is visible on.
	
	// abs(UV.x - percent_cut_at) <= cut_amount -> Color.a = 0.0;
	
	// abs(UV.x - percent_cut_at) - cut_amount <= 0
	// -1 -> COLOR.a = 1
	//  1 -> COLOR.a = 0
	// sign(abs(UV.x - percent_cut_at) - cut_amount)
	
	// Color.a = min
	
	if (UV.y >= percent_total_cut) {
		
	}
	else if (abs(UV.x - percent_cut_at) <= cut_amount) {
		COLOR.a = 0.0;
	}
	
}
