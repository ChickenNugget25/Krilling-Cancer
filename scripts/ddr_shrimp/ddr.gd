extends Minigame

@onready var pose_scene = preload("res://objects/ddr_shrimp/pose.tscn")
@onready var sprite = $Sprite2D
@onready var node2d = $Node2D

@onready var timer : Timer = $maxtime
@onready var match_sprite = $Match
@onready var label : Label = $CanvasLayer/Label
@onready var score_add_label : Label = $CanvasLayer/Label3
@onready var score_label : Label = $CanvasLayer/MarginContainer/ScoreLabel

@onready var hit : AudioStreamPlayer = $hit

const hit_pitch_high = 1.2
const hit_pitch_low = 1.0

@export var max_codes : int = 4
@export var min_codes : int = 0

@export var health : int = 5
@export var score_needed : int = 500

var last_code : int
var next_texture : Texture

var score : int = 0

var time_since_correct_input : float = 0
var inputted_correct : bool = false
var after_hit : bool = false

@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")

var times = {
	0.1: ["Perfect!", 100],
	0.3: ["Super!", 50],
	0.5: ["Great!", 25]
}

enum Buttons {
	Up = 8,
	Down = 4,
	Right = 2,
	Left = 1
}

var poses = [
	{
		"button_mask": Buttons.Up,
		"file": "up",
		"flipped": false
	},
	{
		"button_mask": Buttons.Down,
		"file": "down",
		"flipped": false
	}
]

func _hit():
	
	if inputted_correct:
		
		sprite.texture = next_texture
		#print(poses[last_code])
		#sprite.flip_h = poses[last_code]["flipped"]
		
		for i in times.keys():
			
			if time_since_correct_input <= i:
				score += times[i][1]
				score_label.text = "Score: %s" % score
				
				hit.pitch_scale = randf_range(hit_pitch_low, hit_pitch_high)
				hit.play()

				score_add_label.text = "+%s" % times[i][1]
				score_add_label.modulate.a = 1
				score_add_label.rotation_degrees = 12 * (-1 if randi_range(0, 1) else 1)

				label.text = times[i][0]
				label.modulate.a = 1
				label.rotation_degrees = 12 * (-1 if randi_range(0, 1) else 1)
				
				var tween = create_tween()
				tween.tween_property(label, "scale", scale, 0.3)
				tween.tween_property(label, "modulate:a", 0, 1)

				var tween2 = create_tween()
				tween2.tween_property(score_add_label, "scale", scale, 0.3)
				tween2.tween_property(score_add_label, "modulate:a", 0, 1)
				
				score_add_label.scale *= 3
				label.scale *= 3
				return

	else:
		
		after_hit = true
		timer.start()

func _process(delta: float) -> void:

	if inputted_correct:
		time_since_correct_input += delta
		return

	var x = 0

	if Input.is_action_pressed("ui_up"):
		x |= Buttons.Up
	if Input.is_action_pressed("ui_left"):
		x |= Buttons.Left
	if Input.is_action_pressed("ui_right"):
		x |= Buttons.Right
	if Input.is_action_pressed("ui_down"):
		x |= Buttons.Down
	
	if x == last_code:
		
		if inputted_correct:
			return
		
		inputted_correct = true

		if after_hit:
			time_since_correct_input = timer.wait_time - timer.time_left
			_hit()
			timer.stop()

func _ready() -> void:

	super()

	match_sprite.position = Vector2(screen_width, screen_height) / 2.0
	match_sprite.position.x = node2d.position.x
	
	var minus = 0

	for i in range(16):
		
		if i == Buttons.Up or i == Buttons.Down:
			minus += 1
			continue
		
		poses.append({
			"button_mask": min(i + 1, 15),
			"file": "%s" % (int((i - minus) / 2.0)),
			"flipped": (i - minus) % 2 == 0
		})

		# print(poses)
	
	new_pose()

func new_pose():

	if score >= score_needed:
		Autoload.minigame_finished()

	var pose = pose_scene.instantiate()

	var pose_selected = poses[randi_range(min_codes, max_codes - 1)]

	if last_code:
		while pose_selected["button_mask"] == last_code:
			pose_selected = poses[randi_range(min_codes, max_codes - 1)]
	
	print(pose_selected)

	last_code = pose_selected["button_mask"]
	pose.code = pose_selected["button_mask"]
	
	var texture = load("res://sprites/ddr_shrimp/ddr/%s.png" % pose_selected["file"])
	
	pose.texture = texture
	#pose.flip_h = pose_selected["flipped"]
	match_sprite.texture = texture
	#match_sprite.flip_h = pose_selected["flipped"]
	next_texture = texture

	pose.position = Vector2(0, -pose.texture.get_height() * pose.scale.x) / 2.0
	pose.position.x = node2d.position.x
	add_child(pose)

	pose.hit.connect(_hit)
	
	time_since_correct_input = 0
	inputted_correct = false
	after_hit = false

func _on_maxtime_timeout() -> void:
	
	health -= 1
	
	if health <= 0:
		Autoload._take_damage(true)
		return
	
	Autoload._take_damage()
