extends Minigame
class_name FightManager

# @onready var fighter : AnimatedSprite2D = $Crab
@export var fighter_scene : String = "res://objects/boxer_shrimp/crab.tscn"
var fighter : AnimatedSprite2D
@onready var protag : AnimatedSprite2D = $Protag
@onready var enemy_parent = $EnemyParent

@export var max_deviance : float = 30.0
@export var max_deviance_uppercut : float = 45.0

@export var block_percent : float = 0.4

@onready var enemy_health : ProgressBar = $CanvasLayer/MarginContainer/EnemyHealthBar
@onready var player_health : ProgressBar = $CanvasLayer/MarginContainer2/PlayerHealthBar

@onready var player_counter_timer : Timer = $PlayerCounterTimer
@onready var enemy_counter_timer : Timer = $EnemyCounterTimer

@onready var scene_width : float = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var scene_height : float = ProjectSettings.get_setting("display/window/size/viewport_height")

@onready var blocking_punch : AudioStreamPlayer = $blockingpunch
@onready var punch_hits : AudioStreamPlayer = $punchhits
@onready var crowd_cheer : AudioStreamPlayer = $crowdcheer
@onready var fight_over : AudioStreamPlayer = $fight_over
@onready var player_cheer : AudioStreamPlayer = $player_cheer
@onready var player_death : AudioStreamPlayer = $player_death
@onready var punch_misses : AudioStreamPlayer = $punch_misses

var player_can_counter : bool = false
var enemy_can_counter : bool = false

signal interaction
signal enemy_has_counter

enum PunchType {
	UpperCut,
	Regular
}

func _ready() -> void:
	super()
	
	fight_over.play()
	
	fighter = load(fighter_scene).instantiate()
	fighter.position = Vector2(scene_width, scene_height) / 2.0
	enemy_parent.add_child(fighter)

func punch_missed():
	punch_misses.play()

func punch_player():
	
	# maybe add something where the player / enemy needs to be a certain % into the dodge for it to count.

	# if protag.is_dodging:
		
	# 	if protag.is_dodging_left and not(is_punching_left):
	# 		player_can_counter = true
	# 		player_counter_timer.start()
	# 		return

	# 	elif not(protag.is_dodging_left) and is_punching_left:
	# 		player_can_counter = true
	# 		player_counter_timer.start()
	# 		return
	
	if protag.is_blocking:
		blocking_punch.play()
		protag.health -= fighter.attack * block_percent
	else:
		punch_hits.play()
		protag.health -= fighter.attack
	
	if protag.health <= 0:
		
		protag.play("hit")
		protag.is_stunned = true
		player_health.value = 0
		
		player_death.play()
		fight_over.play()
		
		# Autoload.play_bad_sfx()
		fighter.on_win()
		await fighter.cheer_done
		Autoload._take_damage(true, cos, null, false)
		return
	
	Autoload._take_damage()
	
	player_health.value = protag.health
	
	protag.got_hit()
	give_knockback(protag, 1)

func punch_enemy(type_of_punch : int = PunchType.Regular):
	
	if fighter.is_dodging:
		punch_missed()
		enemy_has_counter.emit()
		enemy_can_counter = true
		enemy_counter_timer.start()
		return
	
	fighter.got_hit(type_of_punch, player_can_counter, protag.attack)
	
	if "is_blocking" in fighter:
		
		if fighter.is_blocking:
			blocking_punch.play()
		else:
			punch_hits.play()
		
	else:
		if fighter.is_blocking_up or fighter.is_blocking_down:
			blocking_punch.play()
		else:
			punch_hits.play()

	# if (type_of_punch == PunchType.UpperCut and fighter.is_blocking_up) or (type_of_punch == PunchType.Regular and fighter.is_blocking_down):
		
	# 	if player_can_counter:
	# 		fighter.health -= protag.attack * block_percent / (fighter.defense * 0.5)
	# 	else:
	# 		fighter.health -= (protag.attack * block_percent) / fighter.defense
	# else:
	# 	if player_can_counter:
	# 		fighter.health -= protag.attack / (fighter.defense * 0.5)
	# 	else:
	# 		fighter.health -= protag.attack / fighter.defense
	
	enemy_health.value = fighter.health

	if fighter.health <= 0:
		player_cheer.play()
		fight_over.play()
		protag.is_fighting = false
		fighter.is_fighting = false
		crowd_cheer.play()
		fighter.tween.kill()
		protag.play("celebrate")
		fighter.play("defeated")
		give_knockback(fighter, -1, type_of_punch == PunchType.UpperCut)
		
		await get_tree().create_timer(1).timeout
		
		await interaction
		Autoload.minigame_finished()
		return

	# fighter.got_hit(type_of_punch)
	give_knockback(fighter, -1, type_of_punch == PunchType.UpperCut)

func give_knockback(obj, direction, is_upper_cut : bool = false):

	var tween = create_tween()
	var deviance = Vector2(randf_range(-1, 1) * max_deviance, direction)

	if is_upper_cut:
		deviance.y *= randf() * max_deviance_uppercut
	else:
		deviance.y *= randf() * max_deviance
	
	tween.tween_property(obj, "position", obj.starting_position + deviance, 0.1)
	tween.tween_property(obj, "position", obj.starting_position, 0.1)
	tween.tween_property(obj, "is_tweening", false, 0)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interaction.emit()

func _enemy_counter_timer_timeout() -> void:
	enemy_can_counter = false

func _player_counter_timer_timeout() -> void:
	player_can_counter = false
