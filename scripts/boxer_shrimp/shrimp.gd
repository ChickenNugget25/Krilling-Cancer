extends AnimatedSprite2D

var is_tweening : bool = false

@onready var fight_manager = $"../.."
@export var health : float = 100.0
@export var defense : float = 15.0
@export var attack : float = 15.0

@export var max_dodge_deviance : float = 100.0
@export var block_percent : float = 0.4

@onready var death = $death
@onready var cheer = $cheer
@onready var hurt = $hurt

var is_blocking_down : bool = false
var is_blocking_up : bool = false

var is_dodging : bool = false

var is_fighting : bool = true

var is_double_punch : bool = false

var tween : Tween
var giving_tell : bool = false

var starting_position : Vector2

signal cheer_done

func on_win():
	cheer.finished.connect(cheer_done.emit)
	cheer.play()

func _ready() -> void:
	fight_manager.protag.dodge_done.connect(_end_dodge_attack)
	fight_manager.protag.punch_done.connect(_player_punch_done)
	fight_manager.enemy_has_counter.connect(_counter)
	starting_position = position

func got_hit(type_of_punch, player_can_counter, base_attack):

	if (type_of_punch == FightManager.PunchType.UpperCut and is_blocking_up) or (type_of_punch == FightManager.PunchType.Regular and is_blocking_down):
		
		if player_can_counter:
			health -= base_attack * block_percent / (defense * 0.5)
		else:
			health -= (base_attack * block_percent) / defense
	else:
		if player_can_counter:
			health -= base_attack / (defense * 0.5)
		else:
			health -= base_attack / defense

	hurt.play()

	if health <= 0:
		death.play()

	if type_of_punch == FightManager.PunchType.UpperCut:

		if is_blocking_up:
			is_double_punch = true
		else:
			is_double_punch = false

		play("high_hit")
		is_blocking_up = true
		is_blocking_down = false
	else:

		if is_blocking_down:
			is_double_punch = true
		else:
			is_double_punch = false

		play("low_hit")
		is_blocking_down = true
		is_blocking_up = false

func _player_punch_done():
	
	if is_double_punch:
		start_attack()

func start_attack():

	if not is_fighting:
		return

	is_dodging = false
	is_double_punch = false
	is_blocking_down = false
	is_blocking_up = false

	play("punch")

	if fight_manager.protag.is_dodging:
		fight_manager.player_can_counter = true
		fight_manager.player_counter_timer.start()
		fight_manager.punch_missed()
		return

	fight_manager.punch_player()

	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	
	if position != starting_position:
		tween.tween_property(self, "position", starting_position, 0.2)

	tween.tween_interval(0.5)
	tween.tween_callback(play.bind("idle"))

func _end_dodge_attack():
	pass
	# if not (tween and tween.is_running()):
	# 	start_attack()

func _counter():
	start_attack()

func _timeout():

	if not is_fighting:
		return

	is_dodging = false
	is_double_punch = false
	is_blocking_down = false
	is_blocking_up = false

	flip_h = randi_range(0, 1) == 0
	var is_attacking = randi_range(0, 1) == 0

	if is_attacking:
		
		if tween and tween.is_running():
			tween.kill()
		
		play("tell")
		giving_tell = true

		tween = create_tween()
		tween.tween_interval(1)
		tween.tween_callback(set.bind("giving_tell", false))
		tween.parallel().tween_callback(start_attack)
		
	else:

		is_dodging = true
		play("dodge")

		if tween and tween.is_running():
			tween.kill()

		tween = create_tween()
		tween.tween_property(self, "position:x", position.x + (max_dodge_deviance * (-1 if flip_h else 1)), 0.2)
		tween.tween_property(self, "position:x", position.x, 0.2)
		tween.tween_callback(set.bind("is_dodging", false))

func _on_animation_looped() -> void:
	if giving_tell:

		if animation == "idle":
			play("tell")
		elif animation == "tell":
			play("idle")
