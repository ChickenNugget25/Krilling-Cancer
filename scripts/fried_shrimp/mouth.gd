extends AnimatedSprite2D

@onready var scene_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var scene_height = ProjectSettings.get_setting("display/window/size/viewport_height")

@export var speed = 200 # pixels / second

var interaction : Area2D

signal ate
signal didnt_eat

var is_dead : bool = false

func _ready() -> void:
	position = Vector2(randf_range(0.1,0.9) * scene_width, -(sprite_frames.get_frame_texture(animation, frame).get_height()))

func _process(delta: float) -> void:
	
	if is_dead:
		return
	
	position.y += speed * delta
	
	if position.y >= scene_height + sprite_frames.get_frame_texture(animation, frame).get_height():
		queue_free()
		didnt_eat.emit()

func _entered(area: Area2D) -> void:
	
	if is_dead:
		return
	
	if not area.get_parent().has_signal("landed"):
		return
	
	interaction = area
	interaction.landed.connect(_landed.bind(interaction))

func _exited(area: Area2D) -> void:
	
	if is_dead:
		return
	
	if not interaction == area:
		return
	
	print(interaction.landed.is_connected(_landed))
	print(interaction.landed.is_connected(_landed.bind(interaction)))
	
	interaction.landed.disconnect(_landed)
	interaction = null

func _landed(area2D : Area2D):
	play("eat")
	await animation_finished
	ate.emit()
	is_dead = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0, 0.5)
	tween.tween_callback(queue_free)
