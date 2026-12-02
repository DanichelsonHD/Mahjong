class_name Initialpositions extends Node

const FIRST_LINES: Array[Array] = [[1, 12], [3, 10], [2, 11], [1, 12], [1, 12], [2, 11], [3, 10], [1, 12]]

func get_positions() -> Array[Array]:
	var positions: Array[Array] = [[], [], [], [], []]
	var layer: int
	
	# First Layer
	layer = 0
	positions[layer].append([28, 7])
	positions[layer].append([26, 7])
	for index in range(FIRST_LINES.size()):
		var line: Array = FIRST_LINES[index]
		set_line(positions, index, layer, line[0], line[1])
	positions[layer].append([0, 7])
	
	# Second Layer - Fourth Layer
	layer = 1
	for index in range(1, 3 + 1):
		for line in range(index, 7 - index + 1):
			set_line(positions, line, layer, 3 + index, 10 - index)
		layer += 1
	
	# Fifth Layer
	layer = 4
	positions[layer].append([6.5 * 2, 3.5 * 2]) 
	
	return positions


func set_line(positions: Array[Array], line: float, layer: int, start: int, finish: int) -> void:
	for index in range(finish, start - 1, -1):
		positions[layer].append([index * 2, int(line * 2)])


func get_quantities() -> Array[Array]:
	var symbols_sorted: Array[Array] = []
	for subtype in Globals.SUBTYPES:
		for index in range(1, Globals.get_number_variants(subtype) + 1):
			var quantity: int = 1 if Globals.SUBTYPES[subtype] == "bonus" else 4 
			symbols_sorted = add_quantity([subtype, index], quantity, symbols_sorted)
	symbols_sorted.shuffle()
	return symbols_sorted


func add_quantity(array: Array, quantity: int, bigger_array: Array[Array]) -> Array[Array]:
	for i in range(quantity):
		bigger_array.append(array)
	return bigger_array
