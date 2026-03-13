extends Sprite2D

@onready var bar = $"../Match"

@export var padding : float = 10.0
@export var x_offset : float = 100.0
@export var time_to : float = 1.5

@export var code : int = 7

signal hit

func restructure():
	
	var vis_count : int = 0
	
	for i in range(get_child_count()):
		
		var child : Sprite2D = get_child((get_child_count() - (i + 1)))
		
		if not(code & (1 << i)):
			child.visible = false
			continue
		
		child.position = Vector2.ZERO
		child.position.x = (x_offset / scale.x) + ((vis_count + 1) * padding) + (vis_count * child.texture.get_width())
		vis_count += 1

func _ready() -> void:
	
	restructure()
	
	var tween = create_tween()
	tween.tween_property(self, "global_position:y", bar.global_position.y, time_to)
	tween.tween_callback(hit.emit)
	tween.parallel().tween_property(self, "global_position:y", bar.global_position.y * 2.5, time_to)
	tween.tween_callback(queue_free)
