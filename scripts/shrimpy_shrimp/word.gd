extends Sprite2D

@onready var end : Node2D = $"../end"
@onready var label : Label = $Label
var answer : String

@onready var room_width = ProjectSettings.get_setting("display/window/size/viewport_width")

signal attacked

func _ready() -> void:
	
	position.x = randi_range(label.size.x * 2, room_width - (label.size.x * 2))
	
	var tween = create_tween()
	
	var mid_y = lerp(position.y, end.position.y, randf_range(0.25, 0.75))
	var mid_x = -1
	
	while (mid_x < label.size.x * 2 or mid_x > room_width - (label.size.x * 2)):
		mid_x = position.x + (randi_range(10, 80) * (1 if randi_range(0, 1) else -1))
	
	var mid_pos = Vector2(mid_x, mid_y)
	
	tween.tween_property(self, "position", mid_pos, 4)
	tween.tween_interval(3)
	tween.tween_property(self, "position", end.position, 4)
	tween.tween_callback(attacked.emit)
	tween.tween_callback(queue_free)
