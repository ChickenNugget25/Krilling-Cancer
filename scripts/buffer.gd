extends Control

@onready var sprite = $Sprite2D
@onready var title = $ColorRect/VBoxContainer/Title
@onready var description = $ColorRect/VBoxContainer/Description
@onready var shrimp_name = $ColorRect/Label
@onready var skip_button = $ColorRect/MarginContainer/Button

var map = ["res://sprites/shrimpy/hero.PNG", "res://sprites/musical_shrimp/ayden_shrimp.png", "res://sprites/fried_shrimp/Fried_Shrimp.png", "res://sprites/shrimpina/shrimpina_basic.png", "res://sprites/shrimp_fried_rice/shrimp_fried_rice.png", "res://sprites/ddr_shrimp/ddr_shrimp.png", "res://sprites/staker_shrimp/IMG_0142.PNG", "res://sprites/boxer_shrimp/boxer_shrimp.png"]

func _ready() -> void:
	initiate(Autoload.minigame_name, Autoload.minigame_description, Autoload.current_shrimp)
	
	skip_button.visible = Autoload.minigame_has_happened

func _unhandled_input(event: InputEvent) -> void:
	
	print("er")
	
	if event.is_action_released("interact"):
		Autoload.next_scene()
		return
	
func initiate(title_ : String, description_ : String, shrimp : int):
	
	if Autoload.shrimp_filenames[shrimp].contains("_"):
		var split = Autoload.shrimp_filenames[shrimp].split("_")
		var new = []
		
		for i in split:
			i[0] = i[0].to_upper()
			new.append(i)
	
		shrimp_name.text = " ".join(new)
	else:
		shrimp_name.text = Autoload.shrimp_filenames[shrimp]
		shrimp_name.text[0] = shrimp_name.text[0].to_upper()
		
	title.text = title_
	description.text = description_
	
	var img = load(map[shrimp])
	sprite.texture = img

func _skip_pressed():
	print("here")
	get_tree().change_scene_to_file("res://fish.tscn")
