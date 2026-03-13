extends HBoxContainer

var map = [0, 0.36, 0.51, 1]

func _ready() -> void:
	
	for i in range(get_child_count()):
		
		if Autoload.shrimp_found[i]:
			get_child(i).material.set_shader_parameter("percent", 1.0)
		
		if i == Autoload.Shrimps.STAKER:
			get_child(i).material.set_shader_parameter("percent", 1.0 if Autoload.shrimp_found[i] else 0.0)
			
			# if Autoload.shrimp_found[i]
			
			continue
		
		if i >= len(Autoload.shrimp_encounters):
			return
		
		# get_child(i).material.set_shader_parameter("percent", 1.0)
		get_child(i).material.set_shader_parameter("percent", map[min(Autoload.shrimp_encounters[i], 3)])

func _on_margin_container_save_data_reset() -> void:
	_ready()
