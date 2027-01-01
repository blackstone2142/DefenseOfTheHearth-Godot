extends Node2D

const CARD_SCENE := preload("res://scenes/card.tscn")
const HAND_START := Vector2(170, 220)
const CARD_SPACING := 280.0
const ZONE_SCENE := preload("res://scenes/zone.tscn")
const PATH_TILE_TEX := preload("res://images/zones/Card_Zone_Path_Tile.png")
const PATH_NAMES = ["P5","P4","P3","P2","P1"]
const PATH_START_X = 300
const PATH_SPACING = 420
const TEST_ZONE := "P1"

var cards: Dictionary = {}
var zones: Dictionary = {}

@onready var game_board: Node2D = $GameBoard
@onready var p1_board: Node2D = $GameBoard/Player1Board
@onready var p2_board: Node2D = $GameBoard/Player2Board
@onready var game_manager: GameManager = $GameManager

func _ready() -> void:
	cards = load_cards("res://data/DefenseoftheHearthCards.json")
	print("Loaded ", cards.size(), " cards")
	
	game_manager.card_library = cards
	
	for i in PATH_NAMES.size():
		var x = PATH_START_X + ( i * PATH_SPACING)
		make_zone(PATH_NAMES[i], PATH_TILE_TEX, Vector2(x, 500))
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()
	p1_board.position = -GameBoard.CENTER
	
	var test_p1 := Player.new(1)
	var test_p2 := Player.new(2)
	game_manager.players = {1: test_p1, 2: test_p2}
	game_manager.place_card(test_p1, "B1", cards["HTL-001"], 1)
	game_manager.place_card(test_p1, "B1", cards["HTL-008"], 2)
	var b1 := test_p1.board.get_pocket("B1")
	print("Destroy B1: ", game_manager._destroy_top(b1))
	print("Destroy B1 again: ", game_manager._destroy_top(b1))
	print("Cards on B1: ", b1.cards.size())
	# Your turn: print how many cards are in Player 1's Supply Discard
	print("Cards in Player 1 Supply Discard: ", test_p1.board.get_pocket("Supply Discard").cards)
	# Your turn: print how many cards are in Player 2's Supply Discard
	print("Cards in Player 2 Supply Discard: ", test_p2.board.get_pocket("Supply Discard").cards)

func _on_viewport_resized() -> void:
	var size := get_viewport_rect().size
	var sx := size.x / GameBoard.DESIGN_SIZE.x
	var sy := size.y / GameBoard.DESIGN_SIZE.y
	var s := minf(sx, sy)
	game_board.scale = Vector2(s, s)
	game_board.position = size * .5
	

func load_cards(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	return JSON.parse_string(text)

func show_hand(ids: Array) -> void:
	for i in ids.size():
		var card := CARD_SCENE.instantiate()
		game_board.add_child(card)
		card.setup(cards[ids[i]])
		card.position = HAND_START + Vector2(CARD_SPACING * i, 0)
		card.tapped.connect(_on_card_tapped)

func _on_card_tapped(card: Node2D) -> void:
	print("Tapped"," ", card.data["name"])
	card.position = zones[TEST_ZONE].position
	card.toggle_selected()


func make_zone(zone_name: String, picture: Texture2D, pos: Vector2) -> void:
	var zone := ZONE_SCENE.instantiate()
	p1_board.add_child(zone)
	zones[zone_name] = zone
	zone.setup(zone_name, picture)
	zone.position = pos
