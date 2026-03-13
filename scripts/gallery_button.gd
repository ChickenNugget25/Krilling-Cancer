extends Button

func _ready() -> void:
	disabled = not Autoload.shrimp_found.all(func(x): return bool(x))

func _pressed() -> void:
	get_tree().change_scene_to_file("res://gallery.tscn")
