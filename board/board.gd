class_name Board extends Node2D

@export var initial_positions: Initialpositions

const TILE: PackedScene = preload("uid://b4dlwi2qjv1xy")
var tiles: Array[Tile]

func _ready():
	tiles = []
	var positions: Array[Array] = initial_positions.get_positions()
	var symbols: Array[Array] = initial_positions.get_quantities()
	
	for layer in positions:
		for position in layer:
			var symbol: Array = symbols.pop_back()
			tiles.append(create_tile(position[0], position[1], positions.find(layer), symbol[0], symbol[1]))


func _process(delta):
	pass


func create_tile(x: int, y: int, z: int, subtype: String, number: int) -> Tile:
	var new_tile: Tile = TILE.instantiate()
	add_child(new_tile)
	new_tile.initialize(x, y, z, subtype, number)
	return new_tile
