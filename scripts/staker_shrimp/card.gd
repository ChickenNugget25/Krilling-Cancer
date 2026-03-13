extends Panel
class_name Card

var rank : int
var suit : int

@onready var labels = [$MarginContainer/Label, $MarginContainer2/Label]
@onready var control = $Control

var is_player_card : bool = false

signal update_me

const suits_to_texture = ["club", "spade", "diamond", "heart"]

const green = Color(0, 1, 41.0 / 255.0)
const blue = Color(81.0 / 255.0, 94 / 255.0, 1)

const suits_to_color = [blue, blue, green, green]

func update(styleBox : StyleBox, is_hidden : bool):
	
	if is_hidden:
		for i in labels:
			i.hide()
	else:
		for i in labels:
			i.show()
			
			var child = control.get_child(rank - 2)
			child.show()
	
	add_theme_stylebox_override("panel", styleBox)

func _set_rank_suit(rrank, ssuit):
	rank = rrank
	suit = ssuit
	
	var child = control.get_child(rank - 2)
	if rank <= BlackJack.Rank.TEN and suit != 3:
		var texture = load("res://sprites/staker_shrimp/%s.PNG" % suits_to_texture[suit])
		
		for c in child.get_children():
			c.texture = texture
		
	else:
		child.modulate = suits_to_color[suit]
	
	for i in labels:
		
		if rank == BlackJack.Rank.JACK:
			i.text = "J"
		elif rank == BlackJack.Rank.QUEEN:
			i.text = "Q"
		elif rank == BlackJack.Rank.KING:
			i.text = "K"
		elif rank == BlackJack.Rank.ACE:
			i.text = "A"
		else:
			i.text = str(rank)

func _on_gui_input(event: InputEvent) -> void:
	
	if not is_player_card:
		return
	
	if event is InputEventMouseButton and event.is_released() and event.button_index == MOUSE_BUTTON_LEFT:
		update_me.emit()
