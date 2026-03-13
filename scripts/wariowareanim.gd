extends Node2D

@export var switches_ps : float = 2
@export var angle = 20

var iter : float = 0
var left : bool = false

func _process(delta: float) -> void:
	
	iter += delta
	
	if iter > (1.0 / switches_ps):
		iter = 0
		left = not left
		
		if left:
			rotation = deg_to_rad(angle)
		else:
			rotation = deg_to_rad(-angle)
