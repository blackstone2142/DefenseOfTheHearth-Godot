extends Node

class_name GameManager

var card_library: Dictionary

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
