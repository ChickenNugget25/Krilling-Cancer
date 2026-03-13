extends Manager
class_name shrimp_fried_rice_manager

func _ready() -> void:
	# scene_file_path = "res://encounters/shrimp-fried-rice.tscn"
	total_games = 3
	specific_games = [0,1]

func select_next_game(games_done):
	
	match games_done:
		0:
			minigame_name = "Chop Veggies!"
			minigame_description = "Try to chop the vegetables perfectly in half! Use 'Space' to chop!"
			scene_file = "res://encounters/shrimp_fried_rice/chopping.tscn"
		1:
			minigame_name = "Toss The Dish!"
			minigame_description = "Use 'WASD' to move your pan around! Hit it against the top of the stovetop to toss it's contents!"
			scene_file = "res://encounters/shrimp_fried_rice/tossing.tscn"
		2:
			minigame_name = "Uh.. I'm Not Sure.."
			minigame_description = "We're not sure what this one is.. Good luck!"
			scene_file = "res://encounters/shrimp_fried_rice/rant.tscn"
	
	minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.FRIED_RICE] > games_done
