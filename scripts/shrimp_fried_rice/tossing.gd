extends Node2D

const veggies_path = "res://sprites/shrimp_fried_rice/cut_veggies/"

@export var friction : float = 0.7
@export var speed : float = 12.0
@export var leeway : float = 0

@export var health = 4

@onready var pan : AnimatedSprite2D = $Pan
@onready var screen_height = ProjectSettings.get_setting("display/window/size/viewport_height")
@onready var screen_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var veggies_parent : Node2D = $Veggies

@onready var thrown_noise = $AudioStreamPlayer

const circle_size = 145

var veggie_scene = preload("res://objects/shrimp_fried_rice/veggie.tscn")

var progression = [3, 6, 9]
var progression_step : int = 0

var velocity : Vector2 = Vector2.ZERO
var can_toss : bool = true

func _veggie_landed(veggie) -> void:
	
	var distance = pan.global_position.distance_to(veggie.global_position)
	
	if distance <= (circle_size * (1.0 + leeway)):
		pass
	else:
		health -= 1
		
		if health <= 0:
			Autoload._take_damage(true)
			return
		
		Autoload._take_damage()
	
	Autoload.play_good_sfx()
	veggie.hide()
	
	var n_left = 0
	
	for i in veggies_parent.get_children():
		if i.visible:
			n_left += 1
	
	
	if n_left <= 0:
		can_toss = true
		pan.play("full")
		
		if progression_step >= len(progression):
			Autoload.minigame_finished()
			return

func _process(delta: float) -> void:
	
	var vsp = Input.get_axis("forward", "backward")
	var hsp = Input.get_axis("left", "right")
	
	if vsp or hsp:
		velocity = Vector2(hsp, vsp) * speed
	
	pan.position += velocity
	velocity = velocity.move_toward(Vector2.ZERO, friction)
	
	var half_width = 128
	var half_height = 128
	
	if velocity.y < 0:
		
		if pan.position.y < half_height:
			pan.position.y = half_height
			
			if can_toss:
				can_toss = false
				pan.play("empty")
				thrown_noise.play()
				
				var images = Autoload.random_file_from_folder(veggies_path, progression[progression_step])
				var pos = pan.position
				
				for i in images:
					var veggie : Sprite2D = veggie_scene.instantiate()
					veggie.position = pos
					
					veggie.texture = i
					veggies_parent.add_child(veggie)
					veggie.landed.connect(_veggie_landed.bind(veggie))
					await get_tree().create_timer(randf_range(0.75, 2)).timeout
				
				progression_step += 1
	
	pan.position.y = max(pan.position.y, half_height)
	pan.position.y = min(pan.position.y, screen_height - half_height)
	pan.position.x = max(pan.position.x, half_width)
	pan.position.x = min(pan.position.x, screen_width - half_width)
