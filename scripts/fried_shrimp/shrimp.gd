extends Sprite2D

@onready var timer : Timer = $Timer
@export var base_tiny = 0.1

const angular_speed = PI / 32.0
const zsp = 1200 # units / second
var z : float = 1000

var is_doing : bool = true

signal landed

func _ready() -> void:
	rotation = randf_range(0, 2 * PI)

func _process(delta: float) -> void:

	if not is_doing:
		return

	rotation += angular_speed
	
	z -= zsp * delta

	scale = Vector2.ONE * base_tiny * (z / 200)
	
	if scale.x < base_tiny:
		scale = Vector2.ONE * base_tiny
	
	if z <= 0:
		scale = Vector2.ONE * base_tiny
		is_doing = false
		landed.emit()
		timer.start()

func _timeout():
	queue_free()
