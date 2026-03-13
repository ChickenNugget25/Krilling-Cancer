extends Minigame
class_name shrimp_fried_rice_minigame

const veggies_path = "res://sprites/shrimp_fried_rice/veggies/"
const PERCENT_CUT_AT : float = 0.0

@export var health : int = 5
@export var correct_needed : int = 7
@export var percent_leeway : float = 0.1

@onready var knife : Node2D = $Knife
@onready var veggie : Node2D = $Veggie

@onready var knife_swung_sound : AudioStreamPlayer = $AudioStreamPlayer

const pitch_high = 1.2
const pitch_low = 0.9

var things_correct : int = 0

func _ready():
	knife.sliced.connect(_do)
	next_veggie()

func next_veggie():
	
	veggie.material.set_shader_parameter("percent_total_cut", 0)
	
	var file = Autoload.random_file_from_folder(veggies_path)
	
	knife.position.y = 307.0
	knife.show()
	veggie.texture = file
	knife._move_back_n_forth()

func fix(x):
	veggie.material.set_shader_parameter("percent_total_cut", x)

func _do():
	
	# calculate % off (pos == pos = 0%)
	
	var difference = abs(knife.position.x - veggie.position.x)
	
	var percent_off = difference / veggie.texture.get_width()
	
	veggie.material.set_shader_parameter("percent_cut_at", ((veggie.texture.get_width() / 2) + (knife.position.x - veggie.position.x)) / veggie.texture.get_width())
	
	knife_swung_sound.pitch_scale = randf_range(pitch_low, pitch_high)
	knife_swung_sound.play()
	var tween = create_tween()
	tween.tween_method(fix, 0.0, 1.0, 0.45)
	tween.parallel().tween_property(knife, "position:y", 503.0, 0.45)
	tween.tween_interval(0.2)
	tween.tween_callback(knife.hide)
	tween.tween_callback(counts_or_not.bind(percent_off))

func counts_or_not(x):
	
	if x <= percent_leeway:
		
		things_correct += 1
		Autoload.play_good_sfx()
		
		if things_correct >= correct_needed:
			Autoload.minigame_finished()
			return
		
		next_veggie()

	else:
		health -= 1
		
		if health < 0:
			Autoload._take_damage(true)
			return
		
		Autoload._take_damage(false, next_veggie)
