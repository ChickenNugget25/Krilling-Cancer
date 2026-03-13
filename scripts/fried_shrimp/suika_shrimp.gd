extends RigidBody2D

@onready var suika_manager : Node2D = $".."
@onready var sprite : Sprite2D = $Sprite2D

var type : int = 0

var should_send_signal : bool = true

func update(texture : Texture, new_type : int, scale_mod : float) -> void:
	sprite.texture = texture
	# scale = Vector2.ONE * scale_mod
	
	for i in get_children():
		i.scale *= Vector2.ONE * scale_mod
	
	type = new_type

func _on_area_2d_area_entered(area: Area2D) -> void:
	
	if area.is_in_group("ignore"):
		return
	
	if (not is_instance_valid(self)) or (not is_instance_valid(area)):
		return

	var parent = area.get_parent()

	if not should_send_signal:
		return
	
	
	if parent.type != type:
		return
	
	parent.should_send_signal = false
	suika_manager.interacted(self, parent)
	should_send_signal = false
