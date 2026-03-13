extends Minigame

@export var blinks_ps : float = 4.0
@export var is_typing : bool = true
@export var is_math : bool = false
@export var is_history : bool = false
@export var biggest_word : int = 64
@export var fastest_wait : float = 2
@export var slowest_wait : float = 4
@export var number_of_corrects_needed : int = 10
@export var health : int = 5

@onready var inputBox : Label = $CanvasLayer/MarginContainer/InputBox
@onready var timer : Timer = $Timer
@onready var shoot : AudioStreamPlayer = $shoot
@onready var keypress : AudioStreamPlayer = $keypress

const high_pitch_type = 1.1
const low_pitch_type = 0.90

@onready var base_guy_scene = preload("res://objects/shrimpy_shrimp/word.tscn")

var word : String = ""

var iter : float = 0
var blink_on : bool = true

var number_of_corrects : int = 0
var list

var active_words : Array = []

func check_for_match():
	for i in active_words:
		
		if not is_instance_valid(i[1]):
			active_words.erase(i)
			# print("after erase: "active_words)
			check_for_match()
			continue
		
		var counts = false
		
		if i[0] is Array:
			
			for j in i[0]:
			
				if word.to_lower().strip_edges() == j.to_lower():
					counts = true
					break
			
		else:
			counts = word.to_lower().strip_edges() == i[0].to_lower()
		
		if counts:
			i[1].queue_free()
			Autoload.play_good_sfx()
			number_of_corrects += 1
			word = ""
			inputBox.text = "_"
			
			if number_of_corrects > number_of_corrects_needed:
				# you win
				Autoload.minigame_finished()

func randomize_timer():
	timer.wait_time = randf_range(fastest_wait, slowest_wait)
	timer.start()

func _ready() -> void:
	
	super()

	if is_math:
		fastest_wait /= 2
		slowest_wait /= 2
		var file = FileAccess.open("res://text_json/shrimpy/math.json", FileAccess.READ)
		list = JSON.parse_string(file.get_as_text())
		file.close()
	elif is_history:
		var file = FileAccess.open("res://text_json/shrimpy/history.json", FileAccess.READ)
		list = JSON.parse_string(file.get_as_text())
		file.close()
	else:
		var file = FileAccess.open("res://text_json/shrimpy/words.json", FileAccess.READ)
		list = JSON.parse_string(file.get_as_text())["words"]
		file.close()
	
	inputBox.text = "_"
	_timeout()

func _unhandled_input(event: InputEvent) -> void:
	
	if not is_typing:
		return
	
	if event.is_action("backspace") and event.is_pressed() and len(inputBox.text) > 0:
		
		keypress.pitch_scale = randf_range(low_pitch_type, high_pitch_type)
		keypress.play()
		
		word = word.substr(0, len(word) - 1)
		inputBox.text = word + "_"
		check_for_match()
	
	if event.is_action("backspace"):
		return
	
	if event is InputEventKey and event.is_pressed():
		
		keypress.pitch_scale = randf_range(low_pitch_type, high_pitch_type)
		keypress.play()
		
		if len(word) >= biggest_word:
			return
		
		if is_math:
			if (event.unicode >= 48 and event.unicode <= 57) or event.unicode == 46:
				word += String.chr(event.unicode)
		
		elif event.unicode >= 32 and event.unicode <= 126:
			word += String.chr(event.unicode)
		
		inputBox.text = word + "_"
		
		inputBox.visible_characters = len(word)
		
		if blink_on:
			inputBox.visible_characters += 1
		
		check_for_match()

func _process(delta: float) -> void:
	
	if not is_typing:
		return
	
	iter += delta
	
	if iter >= (1.0 / blinks_ps):
		iter = 0
		blink_on = not blink_on
		
		inputBox.visible_characters = len(word)
		
		if blink_on:
			inputBox.visible_characters += 1

func _timeout() -> void:
	# var duped = base_guy.duplicate()
	var duped = base_guy_scene.instantiate()
	# duped.position = Vetor2(randi_range())
	var answer
	duped.visible = true
	add_child(duped)
	shoot.play()
	
	if is_math:
		var thing = list.keys()[randi_range(0, len(list.keys()) - 1)]
		answer = list[thing]
		duped.label.text = thing
	elif is_history:
		var thing = list.keys()[randi_range(0, len(list.keys()) - 1)]
		answer = list[thing]
		duped.label.visible = false
		duped.texture = load("res://sprites/shrimpy/history/%s.png" % thing)
		duped.scale *= 0.3
	else:
		var thing = list[randi_range(0, len(list) - 1)]
		answer = thing
		duped.label.text = thing
	
	active_words.append([answer, duped])
	
	duped.attacked.connect(_take_damage)
	randomize_timer()

func _take_damage():
	health -= 1
	
	if health <= 0:
		Autoload._take_damage(true)
		return
	else:
		Autoload._take_damage()
