extends Node2D

@onready var thing1 = $Img0209
@onready var thing2 = $Img0210
@onready var thing3 = $Img0211

@onready var label = $CanvasLayer/Label

var x = 0

func _ready() -> void:
	thing1.hide()
	thing2.hide()
	thing3.hide()

func ts():
	label.show()

func fade_in(t):
	
	t.modulate.a = 0
	t.show()
	var tween = create_tween()
	tween.tween_property(t, "modulate:a", 1, 0.3)

func _repeating_timeout():
	
	if x == 0:
		fade_in(thing2)
	elif x == 1:
		fade_in(thing3)
	elif x == 2:
		
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color(), 0.5)
		tween.tween_callback(ts)
		
	elif x == 3:
		get_tree().change_scene_to_file("res://fish.tscn")
	
	x += 1

func _first_timeout():
	fade_in(thing1)
