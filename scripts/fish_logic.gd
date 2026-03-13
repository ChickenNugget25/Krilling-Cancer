extends Node2D

@onready var settings = $CanvasLayer/MarginContainer

var can_fish : bool = true

# 8 = 1/8 %
const time = 0.08
@export var MAX_SHRIMP_TRIES = 8
@onready var rod = $rod
@onready var shrimp = $Sprite2D

const MAX_DEVIANCE = 45.0

func fished() -> void:
	
	var shrimp_index = randi_range(0, len(Autoload.shrimp_found) - 1)
	
	var tries = MAX_SHRIMP_TRIES
	
	while (Autoload.shrimp_found[shrimp_index]):
		
		tries -= 1
		shrimp_index = randi_range(0, len(Autoload.shrimp_found) - 1)
		
		if tries <= 0:
			break
	
	# Autoload.shrimp_found[shrimp_index] = true
	Autoload.current_shrimp = shrimp_index
	
	# print(Autoload.shrimp_filenames[shrimp_index])
	# get_tree().change_scene_to_file("res://encounters/%s.tscn" % Autoload.shrimp_filenames[shrimp_index])

func show_shrimp() -> void:
	var sprite = load("res://sprites/ui/shrimp_icons/%s.png" % Autoload.shrimp_filenames[Autoload.current_shrimp])
	shrimp.texture = sprite
	shrimp.show()

func _unhandled_input(event: InputEvent) -> void:
	
	if settings.visible:
		return
	
	if not can_fish:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
		
		fished()
		
		var tween = create_tween()
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position + (Vector2(randf(), randf()) * MAX_DEVIANCE), time)
		tween.tween_property(rod, "position", rod.position, 0.1)
		tween.tween_property(rod, "frame", 1, 0)
		tween.tween_callback(show_shrimp)
		tween.tween_interval(1)
		tween.tween_callback(Autoload.create_manager)
		
		can_fish = false
