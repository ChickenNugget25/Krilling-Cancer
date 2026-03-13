extends Node
class_name Manager

var total_games : int
var scene_file : String
var minigame_name : String
var minigame_description : String
var minigame_has_happened : bool

var do_rng_when_done : bool = true
var specific_games : Array

func next_game(games_done):

	# if games_done >= total_games:
	# 	Autoload.shrimp_caught()
	# else:
	# 	select_next_game(games_done)
	# 	make_scene()

	if games_done >= total_games and do_rng_when_done:

		if specific_games:
			var index = specific_games[randi() % len(specific_games)]
			select_next_game(index)
			return

		var index = specific_games[randi_range(0, total_games - 1)]
		select_next_game(index)
	else:
		var index = min(games_done, total_games - 1)
		select_next_game(index)

func select_next_game(games_done):
	pass
