extends Manager
class_name shrimpina_manager

func _ready() -> void:
    total_games = 3
    minigame_name = "Talk To Shrimpina!"
    minigame_description = "Try to woo her with your innate charisma! She's a bit.. Eccentric, so not everything you think might work will work.. You'll figure it out, good luck!"
    do_rng_when_done = false

func select_next_game(games_done):

    print("games done:", games_done)

    match games_done:
        0:
            scene_file = "res://encounters/shrimpina/school.tscn"
            # Autoload.store_params({"json_path": "res://"}
        1:
            scene_file = "res://encounters/shrimpina/dinner.tscn"
            Autoload.store_params({"json_path": "res://text_json/shrimpina/dinner.json"})
        2:
            scene_file = "res://encounters/shrimpina/wedding.tscn"
            Autoload.store_params({"json_path": "res://text_json/shrimpina/wedding.json"})
    
    minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.SHRIMPINA] > games_done