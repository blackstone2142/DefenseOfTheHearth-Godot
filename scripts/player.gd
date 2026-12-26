extends RefCounted

class_name Player

var id : int
var board := BoardData.new()
var hand_pocket := Pocket.new()
var void_pocket := Pocket.new()

func _init(new_id : int) -> void:
	id = new_id
	hand_pocket.setup(Pocket.UNCAPPED,["Supply"])
	void_pocket.setup(Pocket.UNCAPPED)
