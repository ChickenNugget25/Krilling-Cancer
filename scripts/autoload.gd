extends Node

@export var individual : bool = true

const buffer_scene = "res://buffer.tscn"
const SAVE_FILE = "user://krillingcancer.sv"

var shrimp_found : Array = []
# var shrimp_filenames : Array[String] = ["shrimpy_shrimp", "ayden_shrimp", "fried_shrimp", "shrimpina", "shrimp_fried_rice", "ddr_shrimp", "staker_shrimp", "boxer_shrimp", "jumbo_shrimp"]
var shrimp_filenames : Array[String] = ["shrimpy_shrimp", "ayden_shrimp", "fried_shrimp", "shrimpina", "shrimp_fried_rice", "ddr_shrimp", "staker_shrimp", "boxer_shrimp"]
var shrimp_encounters : Array = []

var current_shrimp : int

var next_scene_file : String
var minigame_name : String
var minigame_description : String
var minigame_has_happened : bool

# var minigame_index : int

var scene_root : Node
var iter : float = 0
var money : int = 1000

var params : Dictionary

enum Shrimps {
	SHRIMPY,
	AYDEN,
	FRIED,
	SHRIMPINA,
	FRIED_RICE,
	DDR,
	STAKER,
	BOXER
}

var good_sfx : AudioStreamPlayer
var bad_sfx : AudioStreamPlayer

func _ready() -> void:

	good_sfx = AudioStreamPlayer.new()
	bad_sfx = AudioStreamPlayer.new()

	add_child(good_sfx)
	add_child(bad_sfx)

	var good = load("res://sounds/ui/Good.wav")
	var bad = load("res://sounds/ui/Bad.wav")

	good_sfx.stream = good
	bad_sfx.stream = bad

	load_save_data()

	# for i in range(len(shrimp_filenames)):
	# 	shrimp_found.append(false)
	# 	shrimp_encounters.append(0)
	
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == :
		save_save_data()

func _process(delta: float) -> void:
	
	if scene_root:
		iter += delta * 28
		scene_root.position.x += sin(iter)
		scene_root.position.y -= cos(iter)

func _take_damage(dead : bool = false, cb : Callable = cos, scene_root = null, play_sound : bool = true) -> void:

	if not scene_root:
		scene_root = get_parent().get_child(1)
	
	if play_sound:
		play_bad_sfx()
	
	iter = 0
	var tween = create_tween()
	
	tween.tween_property(scene_root, "modulate", Color(1, 0, 0, 1), 0.25)
	tween.tween_property(scene_root, "modulate", Color(1, 1, 1, 1), 0.25)
	tween.tween_callback(set.bind("scene_root", null))
	tween.tween_callback(scene_root.set.bind("position", Vector2.ZERO))
	
	if cb != cos:
		tween.tween_callback(cb)

	if dead:
		tween.tween_callback(get_tree().change_scene_to_file.bind("res://game-over.tscn"))

# really should be minigame won, but wtv
func minigame_finished():

	shrimp_encounters[current_shrimp] += 1

	if individual:
		get_tree().change_scene_to_file("res://fish.tscn")
	else:
		create_manager()
	
func create_manager():
	var filename = shrimp_filenames[current_shrimp]
	var manager = Node.new()
	var script = load("res://managers/%s.gd" % filename)
	manager.set_script(script)
	add_child(manager)
	manager.next_game(shrimp_encounters[current_shrimp])

	next_scene_file = manager.scene_file
	minigame_name = manager.minigame_name
	minigame_description = manager.minigame_description
	minigame_has_happened = manager.minigame_has_happened
	
	print(minigame_name)
	print(minigame_description)
	print(minigame_has_happened)
	print(next_scene_file)

	manager.queue_free()

	get_tree().change_scene_to_file(buffer_scene)
	#
	#await get_tree().process_frame
	#
	#var buffer = get_node("../Buffer")
#
	#await buffer.ready
	#buffer.initiate(minigame_name, minigame_description, current_shrimp)

func shrimp_caught():
	shrimp_found[current_shrimp] = true
	get_tree().change_scene_to_file("res://fish.tscn")

func store_params(pparams):
	params = pparams

func get_params(minigame : Minigame):
	for i in params:
		minigame.set(i, params[i])

func random_file_from_folder(folder : String, n : int= 1):
	
	var dir = DirAccess.open(folder)
	
	var files = dir.get_files()
	var r_files = []
	
	for i in range(n):
		var file = files[randi_range(0, len(files) - 1)]
		
		if file.ends_with(".import"):
			file = file.replace(".import", "")
		
		r_files.append(load(folder + file))
	
	if n == 1:
		return r_files[0]
	
	return r_files

func play_good_sfx():
	good_sfx.play()

func play_bad_sfx():
	bad_sfx.play()

func pause_game():
	get_tree().paused = true

func unpause_game():
	get_tree().paused = false

func next_scene():
	get_tree().change_scene_to_file(next_scene_file)

func reset_save_data() -> void:

	shrimp_found.clear()
	shrimp_encounters.clear()

	for i in range(len(shrimp_filenames)):
		shrimp_found.append(false)
		shrimp_encounters.append(0)

func load_save_data() -> void:
	
	if not FileAccess.file_exists(SAVE_FILE):
		reset_save_data()
		return
	
	var file = FileAccess.open(SAVE_FILE, FileAccess.READ)

	var data = JSON.parse_string(file.get_as_text())

	shrimp_found = data["found"]
	shrimp_encounters = data["encounters"]

	for i in range(len(shrimp_encounters)):
		shrimp_encounters[i] = int(shrimp_encounters[i])

func save_save_data() -> void:
	
	var file = FileAccess.open(SAVE_FILE, FileAccess.WRITE)

	file.store_string(JSON.stringify({"found": shrimp_found, "encounters": shrimp_encounters}))
	
	file.close()
