extends RefCounted

class_name Player

var board := BoardData.new()
var hand_pocket := Pocket.new()
var void_pocket := Pocket.new()

func _init() -> void:
	hand_pocket.setup(Pocket.UNCAPPED,["Supply"])
	void_pocket.setup(Pocket.UNCAPPED)
