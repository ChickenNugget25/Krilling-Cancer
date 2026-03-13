extends Sprite2D

@export var gravity : float = 0.1
@export var throw_force_high : float = 15
@export var throw_force_low : float = 10

@export var max_x_deviance : float = 200.0
@export var base_tiny = 0.1

@export var speed_max : float = 200
@export var speed_min : float = 0

const high_pitch = 1.2
const low_pitch = 0.9

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")

@onready var sound = $AudioStreamPlayer

var z = 0
var zsp = 0
var is_doing : bool = true

var velocity : Vector2 = Vector2.ZERO

signal landed

func _ready() -> void:
	scale = Vector2.ONE * base_tiny
	zsp = throw_force_high
	
	velocity = Vector2(randf_range(speed_min, speed_max), randf_range(speed_min, speed_max)) * Vector2(-1 if randi_range(0, 1) else 1, 1)

func _process(delta: float) -> void:
	
	if not is_doing:
		return
	
	position += velocity * delta
	
	var half_width = texture.get_width() / 2.0
	var half_height = texture.get_height() / 2.0
	
	position.x = max(position.x, half_width)
	position.x = min(position.x, screen_width - half_width)
	position.y = max(position.y, half_height)
	position.y = min(position.y, screen_height - half_height)
	
	z += zsp * delta
	zsp -= gravity
	
	scale = Vector2.ONE * base_tiny * (z / 2)
	
	if scale.x < base_tiny:
		scale = Vector2.ONE * base_tiny
	
	if z <= 0:
		
		sound.pitch_scale = randf_range(low_pitch, high_pitch)
		sound.play()
		
		scale = Vector2.ONE * base_tiny
		is_doing = false
		landed.emit()
		velocity = Vector2.ZERO

func _sound_done():
	queue_free()
