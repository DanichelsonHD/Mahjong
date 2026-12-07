class_name Game extends Node2D

@onready var pair_label: Label = $ShowPair/Label
@onready var clickable_label: Label = $ShowClickable/Label
@onready var won_label: Label = $WonLabel
@onready var shuffle_label: Label = $ShuffleLabel
@onready var pieces_label: Label = $Pieces/Label
@onready var color_label: Label = $Color/Label
@onready var timer_label = $Timer/label

const BOARD = preload("uid://e60c3ag23b1e")
var board: Board = null

var win: bool
var pair_counter: int
var clickable_counter: int
var timer: float

@export var pair_max: int = 8
@export var clickable_max: int = 3

func _ready():
	new_board()

func _process(delta):
	timer += delta
	timer_label.text = "%02d:%02d" % [int(timer) / 60, int(timer) % 60]
	
	if board != null:
		pieces_label.text = str(board.tiles.size())

func new_board() -> void:
	if board != null:
		return
	
	won_label.hide()
	shuffle_label.hide()
	
	win = false
	timer = 0
	pair_counter = pair_max
	clickable_counter = clickable_max
	update_labels()
	
	board = BOARD.instantiate()
	add_child(board)
	board.initialize()
	
	board.Won.connect(won)
	board.Shuffle.connect(shuffle)


func won() -> void:
	win = true
	won_label.show()
	shuffle_label.hide()


func shuffle() -> void:
	if not win:
		shuffle_label.show()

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


func shuffle_pressed():
	if board.has_a_pair() == []:
		board.shuffle()
		shuffle_label.hide()


func fullscreen(toggled):
	var windowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if toggled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(windowMode)


func color_selected(index: int):
	Globals.color = Globals.COLORS[index]


func round_toggled(toggled):
	Globals.corner = not toggled


func reset_pressed():
	remove_child(board)
	board.queue_free()
	board = null
	new_board()


func quit_pressed():
	get_tree().quit(0)
