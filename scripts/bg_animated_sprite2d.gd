extends AnimatedSprite2D

@onready var width : float = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var height : float= ProjectSettings.get_setting("display/window/size/viewport_height")

func _ready() -> void:
	show()
	position = Vector2(width, height) / 2.0
	scale = Vector2(width / float(sprite_frames.get_frame_texture(animation, frame).get_width()), height / float(sprite_frames.get_frame_texture(animation, frame).get_height()))
