extends Node2D

@onready var mouth_scene = preload("res://objects/fried_shrimp/mouth.tscn")
@onready var shrimp_shot_scene = preload("res://objects/fried_shrimp/shrimp.tscn")

@onready var weird_shader_parent = $CanvasLayer4/Node2D/everything_parent

@onready var shrimp_gun : AnimatedSprite2D = $CanvasLayer4/Node2D/shrimp_gun
@onready var shrimp_gun_sfx : AudioStreamPlayer = $CanvasLayer4/Node2D/shrimp_gun/AudioStreamPlayer
@export var shrimp_gun_speed : float = 1500 # effectively pixels / second
@export var max_deviance : float = 50

@export var things_needed : int = 20
@export var health : int = 5

var tween : Tween

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	_on_timer_timeout()

func create_shrimp(position : Vector2):
	var shrimp = shrimp_shot_scene.instantiate()
	shrimp.position = position
	weird_shader_parent.add_child(shrimp)
	
	var tween = create_tween()
	tween.tween_property(shrimp_gun, "position", shrimp_gun.position + Vector2(randf(), randf()) * max_deviance, 0.1)
	tween.tween_property(shrimp_gun, "position", shrimp_gun.position, 0.1)
	tween.tween_callback(shrimp_gun.play.bind("idle"))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		
		if tween and tween.is_running():
			tween.kill()
		
		tween = create_tween()
		tween.tween_property(shrimp_gun, "position", event.position, shrimp_gun.position.distance_to(event.position) / shrimp_gun_speed)
		tween.tween_callback(shrimp_gun.play.bind("shoot"))
		tween.parallel().tween_callback(shrimp_gun_sfx.play)
		tween.tween_callback(create_shrimp.bind(event.position))

func _ate():
	
	things_needed -= 1
	
	if things_needed <= 0:
		Autoload.minigame_finished()

func _didnt_eat():
	health -= 1
	
	if health < 0:
		Autoload._take_damage(true, cos, weird_shader_parent)
		return
	
	Autoload._take_damage(false, cos, weird_shader_parent)

func _on_timer_timeout() -> void:
	var mouth = mouth_scene.instantiate()
	
	weird_shader_parent.add_child(mouth)
	
	mouth.ate.connect(_ate)
	mouth.didnt_eat.connect(_didnt_eat)
