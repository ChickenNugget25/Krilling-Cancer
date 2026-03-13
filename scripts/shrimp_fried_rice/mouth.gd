extends AnimatedSprite2D

@onready var scene_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var scene_height = ProjectSettings.get_setting("display/window/size/viewport_height")

@export var speed = 200 # pixels / second

@onready var happy = $AudioStreamPlayer

var interaction

var ated : bool = false

signal ate
signal didnt_eat

var is_dead : bool = false

func _ready() -> void:
	
	position = Vector2(randf_range(0.1,0.9) * scene_width, -(sprite_frames.get_frame_texture(animation, frame).get_height()))

func _process(delta: float) -> void:
	
	if is_dead:
		return
	
	position.y += speed * delta
	
	if global_position.y >= scene_height + (sprite_frames.get_frame_texture(animation, frame).get_height() * scale.y * 0.5):
		didnt_eat.emit()
		queue_free()

func _entered(area: Area2D) -> void:
	
	if is_dead:
		return
	
	if not area.get_parent().has_signal("landed"):
		return
	
	interaction = area.get_parent()
	
	if not interaction.landed.is_connected(_landed.bind(interaction)):
		interaction.landed.connect(_landed.bind(interaction))

func _exited(area: Area2D) -> void:
	
	if is_dead:
		return
	
	if not interaction == area.get_parent():
		return
	
	interaction.landed.disconnect(_landed)
	interaction = null

func _landed(shrimp):
	
	if is_dead:
		return
	
	play("eat")
	# await animation_finished
	happy.play()
	ate.emit()
	is_dead = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0, 0.5)
	tween.tween_callback(shrimp.queue_free)

func _on_playback_finished():
	queue_free()
