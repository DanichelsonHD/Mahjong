class_name Game extends Node2D

var board: Board = null
const BOARD = preload("uid://e60c3ag23b1e")

func _ready():
	new_board()


func new_board() -> void:
	if board != null:
		return
	board = BOARD.instantiate()
	add_child(board)
	board.initialize()


func show_pair_pressed():
	board.show_pair()


func show_clickable_pressed():
	board.show_clickable()


func reset_pressed():
	remove_child(board)
	board = null
	new_board()


func quit_pressed():
	get_tree().quit(0)
