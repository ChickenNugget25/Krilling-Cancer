extends Node2D

@export var colors : Array[Color] = []

@onready var left_stick : AnimatedSprite2D = $left
@onready var right_stick : AnimatedSprite2D = $right
@onready var audioplayer : AudioStreamPlayer = $AudioStreamPlayer
@onready var discordant_note : AudioStreamPlayer = $DiscordantNote

@onready var pause : Panel = $CanvasLayer/Panel

@onready var note_scene = preload("res://objects/musical_shrimp/note.tscn")

@export var health = 5

var note_times = [1.42,2.35,2.83,3.80,4.25,5.73,7.14,8.10,8.56,9.63,10.06,11.01,11.52,12.90,13.92,14.39,15.30,15.79,16.83,17.27,18.68,20.12,21.10,21.53,23.03,24.43,25.49,25.96,26.84,27.29,28.71,30.22,31.62,32.12,32.58,33.04,34.07,34.54,35.96,36.93,37.42,38.41,38.83,39.77,40.27,41.71,42.16,42.66,43.16,44.16,44.62,46.04]
var notes = [2,3,4,3,2,2,2,3,4,2,1,2,1,2,3,4,3,2,3,4,3,2,3,2,2,2,1,2,1,1,1,2,2,3,4,4,4,3,4,3,4,3,2,3,2,4,3,2,1,2,1,1]

var note_index : int = 0
var elapsed_time : float = 0

var note_speed : float

@onready var spawn_end = [[$spawn1, $end1], [$spawn2, $end2], [$spawn3, $end3], [$spawn4, $end4]]

var all_notes_ever_hit = []

func _ready() -> void:
	pause.started.connect(_start)
	note_speed = spawn_end[0][0].position.distance_to(spawn_end[0][1].position)

func _start():
	audioplayer.play()

func create_note():
	
	var note = note_scene.instantiate()
	var note_type = notes[note_index] - 1
	
	add_child(note)
	note.modulate = colors[note_type]
	var tween = create_tween()
	
	var distance = spawn_end[note_type][0].position.distance_to(spawn_end[note_type][1].position)
	# var direction_to_x2 = spawn_end[note_type][0].position.direction_to(spawn_end[note_type][1].position) * distance
	
	note.position = spawn_end[note_type][0].position
	
	tween.tween_property(note, "position", spawn_end[note_type][1].position, distance / note_speed)
	tween.tween_interval(0.5)
	tween.parallel().tween_property(note, "modulate:a", 0, 0.5)
	tween.tween_callback(note.queue_free)
	tween.tween_callback(_hit.bind(note_index))
	# tween.tween_property(note, "position", direction_to_x2, distance / note_speed)

func _hit(note_index):
	
	var note_type = notes[note_index] - 1
	var note_time = note_times[note_index]
	
	var deleted : int = 0
	var has_wrong_note : bool
	var has_right_note : bool
	
	for i in range(len(all_notes_ever_hit)):
		
		if all_notes_ever_hit[i - deleted][0] != note_type:
			deleted += 1
			all_notes_ever_hit.remove_at(0)
			has_wrong_note = true
		
		elif all_notes_ever_hit[i - deleted][0] == note_type:
			
			if abs(note_time - all_notes_ever_hit[i - deleted][1]) <= 0.5:
				has_right_note = true
			
			all_notes_ever_hit.remove_at(0)
			break
	
	if has_wrong_note or not(has_right_note):
		discordant_note.play()
		health -= 1
		
		if health <= 0:
			Autoload._take_damage(true)
			return
		
		Autoload._take_damage()
	
	if note_index + 1 >= len(note_times):
		await get_tree().create_timer(0.5).timeout
		Autoload.minigame_finished()

func _process(delta: float) -> void:
	
	elapsed_time += delta
	
	var a = Input.is_action_pressed("a")
	var s = Input.is_action_pressed("s")
	var k = Input.is_action_pressed("k")
	var l = Input.is_action_pressed("l")
	
	#if a or s or k or l and distance_to_next_note > 0.5:
		#discordant_note.play()
	
	if a:
		left_stick.play("1")
		
		if not(all_notes_ever_hit) or not all_notes_ever_hit[-1][0] == 0:
			all_notes_ever_hit.append([0, elapsed_time])
		
	elif s:
		left_stick.play("2")
		
		if not(all_notes_ever_hit) or not all_notes_ever_hit[-1][0] == 1:
			all_notes_ever_hit.append([1, elapsed_time])
		
	else:
		left_stick.play("idle")
	
	if k:
		right_stick.play("2")
		
		if not(all_notes_ever_hit) or not all_notes_ever_hit[-1][0] == 2:
			all_notes_ever_hit.append([2, elapsed_time])
		
	elif l:
		right_stick.play("1")
		
		if not(all_notes_ever_hit) or not all_notes_ever_hit[-1][0] == 3:
			all_notes_ever_hit.append([3, elapsed_time])
		
	else:
		right_stick.play("idle")
	
	if note_index >= len(note_times):
		return
	
	if elapsed_time + 1 >= note_times[note_index]:
		create_note()
		note_index += 1
