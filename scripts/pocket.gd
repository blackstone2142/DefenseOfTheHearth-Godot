extends RefCounted

class_name Pocket

const UNCAPPED := -1

var cards: Array = []
var cap: int
var allowed_types: Array = []
var blocked_types: Array = []
var allowed_supertypes: Array = []
var blocked_supertypes: Array = []
var allowed_subtypes: Array = []
var blocked_subtypes: Array = []
var tokens_count: bool = false


func setup(new_cap: int, new_types: Array = [], new_blocked_types: Array = [], new_supertypes: Array = [], new_blocked_supertypes: Array = [], new_subtypes: Array = [], new_blocked_subtypes: Array = []) -> void:
	cap = new_cap
	allowed_types = new_types
	blocked_types = new_blocked_types
	allowed_supertypes = new_supertypes
	blocked_supertypes = new_blocked_supertypes
	allowed_subtypes = new_subtypes
	blocked_subtypes = new_blocked_subtypes

func is_full() -> bool:
	if cap == UNCAPPED:
		return false
	var count := 0
	for item in cards:
		if not item["isToken"] or tokens_count:
			count+= 1
	return count >= cap

func accepts_card(card: Dictionary) -> bool:
	if card.get("type","") in blocked_types:
		return false
	if card.get("superType","") in blocked_supertypes:
		return false
	if card.get("subType","") in blocked_subtypes:
		return false
	if not allowed_types.is_empty() and not card.get("type","") in allowed_types:
		return false
	if not allowed_supertypes.is_empty() and not card.get("superType","") in allowed_supertypes:
		return false
	if not allowed_subtypes.is_empty() and not card.get("subType","") in allowed_subtypes:
		return false
	return true

func can_add(card: Dictionary) -> bool:
	if card["isToken"] and not tokens_count:
		return accepts_card(card)
	return not is_full() and accepts_card(card)

func add_card(card: Dictionary, owner_id : int) -> bool:
	if not can_add(card):
		return false
	var entry := {"id": card["id"], "isToken": card["isToken"], "owner": owner_id, "attached": _make_attached(card)}
	cards.append(entry)
	return true

func _make_attached(card: Dictionary) -> Pocket:
	var attached := Pocket.new()
	if card["superType"] in ["Building","Unique Building"]:
		attached.setup(1,[],[],["Skill"],[],["Augment"])
	if card["superType"] == "Hero":
		attached.setup(UNCAPPED,[],[],["Class"])
	return attached

func remove_card(card_id: String) -> bool:
	for i in cards.size():
		if cards[i]["id"] == card_id:
			cards.remove_at(i)
			return true
	return false

func shuffle() -> void:
	cards.shuffle()

func draw_top() -> String:
	if cards.is_empty():
		return ""
	var top_card: Dictionary = cards.pop_front()
	return top_card["id"]

func peek_top() -> String:
	if cards.is_empty():
		return ""
	return cards[0]["id"]

func peek_owner() -> int:
	if cards.is_empty():
		return 0
	return cards[0]["owner"]

func peek_attached() -> Pocket:
	if cards.is_empty():
		return null
	return cards[0]["attached"]

func remove_tokens() -> void:
	var kept : Array = []
	for item in cards:
		if not item["isToken"]:
			kept.append(item)
	cards = kept
