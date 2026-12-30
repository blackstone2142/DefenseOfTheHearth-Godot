extends Node

class_name GameManager

var card_library: Dictionary
var players: Dictionary

const DISCARD_FOR := {"Supply": "Supply Discard", "Breacher": "Creature Discard"}

func move_top(from_pocket: Pocket, to_pocket: Pocket) -> bool:
	var top_id: String = from_pocket.peek_top()
	if top_id == "":
		return false
	var card: Dictionary = card_library[top_id]
	if not to_pocket.can_add(card):
		return false
	var card_owner = from_pocket.peek_owner()
	from_pocket.draw_top()
	to_pocket.add_card(card, card_owner)
	return true

func place_card(player: Player, zone_name: String, card: Dictionary, owner_id: int) -> bool:
	if card["subType"] == "Trap" and zone_name in BoardData.PATH_TILES:
		return _replace_card(player.board.get_sub_pocket(zone_name), card, owner_id)
	if zone_name == "Domain":
		return _replace_card(player.board.get_pocket(zone_name), card, owner_id)
	if card["subType"] == "Augment" or card["superType"] == "Class":
		return _attach_card(player.board.get_pocket(zone_name),card,owner_id)
	return player.board.get_pocket(zone_name).add_card(card, owner_id)

func _replace_card(pocket: Pocket, card: Dictionary, owner_id: int) -> bool:
	if pocket.peek_top() != "" and pocket.accepts_card(card):
		var old_owner := pocket.peek_owner()
		var top_id := pocket.draw_top()
		var old_card: Dictionary = card_library[top_id]
		var old_type: String = old_card["type"]
		players[old_owner].board.get_pocket(DISCARD_FOR[old_type]).add_card(card_library[top_id], old_owner)
		_void_tokens(players[old_owner])
		return pocket.add_card(card, owner_id)
	return pocket.add_card(card, owner_id)

func _attach_card(pocket: Pocket, card: Dictionary, owner_id: int) -> bool:
	# 1. Get the top card's backpack, in a variable called backpack
	var backpack := pocket.peek_attached()
	# 2. If backpack is null, there's nothing to attach to: return false
	if backpack == null:
		return false
	# 3. Add the card to the backpack, and return the answer
	return backpack.add_card(card,owner_id)

func _void_tokens(player: Player) -> void:
	for item in DISCARD_FOR.values():
		player.board.get_pocket(item).remove_tokens()
