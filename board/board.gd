class_name Board extends Node2D

@export var initial_positions: Initialpositions

const TILE: PackedScene = preload("uid://b4dlwi2qjv1xy")
var tiles: Array[Tile]
var clickable_tiles: Array[Tile]
var clicked_tiles: Array[Tile]
var selected_tile: Tile
var highlighted_pair: Array[Tile]

signal Won
signal Shuffle

func initialize():
	tiles = []
	clicked_tiles = []
	selected_tile = null
	create_tiles()

func create_tiles() -> void:
	var positions: Array[Array] = initial_positions.get_positions()
	var symbols: Array[Array] = initial_positions.get_quantities()
	
	for layer in positions:
		for position in layer:
			var symbol: Array = symbols.pop_back()
			tiles.append(create_tile(position[0], position[1], positions.find(layer), symbol[0], symbol[1]))


func create_tile(x: int, y: int, z: int, subtype: String, number: int) -> Tile:
	var new_tile: Tile = TILE.instantiate()
	add_child(new_tile)
	new_tile.initialize(self, x, y, z, subtype, number)
	new_tile.mouse_pressed.connect(add_clicked_tile)
	return new_tile


func get_clickable_tiles() -> Array[Tile]:
	var clickable: Array[Tile] = []
	for tile in tiles:
		if is_clickable(tile):
			clickable.append(tile)
	return clickable


func is_clickable(tile: Tile) -> bool:
	return (is_left_free(tile) or is_right_free(tile)) and is_up_free(tile)


func is_left_free(tile: Tile) -> bool:
	# Yeah, I know I should do a for here and in is_right_free(), but for the sake of my future self, I did manually these two
	var left_pos: Array[Array] = [ # There are 3 positions, because the tiles are in a 2x2 matrix, and they only save the [0, 0], the others are not used
		[tile.current_position[0] - 2, tile.current_position[1] + 1], # left down
		[tile.current_position[0] - 2, tile.current_position[1]], # left
		[tile.current_position[0] - 2, tile.current_position[1] - 1] # left up
	]
	return is_positions_free(tile, left_pos, 0)


func is_right_free(tile: Tile) -> bool:
	var right_pos: Array[Array] = [ # 2x2 matrix, see is_left_free() if didn't understand
		[tile.current_position[0] + 2, tile.current_position[1] + 1], # right down
		[tile.current_position[0] + 2, tile.current_position[1]], # right
		[tile.current_position[0] + 2, tile.current_position[1] - 1] # right up
	]
	return is_positions_free(tile, right_pos, 0)


func is_up_free(tile: Tile) -> bool:
	var up_pos: Array[Array] = []
	# These one I'll need to verify if there is a square in the up left and verify until down right, see in the game to understand better
	for x in range(-1, 1 + 1):
		for y in range(-1, 1 + 1):
			up_pos.append([tile.current_position[0] + x, tile.current_position[1] + y])
	return is_positions_free(tile, up_pos, 1)


func is_positions_free(current_tile: Tile, positions: Array[Array], z_modifier: int) -> bool:
	for tile in tiles:
		if tile.tile_z_index == current_tile.tile_z_index + z_modifier:
			if tile.current_position in positions:
				return false
	return true


func add_clicked_tile(tile: Tile) -> void:
	if tile not in clicked_tiles:
		clicked_tiles.append(tile)
	# Function that waits for the next frame to call the function, this way the other tiles that were clicked will be appended to clicked_tiles
	call_deferred("resolve_clicked_tiles")


func resolve_clicked_tiles() -> void:
	if clicked_tiles.is_empty():
		return
	
	if not highlighted_pair.is_empty():
		for tile in highlighted_pair:
			tile.highlight = false
		highlighted_pair.clear()
	
	var selected: Tile = clicked_tiles.pop_front()
	for tile in clicked_tiles:
		if is_higher_tile(selected, tile):
			selected = tile
	
	if selected_tile != null:
		selected_tile.highlight = false
		print(selected_tile.subtype + " " + str(selected_tile.subtype_number) + " : " + selected.subtype + " " + str(selected.subtype_number))
		if is_a_pair(selected_tile, selected):
			remove_tile(selected_tile)
			remove_tile(selected)
			selected = null
	
	if selected != null:
		selected.highlight = true
	
	selected_tile = selected
	clicked_tiles.clear()
	
	if has_a_pair() == []:
		Shuffle.emit()


