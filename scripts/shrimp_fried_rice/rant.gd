extends Node2D

@onready var button1 : Button = $CanvasLayer/MarginContainer/VBoxContainer/Button
@onready var button2 : Button = $CanvasLayer/MarginContainer/VBoxContainer/Button2
@onready var button3 : Button = $CanvasLayer/MarginContainer/VBoxContainer/Button3
@onready var button4 : Button = $CanvasLayer/MarginContainer/VBoxContainer/Button4

@onready var label : Label = $CanvasLayer/MarginContainer2/Label

@onready var skip_button : Button = $CanvasLayer/MarginContainer3/Skip

@onready var first_half : AudioStreamPlayer = $first_half
@onready var second_half : AudioStreamPlayer = $second_half

var is_doing_fake_input : bool = false
var question_index : String

var questions = {
	"How Many People Came In Before You?" : {
		"answers": ["5", "3", "7", "Uh.."],
		"correct": 2
	},
	"How Many Years Did Chef Shrimp Go To Culinary School?": {
		"answers": ["11", "9", "1000", "6"],
		"correct": 0
	},
	"What School Did Chef Shrimp Graduate From?": {
		"answers": ["Harvard", "Cornell", "Duke", "MIT"],
		"correct": 2
	},
	"How Early Does Chef Shrimp Wake Up?": {
		"answers": ["4:00", "4:30", "6:30", "9:07"],
		"correct": 1
	}
}

func _ready() -> void:
	first_half.play()

func button_pressed(index : int) -> void:
	
	button1.hide()
	button2.hide()
	button3.hide()
	button4.hide()
	
	if is_doing_fake_input:
		second_half.play()
		is_doing_fake_input = false
		return
	
	if questions[question_index]["correct"] == index:
		Autoload.play_good_sfx()
		await get_tree().create_timer(0.5).timeout
		Autoload.minigame_finished()
	else:
		Autoload._take_damage(true)

func _on_button1_pressed() -> void:
	button_pressed(0)

func _on_button2_pressed() -> void:
	button_pressed(1)

func _on_button3_pressed() -> void:
	button_pressed(2)

func _on_button4_pressed() -> void:
	button_pressed(3)

func _first_half_finished():
	is_doing_fake_input = true
	button1.show()
	button2.show()
	button3.show()
	button4.show()

func _second_half_finished():
	skip_button.hide()
	question_index = questions.keys()[randi_range(0, len(questions.keys()) - 1)]
	
	label.text = question_index
	label.show()
	
	for i in range(len(questions[question_index]["answers"])):
		
		match i:
			0:
				button1.text = questions[question_index]["answers"][i]
			1:
				button2.text = questions[question_index]["answers"][i]
			2:
				button3.text = questions[question_index]["answers"][i]
			3:
				button4.text = questions[question_index]["answers"][i]
	
	button1.show()
	button2.show()
	button3.show()
	button4.show()

func _on_skip_pressed() -> void:
	skip_button.disabled = true
	is_doing_fake_input = false
	first_half.stop()
	second_half.stop()
	# _second_half_finished()
	second_half.play(29.551)
