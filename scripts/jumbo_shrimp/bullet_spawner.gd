extends Node2D

@export var delay : float = 0
@export var is_disabled : bool = false

var last_was_negative : bool = false
var elapsed_time : float = 0

var bullet_scene = preload("res://objects/jumbo_shrimp/bullet.tscn")

signal wave_done

func start():
	elapsed_time = -delay

func _ready() -> void:
	start()

func spawn():
	var bullet = bullet_scene.instantiate()
	add_child(bullet)
	wave_done.emit()
	is_disabled = true

func _process(delta: float) -> void:
	
	if is_disabled:
		return
	
	elapsed_time += delta
	
	if elapsed_time < 0:
		return
	
	if sin(elapsed_time) > 0 and last_was_negative:
		last_was_negative = false
		spawn()
		
	elif sin(elapsed_time) < 0 and not last_was_negative:
		last_was_negative = true
		spawn()
