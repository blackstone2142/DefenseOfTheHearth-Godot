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
	var backpack := pocket.peek_attached()
	if backpack == null:
		return false
	return backpack.add_card(card,owner_id)

func _void_tokens(player: Player) -> void:
	for item in DISCARD_FOR.values():
		player.board.get_pocket(item).remove_tokens()

func _destroy_top(pocket: Pocket) -> bool:
	# 1. If the pocket is empty, there's nothing to destroy: return false
	if pocket.peek_top() == "":
		return false
	# 2. Save the top card's owner, in a variable called old_owner
	var old_owner := pocket.peek_owner()
	# 3. Save the top card's backpack, in a variable called backpack
	var backpack := pocket.peek_attached()
	# 4. Draw the top card, and save its ID in a variable called top_id
	var top_id := pocket.draw_top()
	# 5. Send the destroyed card to its discard, using top_id and old_owner
	_send_to_discard(top_id,old_owner)
	# 6. Loop over the cards in the backpack, and send each one to its discard
	for item in backpack.cards:
		_send_to_discard(item["id"], item["owner"]) 
	return true

func _send_to_discard(card_id: String, owner_id: int) -> void:
	# 1. Look up the full card in card_library, in a variable called card
	var card : Dictionary = card_library[card_id]
	# 2. Use DISCARD_FOR and the card's type to get the discard's name,
	#    in a variable called discard_name
	var discard_name : String = DISCARD_FOR[card["type"]]
	# 3. Add the card to that discard on the owner's board
	players[owner_id].board.get_pocket(discard_name).add_card(card,owner_id)
	# 4. Void any tokens in the owner's discards
	_void_tokens(players[owner_id])
