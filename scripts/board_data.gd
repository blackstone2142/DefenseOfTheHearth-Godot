extends RefCounted

class_name BoardData

var pockets: Dictionary = {}

const PATH_TILES : Array = ["P1","P2","P3","P4","P5"]
const BUILDING_TILES: Array = ["B1","B2","B3","B4","B5"]

func _init() -> void:
	var domain := Pocket.new()
	domain.setup(1,[],[],["Domain"])
	pockets["Domain"] = domain
	
	var hero := Pocket.new()
	hero.setup(1,[],[],["Hero","Class"])
	pockets["Hero"] = hero
	
	var hearth := Pocket.new()
	hearth.setup(4,[],[],["Hearth","Unit"])
	pockets["Hearth"] = hearth
	
	var portal := Pocket.new()
	portal.setup(4,[],[],["Portal","Creature","Exotic Creature"])
	pockets["Portal"] = portal
	
	for item in PATH_TILES:
		var tile := Pocket.new()
		var tile_type: Array = []
		var tile_superType: Array = ["Creature","Exotic Creature","Unit"]
		var tile_subType: Array = []
		var tile_type_blocked: Array = []
		var tile_superType_blocked: Array = []
		var tile_subType_blocked: Array = []
		tile.setup(3,tile_type,tile_type_blocked,tile_superType,tile_superType_blocked,tile_subType,tile_subType_blocked)
		pockets[item] = tile
		var sub1 := Pocket.new()
		sub1.setup(1,[],[],["Skill"],[],["Trap"])
		sub1.tokens_count = true
		pockets[item+" Sub1"] = sub1

	for item in BUILDING_TILES:
		var tile := Pocket.new()
		var tile_type: Array = []
		var tile_superType: Array = ["Building","Unique Building"]
		var tile_subType: Array = []
		var tile_type_blocked: Array = []
		var tile_superType_blocked: Array = []
		var tile_subType_blocked: Array = []
		tile.setup(1,tile_type,tile_type_blocked,tile_superType,tile_superType_blocked,tile_subType,tile_subType_blocked)
		pockets[item] = tile
		
	var support_tiles: Array = ["S1","S2"]
	for item in support_tiles:
		var tile := Pocket.new()
		var tile_type: Array = []
		var tile_superType: Array = ["Building","Unique Building"]
		var tile_subType: Array = []
		var tile_type_blocked: Array = []
		var tile_superType_blocked: Array = []
		var tile_subType_blocked: Array = ["Tower"]
		tile.setup(1,tile_type,tile_type_blocked,tile_superType,tile_superType_blocked,tile_subType,tile_subType_blocked)
		pockets[item] = tile
	
	var creature_deck := Pocket.new()
	creature_deck.setup(Pocket.UNCAPPED,["Breacher"])
	pockets["Creature Deck"] = creature_deck
	
	var creature_discard := Pocket.new()
	creature_discard.setup(Pocket.UNCAPPED,["Breacher"])
	pockets["Creature Discard"] = creature_discard
	
	var supply_deck := Pocket.new()
	supply_deck.setup(Pocket.UNCAPPED,["Supply"])
	pockets["Supply Deck"] = supply_deck
	
	var supply_discard := Pocket.new()
	supply_discard.setup(Pocket.UNCAPPED,["Supply"])
	pockets["Supply Discard"] = supply_discard

func get_pocket(zone_name: String) -> Pocket:
	return pockets[zone_name]

func get_sub_pocket(tile_name: String) -> Pocket:
	return pockets[tile_name+" Sub1"]
