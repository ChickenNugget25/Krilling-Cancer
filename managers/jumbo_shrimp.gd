extends Manager
class_name jumbo_shrimp_manager

func _ready() -> void:
	total_games = 3

func select_next_game(games_done):

	match games_done:
		0:
			scene_file = "res://encounters/jumbo_shrimp/curl.tscn"
