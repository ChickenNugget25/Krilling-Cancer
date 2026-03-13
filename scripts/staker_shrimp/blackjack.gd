extends Node2D
class_name BlackJack

@onready var card_scene = preload("res://objects/staker_shrimp/card.tscn")

@onready var hand : HBoxContainer = $CanvasLayer/Hand
@onready var shrimp_hand : HBoxContainer = $CanvasLayer/ShrimpHand

@onready var style_hidden = preload("res://objects/staker_shrimp/hidden.tres")
@onready var style_shown = preload("res://objects/staker_shrimp/shown.tres")

@onready var pot_money_label : Label = $CanvasLayer/VBoxContainer2/MarginContainer/HBoxContainer/PotMoney
@onready var player_money_label : Label = $CanvasLayer/VBoxContainer2/MarginContainer2/HBoxContainer/PlayerMoney

@onready var bust_label : Label = $CanvasLayer/Bust
@onready var lose_label : Label = $CanvasLayer/Lose
@onready var win_label : Label = $CanvasLayer/Win
@onready var tie_label : Label = $CanvasLayer/Tie
@onready var dealer_bust_label : Label = $CanvasLayer/DealerBust

@export var text_angle : float = 20
@export var text_font_size_add : float = 128

@onready var hit_me_button : Button = $CanvasLayer/VBoxContainer/MarginContainer/Button
@onready var stand_button : Button = $CanvasLayer/VBoxContainer/MarginContainer2/Button
@onready var raise_button : Button = $CanvasLayer/VBoxContainer/MarginContainer3/Button

@onready var dealer_timer : Timer = $Timer

@onready var player_score_label : Label = $CanvasLayer/PlayerScore
@onready var dealer_score_label : Label = $CanvasLayer/DealerScore

@onready var deck_top_card : Panel = $CanvasLayer/Deck/Panel4

@onready var money_given = $money_given
@onready var money_moved = $money_moved

var pot_money : int = 0
var game_over : bool = false
var can_raise : bool = true

var shrimp_done_drawing : bool = false

var games_left : int = 6

enum Rank {
	TWO = 2,
	THREE,
	FOUR,
	FIVE,
	SIX,
	SEVEN,
	EIGHT,
	NINE,
	TEN,
	JACK,
	QUEEN,
	KING,
	ACE
}

enum Suit {
	HEARTS,
	DIAMONDS,
	SPADES,
	CLUB
}

var deck : int = (2 ** 52) - 1
signal card_animations_done

func _ready() -> void:
	update_labels()
	reset_game()

func _input(event: InputEvent) -> void:
	if not game_over:
		return
	
	if event.is_action_released("interact"):
		reset_game()

func _calculate_hand(given_hand):
	
	var aces : int = 0
	var hand_sum : int = 0
	
	for i in given_hand.get_children():
		
		if (not is_instance_valid(i)) or (i.is_queued_for_deletion()):
			continue
		
		var rank = i.rank
		
		match rank:
			Rank.ACE:
				aces += 1
				hand_sum += 1
				continue
			Rank.JACK, Rank.QUEEN, Rank.KING:
				hand_sum += 10
			_:
				hand_sum += rank
	
	while aces and hand_sum < 21:
		aces -= 1
		
		if hand_sum + 10 > 21:
			break
		
		hand_sum += 10
	
	return hand_sum

func draw_card(player_hand : bool = true, shown : bool = false):
	
	var rand = 52
	
	while not ((1 << rand) & deck):
		rand = randi_range(0, 51)
	
	deck ^= (1 << rand)
	
	var rank = (rand % 13) + 2
	var suit = int(rand / 13)
	
	var card = card_scene.instantiate()
	var ghand : HBoxContainer
	
	if player_hand:
		ghand = hand
		hand.add_child(card)
		card.update_me.connect(_update_me.bind(card))
	else:
		ghand = shrimp_hand
		shrimp_hand.add_child(card)
	
	card.is_player_card = player_hand
	card._set_rank_suit(rank, suit)
	
	card.update(style_shown if shown else style_hidden, not shown)
	
	if card.size.x * ghand.get_child_count() > ghand.size.x:
		ghand.add_theme_constant_override("separation", -(((card.size.x * ghand.get_child_count()) - ghand.size.x) / (ghand.get_child_count() - 1)))
	
	card.hide()
	
	var fake_card : Control = card_scene.instantiate()
	
	add_child(fake_card)
	
	fake_card.custom_minimum_size = Vector2.ZERO
	
	fake_card.global_position = deck_top_card.global_position
	fake_card.size = deck_top_card.size / 2.0
	
	var card_pos = ghand.global_position
	print(ghand.get_theme_constant("separation"))
	card_pos.x += (card.size.x * (ghand.get_child_count() - 1)) - ((ghand.get_child_count() - 1) * ghand.get_theme_constant("separation"))
	
	var tween = create_tween()
	tween.tween_property(fake_card, "size", card.size, 1)
	tween.parallel().tween_property(fake_card, "global_position", card_pos, 1)
	tween.tween_callback(fake_card.queue_free)
	tween.parallel().tween_callback(card.show)
	tween.parallel().tween_callback(card_animations_done.emit)
	
	if player_hand:
		tween.tween_callback(_update_me.bind(card))
	
	await card_animations_done
	if _calculate_hand(ghand) > 21:
		_stand()
	
	update_labels()

