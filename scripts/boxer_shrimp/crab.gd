extends AnimatedSprite2D

var is_stunned : bool = false
var is_tweening : bool = false

@onready var fight_manager = $"../.."
@export var max_dodge_deviance : float = 200.0
@export var health : float = 100.0
@export var defense : float = 15.0
@export var attack : float = 30.0

@onready var hurt = $CrabHurt
@onready var cheer = $cheer
@onready var death = $death

@export var block_percent : float = 0.4

var is_blocking_down : bool = false
var is_blocking_up : bool = false

var is_dodging : bool = false
var is_dodging_left : bool = false

var dodges_until_attack : int = 1
var elapsed_dodges : int = 0

var is_fighting : bool = true

var is_attacking_left : bool = false

var starting_position : Vector2

var tween : Tween

signal cheer_done

func on_win():
	cheer.finished.connect(cheer_done.emit)
	cheer.play()

func _ready() -> void:
	starting_position = position
	play("idle")

func got_hit(hit_type, player_can_counter : bool, base_attack : float):
	
	hurt.play()
	
	if (hit_type == FightManager.PunchType.UpperCut and is_blocking_up) or (hit_type == FightManager.PunchType.Regular and is_blocking_down):
		
		if player_can_counter:
			health -= base_attack * block_percent / (defense * 0.5)
		else:
			health -= (base_attack * block_percent) / defense
	else:
		
		if player_can_counter:
			health -= base_attack / (defense * 0.5)
		else:
			health -= base_attack / defense
	
	if hit_type == FightManager.PunchType.UpperCut:
		is_blocking_down = false
		is_blocking_up = true
		play("face_shot")
	else:
		is_blocking_down = true
		is_blocking_up = false
		play("stomach_shot")
	
	if health <= 0:
		death.play()

func _attacks():
	# play("punch")
	flip_h = not is_attacking_left

	if fight_manager.protag.is_dodging:

		if fight_manager.protag.is_dodging_left and is_attacking_left:
			fight_manager.player_can_counter = true
			fight_manager.player_counter_timer.start()
			fight_manager.punch_missed()
			return
		
		elif not(fight_manager.protag.is_dodging_left) and not(is_attacking_left):
			fight_manager.player_can_counter = true
			fight_manager.player_counter_timer.start()
			fight_manager.punch_missed()
			return

	fight_manager.punch_player()

func _start_attack():
	
	is_blocking_down = false
	is_blocking_up = false
	
	elapsed_dodges = 0
	is_attacking_left = randi_range(0, 1) == 1
	flip_h = not is_attacking_left
	tween = create_tween()
	tween.tween_callback(play.bind("tell"))
	tween.tween_interval(1)
	tween.tween_callback(play.bind("punch"))
	tween.parallel().tween_callback(_attacks)

func _timeout() -> void:
	
	if not is_fighting:
		return

	is_blocking_down = false
	is_blocking_up = false
	
	play("dodge")
	elapsed_dodges += 1
	
	var left = randi_range(0, 1)
	
	if left:
		flip_h = true
	
	is_dodging = true
	is_dodging_left = left
	
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x + (max_dodge_deviance * (-1 if left else 1)), 0.4)
	tween.tween_property(self, "position:x", position.x, 0.4)
	tween.tween_callback(set.bind("is_dodging", false))
	
	if elapsed_dodges > dodges_until_attack:
		tween.tween_callback(_start_attack)
	
func _on_animation_looped() -> void:
	
	if animation == "dodge":
		flip_h = not flip_h
	elif animation == "tell":
		flip_h = not flip_h
		play("tell2")
	elif animation == "tell2":
		play("tell")
		flip_h = not flip_h
