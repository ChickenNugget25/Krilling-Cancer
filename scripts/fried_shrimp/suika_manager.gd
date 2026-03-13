extends Node2D

@onready var shrimp_scene = preload("res://objects/fried_shrimp/suika_shrimp.tscn")

@onready var scene_width = ProjectSettings.get_setting("display/window/size/viewport_width")
@onready var sprite2D : Sprite2D = $Sprite2D
@onready var cooldown_timer : Timer = $Timer
@onready var non_interact_timer : Timer = $non_interact_timer

@export var smallest_random : Shrimp = Shrimp.Shrimpy
@export var biggest_random : Shrimp = Shrimp.Ayden

@export var max_scale : float = 12

var can_spawn : bool = true

enum Shrimp {
	Shrimpy = 1,
	Ayden,
	Fried,
	Shrimpina,
	FriedRice,
	DDr,
	Staker,
	Boxer,
	Jumbo
}

var tween : Tween
var current_texture : Texture
var current_type : int

func create_new_held():

	current_type = randi_range(smallest_random, biggest_random)
	current_texture = load("res://sprites/ui/shrimp_icons/%s.png" % Autoload.shrimp_filenames[current_type - 1])

	sprite2D.texture = current_texture
	sprite2D.show()

	sprite2D.scale = (Vector2.ONE / 10.0) * ((max_scale * current_type) / 9.0)

func _input(event: InputEvent) -> void:
	
	if not can_spawn:
		return
	
	if event.is_action_pressed("interact"):
		tween.kill()
		sprite2D.hide()
		non_interact_timer.start()
		create_shrimp(current_type, sprite2D.position, current_texture)
		
		create_new_held()
		_go_back_and_forth()
		can_spawn = false
		cooldown_timer.start()
		await cooldown_timer.timeout
		can_spawn = true
		

func _ready() -> void:
	tween = create_tween()
	create_new_held()
	_go_back_and_forth()

func create_shrimp(type : int, pos : Vector2, texture : Texture = null) -> void:
	
	if type >= len(Autoload.shrimp_filenames):
		Autoload.minigame_finished()
		return
	
	if not texture:
		texture = load("res://sprites/ui/shrimp_icons/%s.png" % Autoload.shrimp_filenames[type - 1])
	
	var shrimp = shrimp_scene.instantiate()
	shrimp.position = pos

	# call_deferred("add_child", shrimp)
	call_deferred("fix", shrimp, type, texture)
	# add_child(shrimp)

	# shrimp.update(texture, type, (max_scale * type) / 9.0)

func fix(shrimp, type, texture):
	add_child(shrimp)
	shrimp.update(texture, type, (max_scale * type) / 9.0)

func interacted(shrimp1 : Node2D, shrimp2 : Node2D):

	var new_type = shrimp1.type + 1
	Autoload.play_good_sfx()

	var mid_point = Vector2(shrimp1.position.x + shrimp2.position.x, shrimp1.position.y + shrimp2.position.y) / 2.0

	shrimp1.queue_free()
	shrimp2.queue_free()

	create_shrimp(new_type, mid_point)

func _go_back_and_forth():

	var half_width = (sprite2D.texture.get_width() * sprite2D.scale.x) / 2.0

	sprite2D.position.x = scene_width - half_width
	
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite2D, "position:x", half_width, 2.0)
	tween.tween_property(sprite2D, "position:x", sprite2D.position.x, 2.0)
	tween.tween_callback(_go_back_and_forth)

func _on_area_2d_body_entered(body: Node2D) -> void:
	
	if not (body is RigidBody2D):
		return
	
	if non_interact_timer.is_stopped():
		Autoload._take_damage(true)
