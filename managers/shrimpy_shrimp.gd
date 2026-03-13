extends Manager
class_name shrimpy_shrimp_manager

func _ready() -> void:
	scene_file = "res://encounters/shrimpy_shrimp.tscn"
	total_games = 3

func select_next_game(games_done):

	print("games done:", games_done)

	var is_math : bool = false
	var is_history : bool = false

	match games_done:
		0:
			minigame_name = "Krilling Cancer Teaches Typing!"
			minigame_description = "Type the different phrases that show up on screen! (case-insensitive)"
		1:
			is_math = true
			minigame_name = "Krilling Cancer Teaches Math!"
			minigame_description = "Type the solutions to the different math equations that show up on screen!"
		2:
			is_history = true
			minigame_name = "Krilling Cancer Teaches History!"
			minigame_description = "Type the names of the different historical figures that show up on screen!"
	
	Autoload.store_params({"is_math": is_math, "is_history": is_history})
	minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.SHRIMPY] > games_done
