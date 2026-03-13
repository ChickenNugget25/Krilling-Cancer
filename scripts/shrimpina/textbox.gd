extends Minigame

@export var letters_per_second : int = 25
@export var background_path : String = "res://sprites/shrimpina/school.png"
@export var json_path : String = "res://text_json/shrimpina/school.json"
@export var auto_replace_bg : bool = true

@onready var shrimpina : AnimatedSprite2D = $Shrimpina
@onready var textbox = $CanvasLayer/NinePatchRect/MarginContainer/RichTextLabel
@onready var options_parent = $CanvasLayer/MarginContainer/options
@onready var background : Sprite2D = $background

@onready var talk_scene = preload("res://objects/shrimpina/talk.tscn")

@onready var screen_width : float = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var screen_height : float = ProjectSettings.get_setting("display/window/size/viewport_height")

var operations = {
	">": greater_than,
	"<": less_than
}

var rating : int = 0

var writing_text : bool = false

var text_iter : float = 0
var text_json : Array

var next_options : Array
var taking_option_input : bool = false

signal text_scroll_done
signal interact_pressed

func greater_than(x):
	return rating > x

func less_than(x):
	return rating < x

func _ready() -> void:
	
	Autoload.get_params(self)

	var file = FileAccess.open(json_path, FileAccess.READ)
	text_json = JSON.parse_string(file.get_as_text())
	file.close()

	if auto_replace_bg:
		background.texture = load(background_path)
	
	background.position = Vector2(screen_width, screen_height) / 2.0
	background.scale = Vector2(screen_width / float(background.texture.get_width()), screen_height / float(background.texture.get_height()))

	var children = options_parent.get_children()

	for i in range(len(children)):
		children[i].hide()
		children[i].pressed.connect(_option_button_pressed.bind(i))

	get_next_line()

func get_next_line():

	if text_json.is_empty():
		
		if rating > 50:
			Autoload.minigame_finished()
			return
		else:
			get_tree().change_scene_to_file("res://game-over.tscn")
			return
	
	var line : Dictionary = text_json.pop_front()
	
	if not line.has("check"):
		textbox.text = line.text
		textbox.visible_characters = 0
		writing_text = true

	if line.has("rating"):
		rating += line["rating"]
		
		if line["rating"] < 0:
			Autoload._take_damage(false)
	
	if line.has("sprite"):
		shrimpina.play(line["sprite"])
	
	if line.has("game_over"):
		Autoload._take_damage(false, _game_over)
		return
	
	if line.has("instant_win"):
		win()
		return
		
	if line.has("options") or line.has("check"):
		
		if line.has("check"):
			
			var op_result : bool = false
			
			for i in operations.keys():
				
				if not i in line["check"]:
					continue
				
				var split = line["check"].split(i)
				var number = split[1]
				
				if number.is_valid_int():
					number = int(number)
				
				op_result = operations[i].call(number)
				break
			
			if op_result and line.has("true"):
				_text_json_push_front_array(line["true"])
			elif (not op_result) and line.has("false"):
				_text_json_push_front_array(line["false"])
			
			get_next_line()
			return
		
		# text_response.visible = false
		# option_response.visible = true
		
		await text_scroll_done
		
		options_parent.show()
		next_options = line["options_path"]
		
		var buttons = options_parent.get_children()
		
		for i in buttons:
			i.hide()
		
		for i in range(len(line["options"])):
			buttons[i].text = line["options"][i]
			buttons[i].show()
		
		taking_option_input = true

func _process(delta : float) -> void:

	if not writing_text:
		return

	text_iter += delta

	if text_iter > (1.0 / letters_per_second):
		
		if randi_range(0, 10) == 0:
			var talk = talk_scene.instantiate()
			add_child(talk)
		
		var new_letters = text_iter * letters_per_second
		text_iter = 0

		textbox.visible_characters += new_letters

		if textbox.visible_ratio >= 1:
			writing_text = false
			text_scroll_done.emit()
		
func _input(event: InputEvent) -> void:

	if not event.is_action_released("interact"):
		return

	if event.is_action_released("interact"):

		interact_pressed.emit()

		if writing_text:
			textbox.visible_ratio = 1
			writing_text = false
			text_scroll_done.emit()
		elif not taking_option_input:
			get_next_line()

func _option_button_pressed(index : int) -> void:
	_text_json_push_front_array(next_options[index])

	taking_option_input = false
	next_options.clear()

	options_parent.hide()
	get_next_line()

func _text_json_push_front_array(array : Array) -> void:
	for i in range(len(array)):
		text_json.insert(i, array[i])

func win():

	if writing_text:
		await text_scroll_done
	
	await interact_pressed
	Autoload.minigame_finished()

func _game_over():
	
	if writing_text:
		await text_scroll_done
	
	await interact_pressed
	get_tree().change_scene_to_file("res://game-over.tscn")
