extends Node2D

@onready var click : AudioStreamPlayer = $click

var next_is_quit : bool = false

func start_next():
	click.play()
	await get_tree().create_timer(0.1).timeout
	next()

func _quit():
	next_is_quit = true
	start_next()

func _start():
	start_next()

func next() -> void:
	if next_is_quit:
		get_tree().quit()
	else:
		get_tree().change_scene_to_file("res://cinematic.tscn")
