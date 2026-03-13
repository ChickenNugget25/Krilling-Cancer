extends Sprite2D

var velocity : Vector2

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")

func _process(delta: float) -> void:
	position += velocity * delta
	
	if position.length() > screen_width:
		queue_free()
