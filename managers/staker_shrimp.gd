extends Manager
class_name staker_shrimp_manager

func _ready() -> void:
	scene_file = "res://encounters/staker_shrimp.tscn"
	total_games = 1
	minigame_name = "BlackJack!"
	minigame_description = "Get as close to (but not over) 21 as possible (Aces count for 11 or 1, face cards count for 10)! Your cards are dealt face down, click on them to reveal them! The Staker Shrimp will only go with you if you have at least $2000, so get to betting!!"

func select_next_game(games_done):
	minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.STAKER] > 0