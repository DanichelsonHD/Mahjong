class_name Board extends Node2D

@onready var initial_positions = $InitialPositions

const TILE: PackedScene = preload("uid://b4dlwi2qjv1xy")
var POSITIONS: Array[Array]
var tiles: Array[Tile]

func _ready():
	tiles = []
	POSITIONS = initial_positions.get_positions()
	
	for layer in POSITIONS:
		for position in layer:
			tiles.append(create_tile(position[0], position[1], POSITIONS.find(layer), "bamboo", 1))


func _process(delta):
	pass


func create_tile(x: int, y: int, z: int, subtype: String, number: int) -> Tile:
	var new_tile: Tile = TILE.instantiate()
	add_child(new_tile)
	new_tile.initialize(x, y, z, subtype, number)
	return new_tile