func is_higher_tile(current: Tile, candidate: Tile) -> bool:
	# Pick the higher layer
	if current.tile_z_index != candidate.tile_z_index:
		return current.tile_z_index > candidate.tile_z_index
	
	# Pick the leftier tile
	if current.current_position[0] != candidate.current_position[0]:
		return current.current_position[0] < candidate.current_position[0]
	
	# Pick the lower tile
	return current.current_position[1] > candidate.current_position[1]


func has_a_pair() -> Array[Tile]:
	clickable_tiles = get_clickable_tiles()
	var verified: Dictionary[Array, Tile] = {}
	# I had to improvise, because there isn't HashSets, only Dictionaries, so I dumped the value as a Tile
	# I did create first a for loop in another for loop, but wanted something different (and quickier) from usual
	for tile in clickable_tiles:
		var is_bonus: bool = Globals.SUBTYPES[tile.subtype] == "bonus"
		var key: Array = [tile.subtype, 0 if is_bonus else tile.subtype_number]
		
		if verified.has(key):
			return [tile, verified[key]]
		verified[key] = tile
	return []


func is_a_pair(current: Tile, candidate: Tile) -> bool:
	if current.current_position == candidate.current_position:
		return false
	
	if current.subtype != candidate.subtype:
		return false
	
	if current.subtype_number == candidate.subtype_number:
		return true 
	
	# There are only one of each, so they must form pairs with others from the same Subtype
	if Globals.SUBTYPES[current.subtype] == "bonus":
		return true
	
	return false


func shuffle() -> void:
	var positions: Array[Array] = []
	
	for tile in tiles:
		positions.append([tile.current_position.duplicate(), tile.tile_z_index])
	
	var attempts: int = 100
	
	positions.sort_custom(sort_position)
	while has_a_pair() == [] and attempts > 0:
		tiles.shuffle()
		for index in range(tiles.size()):
			tiles[index].tile_z_index = positions[index][1]
			tiles[index].current_position = positions[index][0]
		shuffle_one_tile()
		
		attempts -= 1
	
	if attempts <= 0 and has_a_pair() == []: 
		print("Couldn't find a shuffle")
		get_tree().quit(0)
	
	tiles.sort_custom(sort_tiles)
	for index in range(tiles.size()):
		move_child(tiles[index], index)


func shuffle_one_tile() -> void:
	var tile: Tile = tiles.pick_random()
	if tile.tile_z_index == 0:
		return
	
	var tile_copy: Tile = tile.duplicate()
	tile_copy.tile_z_index = 0
	
	if is_left_free(tile_copy):
		tile_copy.current_position[0] -= 2
		tile.current_position = tile_copy.current_position
		tile.tile_z_index = 0
	elif is_right_free(tile_copy):
		tile_copy.current_position[0] += 2
		tile.current_position = tile_copy.current_position
		tile.tile_z_index = 0
	tile_copy.free()


func sort_tiles(current: Tile, next: Tile) -> bool:
	# The 7 line tiles are special when drawing, I had some issues and did this:
	if current.tile_z_index != next.tile_z_index:
		return current.tile_z_index > next.tile_z_index
	
	var current_priority := get_tile_priority(current)
	var next_priority := get_tile_priority(next)
	
	if current_priority != next_priority:
		return current_priority < next_priority

	return sort_position(
		[[current.current_position[0], -current.current_position[1]], current.tile_z_index], 
		[[next.current_position[0], -next.current_position[1]], next.tile_z_index]
	)


func get_tile_priority(tile: Tile) -> int:
	match tile.current_position:
		[28, 7]: # Rightest tile
			return 0
		[26, 7]: # Right tile
			return 1
		[0, 7]: # Left tile
			return 3
		_: # All other tiles
			return 2


func sort_position(current: Array, next: Array) -> bool:
	# A[1] == Z_INDEX -- A[0][0] == X -- A[0][1] == Y
	# Sort Layer
	if current[1] != next[1]:
		return current[1] > next[1]
	
	# Sort Lines
	if current[0][1] != next[0][1]:
		return current[0][1] > next[0][1]
	
	# Sort Tile in line
	return current[0][0] > next[0][0]


func show_pair() -> void:
	for tile in highlighted_pair:
		tile.highlight = false
	
	highlighted_pair = has_a_pair()
	for tile in highlighted_pair:
		tile.highlight = true


func show_clickable() -> void:
	highlighted_pair = get_clickable_tiles()
	for tile in highlighted_pair:
		tile.highlight = true


func remove_tile(tile: Tile) -> void:
	if tile in highlighted_pair:
		highlighted_pair.erase(tile)
	
	tiles.erase(tile)
	tile.mouse_pressed.disconnect(add_clicked_tile)
	tile.queue_free()
	
	if tiles.is_empty():
		Won.emit()
