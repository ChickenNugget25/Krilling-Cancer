extends Sprite2D

@export var curve : Curve
@onready var scene_width = ProjectSettings.get_setting("display/window/size/viewport_width")

var start_x : float
var end_x : float
var is_running : bool = false
var elapsed_time : float = 0
@export var total_time : float = 1.5

var going_left : bool = true

signal sliced

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		is_running = false
		sliced.emit()

func _ready():
	_move_back_n_forth()

func _process(delta: float) -> void:
	
	if not is_running:
		return
	
	elapsed_time += delta

	var difference = end_x - start_x
	position.x = start_x + curve.sample(elapsed_time / total_time) * difference

	if elapsed_time >= total_time:
		_do_next()

func _move_back_n_forth():
	
	is_running = true
	going_left = false
	
	_do_next()

func _do_next():

	going_left = not going_left
	var width = texture.get_width()
	elapsed_time = 0

	if going_left:
		end_x = width
		start_x = scene_width - width
	else:
		end_x = scene_width - width
		start_x = width
