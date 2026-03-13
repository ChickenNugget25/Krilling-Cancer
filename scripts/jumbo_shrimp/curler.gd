extends AnimatedSprite2D

@export var speed = 90

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")

var tween

func _input(event: InputEvent) -> void:
	
	var position_to_x
	
	if event.is_action_pressed("curl_left"):
		position_to_x = position.x - speed
	elif event.is_action_pressed("curl_right"):
		position_to_x = position.x + speed
	else:
		return
	
	var half_width = sprite_frames.get_frame_texture(animation, frame).get_width() / 2.0
	
	position_to_x = max(position_to_x, half_width)
	position_to_x = min(position_to_x, screen_width - half_width)
	
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(self, "position:x", position_to_x, 0.05)
