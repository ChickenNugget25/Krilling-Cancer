extends Manager
class_name fried_shrimp_manager

func _ready() -> void:
    total_games = 3

func select_next_game(games_done):

    match games_done:
        0:
            minigame_name = "Shrimp Shooter!"
            minigame_description = "Click to shoot shrimp into people's mouths!! Don't let any mouths go unfed!"
            scene_file = "res://encounters/fried_shrimp/shootem.tscn"
        1:
            minigame_name = "Shrimp Suika!"
            minigame_description = "Pair up different types of shrimp! Use 'Space' to drop a shrimp! Don't let a shrimp go above the line!!"
            scene_file = "res://encounters/fried_shrimp/suika.tscn"
        2:
            minigame_name = "BULLET HELL"
            minigame_description = "DON'T GET HIT BY.. HIM.. USE 'WASD' OR 'ARROW KEYS' TO DODGE."
            scene_file = "res://encounters/fried_shrimp/bullet_hell.tscn"
    
    minigame_has_happened = Autoload.shrimp_encounters[Autoload.Shrimps.FRIED] > games_done