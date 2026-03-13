extends AnimatedSprite2D

@export var dodge_curve : Curve

@export var health : float = 100.0
@export var attack : float = 20.0

@export var max_dodge_offset : float = 100
@export var max_dodge_time : float = 0.6
@export var max_stun_time : float = 1.5

@export var max_punch_offset : float = 100
@export var max_struggle_offset : float = 50.0

@onready var dodge_cooldown_timer : Timer = $dodgeCooldown

var waiting_dodge_cooldown

var struggle_initial_pos : Vector2

var is_fighting : bool = true

var elapsed_dodge_time : float = 0
var is_dodging_left : bool = false
var is_dodging : bool = false
var pre_dodge_position_x : float

var is_blocking : bool = false

var is_punching : bool = false
var punch_cool_down : bool = false

var is_tweening : bool = false
var is_stunned : bool = false

var struggle_tween : Tween
var starting_position : Vector2

@onready var fight_manager = $".."

signal dodge_done
signal punch_done

func _ready() -> void:
	starting_position = position
	play("idle")

func got_hit():
	
	if is_blocking:
		return
	
	is_stunned = true
	
	var tween = create_tween()
	tween.tween_interval(max_stun_time)
	tween.tween_callback(set.bind("is_stunned", false))

	play("hit")

func do_dodge():
	position.x = pre_dodge_position_x + (dodge_curve.sample(elapsed_dodge_time / max_dodge_time) * max_dodge_offset * (-1 if is_dodging_left else 1))
	
	if elapsed_dodge_time > max_dodge_time:
		is_dodging = false
		position.x = pre_dodge_position_x
		elapsed_dodge_time = 0
		play("idle")
		flip_h = false
		dodge_done.emit()
		dodge_cooldown_timer.start()
		waiting_dodge_cooldown = true

func check_dodge_start():

	if waiting_dodge_cooldown:
		return

	var left_pressed = Input.is_action_pressed("ui_left")
	var right_pressed = Input.is_action_pressed("ui_right")
	
	# check for starting dodges
	
	if left_pressed and not is_dodging:
		is_dodging = true
		is_dodging_left = true
		pre_dodge_position_x = position.x
		play("dodge")
		flip_h = false
		
	elif right_pressed and not is_dodging:
		is_dodging = true
		is_dodging_left = false
		pre_dodge_position_x = position.x
		play("dodge")
		flip_h = true

func _process(delta: float) -> void:
	
	if not is_fighting:
		return

	if is_stunned and not is_blocking:
		
		play("hit")
		
		if Input.is_action_pressed("x") or Input.is_action_pressed("z") or Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right"):
			
			if struggle_tween and struggle_tween.is_running():
				struggle_tween.kill()
			
			struggle_tween = create_tween()
			struggle_tween.tween_property(self, "position", position + (Vector2(randf_range(-1,1), randf_range(-1,1)) * max_struggle_offset), 0.2)
			struggle_tween.tween_property(self, "position", starting_position, 0.2)
		
		return
	
	if is_dodging:
		elapsed_dodge_time += delta
		do_dodge()
		check_dodge_start()
		return
	
	var punch_pressed = Input.is_action_pressed("x")
	var up_pressed = Input.is_action_pressed("ui_up")
	is_blocking = Input.is_action_pressed("z")
	
	if is_punching:
		return
	
	if punch_cool_down and not(punch_pressed):
		punch_cool_down = false
	elif punch_cool_down:
		return
	
	if is_blocking:
		play("block")
		return
	
	elif punch_pressed and not is_punching:
		
		is_punching = true
		var punch_type
		
		if up_pressed:
			play("upper_punch")
			punch_type = FightManager.PunchType.UpperCut
		else:
			play("lower_punch")
			punch_type = FightManager.PunchType.Regular
		
		var tween = create_tween()
		tween.tween_property(self, "position:y", starting_position.y - max_punch_offset, 0.4)
		tween.tween_callback(play.bind("idle"))
		tween.parallel().tween_callback(fight_manager.punch_enemy.bind(punch_type))
		tween.tween_property(self, "position:y", starting_position.y, 0.1)
		tween.tween_property(self, "is_punching", false, 0)
		tween.parallel().tween_callback(punch_done.emit)
		tween.parallel().tween_property(self, "punch_cool_down", true, 0)
		
		return
		
	else:
		play("idle")
	
	check_dodge_start()

func _on_dodge_cooldown_timeout() -> void:
	waiting_dodge_cooldown = false
