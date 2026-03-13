extends Sprite2D

@onready var width : float = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var height : float= ProjectSettings.get_setting("display/window/size/viewport_height")

func _ready() -> void:
	show()
	position = Vector2(width, height) / 2.0
	scale = Vector2(width / float(texture.get_width()), height / float(texture.get_height()))
