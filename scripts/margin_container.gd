extends MarginContainer

@onready var game_volume_slider : HSlider = $NinePatchRect/MarginContainer/VBoxContainer/HBoxContainer4/MarginContainer/HSlider
@onready var sfx_volume_slider : HSlider = $NinePatchRect/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/HSlider
@onready var music_volume_slider : HSlider = $NinePatchRect/MarginContainer/VBoxContainer/HBoxContainer2/MarginContainer/HSlider
@onready var dialogue_volume_slider : HSlider = $NinePatchRect/MarginContainer/VBoxContainer/HBoxContainer3/MarginContainer/HSlider

@onready var are_you_sure = $"../AreYouSure"

@onready var click = $"../../click"

signal save_data_reset

func _ready() -> void:
	game_volume_slider.value = 1
	sfx_volume_slider.value = 1
	music_volume_slider.value = 0.6
	dialogue_volume_slider.value = 1
	
	var music_index = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(music_index, linear_to_db(0.6))

func _game_volume_changed(value_changed: bool) -> void:
	if not value_changed:
		return
	
	var index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(index, linear_to_db(game_volume_slider.value))

func _sfx_volume_changed(value_changed: bool) -> void:
	if not value_changed:
		return
	
	var index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(index, linear_to_db(sfx_volume_slider.value))

func _music(value_changed: bool) -> void:
	if not value_changed:
		return
	
	var index = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(index, linear_to_db(music_volume_slider.value))


func _dialogue(value_changed: bool) -> void:
	if not value_changed:
		return
	
	var index = AudioServer.get_bus_index("Dialogue")
	AudioServer.set_bus_volume_db(index, linear_to_db(dialogue_volume_slider.value))

func _on_button_pressed() -> void:
	hide()

func _on_texture_button_pressed() -> void:
	click.play()
	show()

func _on_reset_save_data_pressed() -> void:
	are_you_sure.show()

func _reset_save_no() -> void:
	are_you_sure.hide()

func _reset_save_yes() -> void:
	Autoload.reset_save_data()
	are_you_sure.hide()
	save_data_reset.emit()
