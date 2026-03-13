extends Node2D

@export var colors : Array[Color] = []

@onready var audioplayer : AudioStreamPlayer = $AudioStreamPlayer
@onready var discordant_note : AudioStreamPlayer = $DiscordantNote
@onready var pause_menu : Panel = $CanvasLayer/Panel
@onready var timer : Timer = $Timer

@onready var a_label : Label = $CanvasLayer/Label4
@onready var s_label : Label = $CanvasLayer/Label2
@onready var k_label : Label = $CanvasLayer/Label3
@onready var l_label : Label = $CanvasLayer/Label

@onready var note_scene = preload("res://objects/musical_shrimp/note.tscn")

@export var health = 10

var game_started : bool = false

var note_times = [0.39,0.61,0.83,1.42,2.41,3.01,3.9,5.41,5.62,6.22,6.75,7.01,7.24,7.80,8.86,9.41,10.40,12.43,13.02,14.01,14.62,15.59,17.01,17.24,17.82,18.36,18.62,18.85,19.41,20.46,21.01,22.00,24.10,24.42,25.30,25.68,26.07,26.27,27.27,27.64,27.86,28.49,28.89,30.52,30.87,31.09,31.65,32.11,32.45,32.68,33.63,34.27,34.85,35.25]
var notes = [2,3,4,3,4,3,2,1,2,3,2,3,4,3,4,3,2,4,3,4,3,2,1,2,3,2,3,4,3,4,3,2,3,2,1,2,3,2,3,2,2,1,2,3,4,2,3,2,3,2,3,2,2,1,2,3]

var note_index : int = 0
var elapsed_time : float = 0

var note_speed : float

@onready var spawn_end = [[$spawn1, $end1], [$spawn2, $end2], [$spawn3, $end3], [$spawn4, $end4]]

var all_notes_ever_hit = []

enum NOTE {
	A,
	S,
	K,
	L,
	NONE
}

var last_note_hit : NOTE

func _ready() -> void:
	pause_menu.started.connect(_start)
	note_speed = spawn_end[0][0].position.distance_to(spawn_end[0][1].position)

func _start():
	timer.start()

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
			Autoload._take_damage(true, cos, null, false)
			return
		
		Autoload._take_damage(false, cos, null, false)
	
	if note_index + 1 >= len(note_times):
		await get_tree().create_timer(0.5).timeout
		Autoload.minigame_finished()

func _process(delta: float) -> void:
	
	if not game_started:
		return
	
	elapsed_time += delta
	
	var a = Input.is_action_pressed("a")
	var s = Input.is_action_pressed("s")
	var k = Input.is_action_pressed("k")
	var l = Input.is_action_pressed("l")
	
	#if a or s or k or l and distance_to_next_note > 0.5:
		#discordant_note.play()
	
	if a:
		# left_stick.play("1")
		
		var tween = create_tween()
		tween.tween_property(a_label, "modulate", Color(15,15,15), 0.2)
		tween.tween_property(a_label, "modulate", Color(1,1,1), 0.2)
		
		#if not(all_notes_ever_hit) or not all_notes_ever_hit[-1][0] == 0:
			#all_notes_ever_hit.append([0, elapsed_time])
		
		if not(all_notes_ever_hit) or last_note_hit != NOTE.A:
			all_notes_ever_hit.append([0, elapsed_time])
		
	if s:
		# left_stick.play("2")
		
		var tween = create_tween()
		tween.tween_property(s_label, "modulate", Color(15,15,15), 0.2)
		tween.tween_property(s_label, "modulate", Color(1,1,1), 0.2)
		
		if not(all_notes_ever_hit) or not last_note_hit != NOTE.S:
			all_notes_ever_hit.append([1, elapsed_time])
	
	if k:
		# right_stick.play("2")
		
		var tween = create_tween()
		tween.tween_property(k_label, "modulate", Color(15,15,15), 0.2)
		tween.tween_property(k_label, "modulate", Color(1,1,1), 0.2)
		
		if not(all_notes_ever_hit) or not last_note_hit != NOTE.K:
			all_notes_ever_hit.append([2, elapsed_time])
		
	elif l:
		# right_stick.play("1")
		
		var tween = create_tween()
		tween.tween_property(l_label, "modulate", Color(15,15,15), 0.2)
		tween.tween_property(l_label, "modulate", Color(1,1,1), 0.2)
		
		if not(all_notes_ever_hit) or not last_note_hit != NOTE.L:
			all_notes_ever_hit.append([3, elapsed_time])
	
	if not(a and s and k and l):
		last_note_hit = NOTE.NONE
	
	if note_index >= len(note_times):
		return
	
	if elapsed_time + 1 >= note_times[note_index]:
		create_note()
		note_index += 1

func _timeout():
	audioplayer.play()
	game_started = true
