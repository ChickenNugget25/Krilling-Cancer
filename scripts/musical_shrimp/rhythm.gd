extends Node2D

@onready var shrimp : AnimatedSprite2D = $shrimp
@onready var human : AnimatedSprite2D = $human
@onready var go_label : Label = $CanvasLayer/Label
@onready var timer : Timer = $Timer

@onready var metronome : AudioStreamPlayer = $AudioStreamPlayer

var difficulty = [4, 4, 4, 4]

var difficulty_level : int = 0
var beats : Array[bool] = []
var player_beats : Array[bool] = []

@export var hertz = 1
@export var health = 5

var elapsed_time : float = 0
var elapsed_hertz : int = 0
var elapsed_hertz_after : int = 0

var started : bool = false
var can_dojaiosdoa : bool = true
var beats_done : bool = false
var player_has_at_least_one_clap : bool = false
var interact_pressed : bool = false

func clap(thing):
	thing.play("clap")
	var tween = create_tween()
	tween.tween_interval(1.0 / (hertz * 2))
	tween.tween_callback(thing.play.bind("idle"))

func make_beats():
	
	beats.clear()
	
	for i in range(difficulty[difficulty_level]):
		beats.append(i % 2 == 0)
	
	beats.shuffle()
	
	elapsed_hertz = 0
	#if elapsed_time != 0:
		#print(elapsed_time)
		#print(1.0 / hertz)
		#elapsed_time = fmod(elapsed_time, 1.0 / hertz)
		#print(elapsed_time)
	elapsed_time = 0
	
	elapsed_hertz_after = 0
	interact_pressed = false
	player_has_at_least_one_clap = false
	beats_done = false
	player_beats.clear()
	
	if can_dojaiosdoa:
		can_dojaiosdoa = false
		timer.start()
	
	print(beats)

func _ready() -> void:
	make_beats()

func _process(delta: float) -> void:
	
	if not can_dojaiosdoa:
		return
	
	if not started:
		return
	
	elapsed_time += delta
	
	if beats_done and elapsed_time > ((elapsed_hertz_after * (1.0 / hertz))) + ((1.0 / (hertz * 2.0)) if beats_done else 0.0):
		
		elapsed_hertz_after += 1
		
		if interact_pressed:
			player_has_at_least_one_clap = true
			player_beats.append(true)
		elif player_has_at_least_one_clap:
			player_beats.append(false)
		
		interact_pressed = false
		
		if len(player_beats) >= len(beats):
			
			var eq = true
			
			for i in range(len(beats)):
				if beats[i] != player_beats[i]:
					eq = false
			
			if eq:
				print("success")
				difficulty_level += 1
				
				if difficulty_level >= len(difficulty):
					Autoload.minigame_finished()
					return
				
				make_beats()
				return
				
			else:
				health -= 1
				
				if health <= 0:
					Autoload._take_damage(true)
					return
				
				Autoload._take_damage()
				make_beats()
				return
	
	if elapsed_time > (elapsed_hertz * (1.0 / hertz)):
		
		metronome.play()
		if not(beats_done) and beats[elapsed_hertz]:
			clap(shrimp)
		
		elapsed_time -= elapsed_time - (elapsed_hertz * (1.0 / hertz))
		elapsed_hertz += 1
		
		if beats_done:
			return
		
		if elapsed_hertz >= len(beats):
			beats_done = true
			elapsed_hertz = 0
			elapsed_time = 0
			player_has_at_least_one_clap = false
			
			while beats[0] == false:
				beats.remove_at(0)
			
			go_label.show()
			var tween = create_tween()
			tween.tween_interval(1)
			tween.tween_callback(go_label.hide)
			return

func _input(event: InputEvent) -> void:
	
	if not started:
		
		if event.is_action_pressed("interact"):
			$CanvasLayer/Panel.queue_free()
			started = true
			timer.start()
		
		return
	
	if event.is_action_pressed("interact"):
		clap(human)
		
		if beats_done:
			interact_pressed = true

func _on_timer_timeout() -> void:
	can_dojaiosdoa = true
