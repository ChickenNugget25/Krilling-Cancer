extends AnimatedSprite2D

var can_enter_stun : bool = true

var is_stunned : bool = false
var is_tweening : bool = false

@onready var fight_manager = $"../.."
@onready var stun_timer = $"StunTimer"
@export var health : float = 100.0
@export var defense : float = 5.0
@export var attack : float = 20.0

@export var block_percent : float = 0.0

@onready var cheer = $cheer
@onready var death = $death

var is_dodging : bool = false
var is_blocking : bool = false

var is_fighting : bool = true
var is_attacking_left : bool = false

var tween : Tween

var starting_position : Vector2

signal cheer_done

func on_win():
	cheer.finished.connect(cheer_done.emit)
	cheer.play()

func _ready() -> void:
	is_blocking = true
	starting_position = position
	play("idle")

func got_hit(hit_type, player_can_counter : bool, base_attack : float):

	if hit_type == FightManager.PunchType.UpperCut:
		return

	if is_blocking:

		if randi_range(0, 10) < 7:
			return

		if tween and tween.is_running():
			tween.kill()

		tween = create_tween()
		tween.tween_callback(play.bind("punch"))
		tween.parallel().tween_callback(_attack)
		return
	
	if player_can_counter:
		health -= base_attack / (defense * 0.5)
	else:
		health -= base_attack / defense
	
	if health <= 0:
		death.play()
	
	if (not is_stunned) and can_enter_stun:
		can_enter_stun = false
		is_stunned = true
		stun_timer.start()
		play("stunned")
		tween.kill()

func _attack():

	if fight_manager.protag.is_dodging:
		fight_manager.player_can_counter = true
		fight_manager.player_counter_timer.start()
		fight_manager.punch_missed()
		return
		
	fight_manager.punch_player()

func _timeout():

	if not is_fighting:
		return

	if is_stunned:
		return
	
	if fight_manager.enemy_can_counter:
		return

	is_blocking = false

	tween = create_tween()
	tween.tween_callback(play.bind("tell"))
	tween.tween_interval(1)
	tween.tween_callback(play.bind("punch"))
	tween.parallel().tween_callback(_attack)
	tween.tween_interval(0.5)
	tween.tween_callback(play.bind("idle"))
	tween.parallel().tween_callback(set.bind("is_blocking", true))

func _on_animation_looped() -> void:
	if animation == "stunned":
		flip_h = not flip_h

func _on_stun_timer_timeout() -> void:

	if not is_fighting:
		return

	is_stunned = false
	can_enter_stun = false

	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.tween_callback(play.bind("block"))
	tween.tween_interval(0.5)
	tween.tween_callback(set.bind("is_blocking", true))
	tween.parallel().tween_callback(set.bind("can_enter_stun", true))
