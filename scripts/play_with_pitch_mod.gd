extends AudioStreamPlayer

@export var pitch_high : float = 1.2
@export var pitch_low : float = 0.9
@export var start_at : float = -1

func play(_m : float = 0.0):
	pitch_scale = randf_range(pitch_low, pitch_high)
	
	if start_at == -1:
		super(_m)
	else:
		super(start_at)