func _hit_me() -> void:
	
	if dealer_timer.is_stopped():
		print("started")
		dealer_timer.start()
	
	if game_over:
		return
	
	if can_raise:
		can_raise = false
		raise_button.disabled = true
	
	draw_card()

func _stand() -> void:
	
	if game_over:
		return
	
	dealer_score_label.show()
	
	game_over = true
	hit_me_button.disabled = true
	stand_button.disabled = true
	raise_button.disabled = true
	
	while not shrimp_done_drawing:
		_dealer_timer_timeout()
	
	for i in shrimp_hand.get_children():
		i.update(style_shown, false)
	
	for i in hand.get_children():
		i.update(style_shown, false)
	
	var score = _calculate_hand(hand)
	var dealer_score = _calculate_hand(shrimp_hand)
	
	if dealer_score > 21:
		show_text(dealer_bust_label)
		Autoload.money += pot_money * 2
		money_given.play()
	
	elif score > 21:
		show_text(bust_label)
		Autoload._take_damage()
		pot_money = 0
	
	elif score > dealer_score:
		show_text(win_label)
		Autoload.money += pot_money * 2
		money_given.play()
		pot_money = 0
	
	elif score < dealer_score:
		show_text(lose_label)
		Autoload._take_damage()
		pot_money = 0
	
	elif score == dealer_score:
		show_text(tie_label)
		money_given.play()
		
		Autoload.money += pot_money
		pot_money = 0
	
	update_labels()
	
	#if Autoload.money <= 0:
		#Autoload.money = 1000
		#Autoload._take_damage(true)
		#return

func _raise() -> void:
	
	if game_over or not can_raise:
		return
	
	money_moved.play()
	
	Autoload.money -= 100
	pot_money += 100
	update_labels()

func update_labels() -> void:
	pot_money_label.text = "$%s" % pot_money
	player_money_label.text = "$%s" % Autoload.money
	
	player_score_label.text = str(_calculate_hand(hand))
	dealer_score_label.text = str(_calculate_hand(shrimp_hand))

func show_text(label : Label) -> void:
	
	label.rotation_degrees = text_angle * (-1 if randi_range(0, 1) else 1)
	
	var tween = create_tween()
	tween.tween_property(label.label_settings, "font_size", label.label_settings.font_size, 0.2)
	
	label.label_settings.font_size += text_font_size_add
	label.show()

func _update_me(card : Card) -> void:
	
	if game_over:
		return
	
	card.update(style_shown, false)

func reset_game() -> void:
	
	games_left -= 1
	
	if games_left <= 0:
		
		if Autoload.money >= 2000:
			Autoload.shrimp_found[Autoload.current_shrimp] = true
			Autoload.minigame_finished()
		else:
			Autoload.shrimp_found[Autoload.current_shrimp] = false
			get_tree().change_scene_to_file("res://game-over.tscn")
		return
	
	for i in hand.get_children():
		i.queue_free()
	
	for i in shrimp_hand.get_children():
		i.queue_free()
	
	bust_label.hide()
	lose_label.hide()
	win_label.hide()
	tie_label.hide()
	dealer_bust_label.hide()
	dealer_score_label.hide()
	
	game_over = false
	can_raise = true
	raise_button.disabled = false
	hit_me_button.disabled = false
	stand_button.disabled = false
	
	player_score_label.text = "0"
	dealer_score_label.text = "0"
	
	draw_card(true)
	await get_tree().create_timer(0.2).timeout
	draw_card(false, true)
	await get_tree().create_timer(0.2).timeout
	draw_card(true)
	await get_tree().create_timer(0.2).timeout
	draw_card(false)
	
	await card_animations_done
	
	hand.add_theme_constant_override("separation", 4)
	shrimp_hand.add_theme_constant_override("separation", 4)
	
	update_labels()

func _dealer_timer_timeout():
	
	# draw a card, do allat computing
	
	var hand_score = _calculate_hand(shrimp_hand)
	
	if hand_score <= 15:
		draw_card(false)
	else:
		shrimp_done_drawing = true
