extends Panel

signal started

func _ready():
	get_tree().paused = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		get_tree().paused = false
		started.emit()
		queue_free()
