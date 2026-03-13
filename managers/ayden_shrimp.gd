extends Manager
class_name ayden_shrimp_manager

func _ready() -> void:
	total_games = 3

func select_next_game(games_done):

	match games_done:
		0:
			scene_file = "res://encounters/musical_shrimp/rhythm.tscn"
			minigame_name = "Krill Claps!"
			minigame_description = "Match the beats with 'Space'!"
		1:
			scene_file = "res://encounters/musical_shrimp/xylophone.tscn"
			minigame_name = "Play Xylophone!"
			minigame_description = "Play the notes Guitar Hero style (use 'a', 's', 'k', and 'l')!"
		2:
			scene_file = "res://encounters/musical_shrimp/guitar.tscn"
			minigame_name = "Play Guitar!"
			minigame_description = "Play the notes Guitar Hero style (use 'a', 's', 'k', and 'l')!"
		
	minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.AYDEN] > games_done