extends Manager
class_name ddr_shrimp_manager

func _ready() -> void:
    scene_file = "res://encounters/ddr_shrimp.tscn"
    total_games = 3
    minigame_name = "Shrimp Shake!"
    minigame_description = "Press combinations of buttons to hit the correct dance move! Try to time it correctly!"
    do_rng_when_done = false

func select_next_game(games_done):

    print("games done:", games_done)

    match games_done:
        0:
            Autoload.store_params({"max_codes": 4})
        1:
            Autoload.store_params({"max_codes": 8, "min_codes": 4, "score_needed": 1000})
        2:
            Autoload.store_params({"max_codes": 16, "min_codes": 4, "score_needed": 1500})
    
    minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.DDR] > games_done