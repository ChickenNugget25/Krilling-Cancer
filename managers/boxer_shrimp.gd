extends Manager
class_name boxer_shrimp_manager

func _ready() -> void:
	scene_file = "res://encounters/boxer_shrimp.tscn"
	total_games = 3
	minigame_name = "Seafood Boil!"
	minigame_description = "Beat up on various underwater creatures! Use 'x' to punch, 'x + up' to hit an uppercut, 'left/right' to dodge, and 'z' to block!"
	specific_games = [1,2]

func select_next_game(games_done):

	match games_done:
		0:
			Autoload.store_params({"fighter_scene": "res://objects/boxer_shrimp/mussel.tscn"})
		1:
			Autoload.store_params({"fighter_scene": "res://objects/boxer_shrimp/crab.tscn"})
		2:
			Autoload.store_params({"fighter_scene": "res://objects/boxer_shrimp/shrimp.tscn"})
	
	minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.BOXER] > games_done
