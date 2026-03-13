extends Node2D

@onready var timer : Timer = $Timer

@onready var bullet_spawners : Array[Node2D] = [$bullet_spawner, $bullet_spawner2, $bullet_spawner3, $bullet_spawner4, $bullet_spawner5, $bullet_spawner6, $bullet_spawner7, $bullet_spawner8]

var health = 5
@export var waves_needed = 50
var waves_survived = -1

var waves = [
	[0, 0, 0, 0, 1, 1, 1, 1],
	[1, 1, 1, 1, 0, 0, 0, 0],
	[0.25, 0.5, 0.75, 0, 0, 0.75, 0.5],
	[0, 0.25, 0.5, 0.75, 0.75, 0.5, 0.25, 0],
	[0, 0.75, 0.5, 0.25, 0.75, 0.5, 0.25, 0],
	[1, 0.75, 0.5, 0, 0, 0.5, 0.75, 1]
]

func _ready() -> void:
	
	for i in bullet_spawners:
		i.wave_done.connect(_wave_done)
	
	_timeout()

func _wave_done():
	timer.start()

func _timeout():
	
	waves_survived += 1
	
	if waves_survived > waves_needed:
		Autoload.minigame_finished()
		return
	
	var wave = waves[randi_range(0, len(waves) - 1)]
	
	for i in range(len(wave)):
		
		if wave[i] == 0:
			bullet_spawners[i].is_disabled = true
			continue
		
		bullet_spawners[i].is_disabled = false
		bullet_spawners[i].delay = wave[i]

func _on_collision(area: Area2D) -> void:
	area.queue_free()
	health -= 1
	
	if health < 0:
		Autoload._take_damage(true)
		return
	
	Autoload._take_damage()
