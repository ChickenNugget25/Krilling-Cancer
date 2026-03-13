extends Sprite2D

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")

@onready var weird_parent = $".."
@onready var progressbar = $"../../../CanvasLayer/ColorRect/MarginContainer/ProgressBar"
@onready var timer = $Timer

@export var speed = 400
@export var health = 5

var timer_tween

func _process(delta: float) -> void:
	
	var vsp = Input.get_axis("forward", "backward")
	var hsp = Input.get_axis("left", "right")
	
	position += Vector2(hsp, vsp) * speed * delta
	
	var half_width = (texture.get_width() * scale.x) / 2.0
	var half_height = (texture.get_height() * scale.y) / 2.0
	
	position.x = clampf(position.x, half_width, screen_width - half_width)
	position.y = clampf(position.y, half_height, screen_height - half_height)
	
	# 
	
	#if timer_tween and timer_tween.is_running():
		#return
	#
	#timer_tween = create_tween()
	#timer_tween.tween_property(progressbar, "value", 1 - (timer.time_left / timer.wait_time), 1)
	progressbar.value = 1 - (timer.time_left / timer.wait_time)

func _collision(collider):
	health -= 1
	
	if  not(collider is AnimatedSprite2D):
		collider.queue_free()

	if health <= 0:
		Autoload._take_damage(true, cos, weird_parent)
		return
	
	Autoload._take_damage(false, cos, weird_parent)

func _timeout() -> void:
	Autoload.minigame_finished()
