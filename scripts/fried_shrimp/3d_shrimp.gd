extends AnimatedSprite2D

const BULLET_SPEED = 500.0

@export var speed : float = 200.0# pixels / second
@export var samples_per_second : float = 0.5

@onready var player = $"../Player"
@onready var shootsfx : AudioStreamPlayer = $shootsfx

var player_positions : Array[Vector2] = []

var elapsed_time : float = 0

var next_position : Vector2

var velocity : Vector2 = Vector2.ZERO

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")

@onready var bullet_scene = preload("res://objects/fried_shrimp/bullet.tscn")

func _ready() -> void:
	play("default")

func _process(delta: float) -> void:
	
	elapsed_time += delta
	
	if elapsed_time > (1.0 / samples_per_second):
		elapsed_time = 0
		
		player_positions.append(player.position)
		velocity = position.direction_to(player.position) * speed
	
	position += velocity * delta
	
	var half_width = (sprite_frames.get_frame_texture(animation, frame).get_width() * scale.x) / 2.0
	var half_height = (sprite_frames.get_frame_texture(animation, frame).get_height() * scale.y) / 2.0
	
	position.x = clampf(position.x, half_width, screen_width - half_width)
	position.y = clampf(position.y, half_height, screen_height - half_height)

func _attack() -> void:
	if randi_range(0, 1):
		# shoot in a circle
		
		var angle = randf_range(0, TAU)
		var n = randi_range(5, 10)
		
		for i in range(n):
			angle = fmod(angle + (TAU / n), TAU)
			
			var bullet = bullet_scene.instantiate()
			
			add_child(bullet)
			
			bullet.rotation_degrees += rad_to_deg(angle)
			shootsfx.play()
			
			bullet.velocity = Vector2.from_angle(angle) * BULLET_SPEED
	
	else:
		# shoot a beam at the player

		# var direction = position.direction_to(player.position)

		for i in range(randi_range(5, 8)):
			var bullet = bullet_scene.instantiate()

			await get_tree().create_timer(randf_range(0.1, 0.3)).timeout

			add_child(bullet)
			
			bullet.velocity = position.direction_to(player.position) * BULLET_SPEED
			shootsfx.play()
			
			#print(rad_to_deg(position.angle_to(player.position)))
			#print(rad_to_deg(player.position.angle_to(position)))
			
			bullet.rotation_degrees += rad_to_deg(position.angle_to_point(player.position))
			# bullet.rotation_degrees += rad_to_deg(player.position.angle_to(position))

func _set_white_percent(x):
	material.set_shader_parameter("white_percent", x)

func _timeout() -> void:
	var tween = create_tween()
	tween.tween_method(_set_white_percent, 0.0, 1.0, 0.25)
	tween.tween_method(_set_white_percent, 1.0, 0.0, 0.25)
	tween.tween_callback(_attack)
