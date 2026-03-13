extends Sprite2D

@export var speed : float = 5

@onready var scren_height = ProjectSettings.get_setting("display/window/size/viewport_height")

func _process(delta: float) -> void:
	position.y += speed
	
	if position.y > scren_height + texture.get_height():
		queue_free()
