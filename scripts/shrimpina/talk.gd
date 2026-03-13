extends AudioStreamPlayer

const talk_pitch_high = 1.2
const talk_pitch_low = 0.9

func _ready() -> void:
	pitch_scale = randf_range(talk_pitch_low, talk_pitch_high)
	finished.connect(queue_free)
	play()
