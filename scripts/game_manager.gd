extends Node

class_name GameManager

var card_library: Dictionary
const DISCARD_FOR := {"Supply": "Supply Discard", "Breacher": "Creature Discard"}

func move_top(from_pocket: Pocket, to_pocket: Pocket) -> bool:
	var top_id: String = from_pocket.peek_top()
	if top_id == "":
		return false
	var card: Dictionary = card_library[top_id]
	if not to_pocket.can_add(card):
		return false
	from_pocket.draw_top()
	to_pocket.add_card(card)
	return true

func place_card(player: Player, zone_name: String, card: Dictionary) -> bool:
	if card["subType"] == "Trap" and zone_name in BoardData.PATH_TILES:
		return _replace_trap(player, zone_name, card)
	return player.board.get_pocket(zone_name).add_card(card)

func _replace_trap(player: Player, zone_name: String, card: Dictionary) -> bool:
	var sub := player.board.get_sub_pocket(zone_name)
	if sub.peek_top() != "" and sub.accepts_card(card):
		var top_id := sub.draw_top()
		var old_card: Dictionary = card_library[top_id]
		var old_type: String = old_card["type"]
		player.board.get_pocket(DISCARD_FOR[old_type]).add_card(card_library[top_id])
		_void_tokens(player)
		return sub.add_card(card)
	return sub.add_card(card)

func _void_tokens(player: Player) -> void:
	for item in DISCARD_FOR.values():
		player.board.get_pocket(item).remove_tokens()
