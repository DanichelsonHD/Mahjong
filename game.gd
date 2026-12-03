class_name Game extends Node2D

@onready var pair_label: Label = $ShowPair/Label
@onready var clickable_label: Label = $ShowClickable/Label

var pair_counter: int
var clickable_counter: int

@export var pair_max: int = 8
@export var clickable_max: int = 3

var board: Board = null
const BOARD = preload("uid://e60c3ag23b1e")

func _ready():
	new_board()


func new_board() -> void:
	if board != null:
		return
	
	pair_counter = pair_max
	clickable_counter = clickable_max
	update_labels()
	
	board = BOARD.instantiate()
	add_child(board)
	board.initialize()


func update_labels() -> void:
	pair_label.text = str(pair_counter)
	clickable_label.text = str(clickable_counter)


func show_pair_pressed():
	if pair_counter > 0:
		board.show_pair()
		pair_counter -= 1
		update_labels()


func show_clickable_pressed():
	if clickable_counter > 0:
		board.show_clickable()
		clickable_counter -= 1
		update_labels()


func reset_pressed():
	remove_child(board)
	board = null
	new_board()


func quit_pressed():
	get_tree().quit(0)


func fullscreen(toggled):
	var windowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if toggled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(windowMode)
