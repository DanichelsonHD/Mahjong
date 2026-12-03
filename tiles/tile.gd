class_name Tile extends Node2D

@onready var sprite_tile: Sprite2D = $SpriteTile
@onready var sprite_shadow = $SpriteTile/SpriteShadow
@onready var sprite_highlight = $SpriteTile/SpriteHighlight
@onready var sprite_outline = $SpriteTile/SpriteOutline
@onready var sprite_symbol: Sprite2D = $SpriteSymbol
@onready var area_2d: Area2D = $Area2D
@onready var left_collision = $Area2D/LeftCollision

const ADJUST_POSITION: Vector2 = Vector2(15, 20)
const Z_MARGIN: float = 4.85

@export var subtype: String = "bamboo":
	set(value): 
		if not value in Globals.SUBTYPES:
			return
		subtype = value
		if subtype_number > Globals.get_number_variants(subtype): # suit permits 9, but the others are at max 4
			subtype_number = Globals.get_number_variants(subtype)
		else:
			update_texture()
@export var subtype_number: int = 1:
	set(value):
		if value == 0 or value > Globals.get_number_variants(subtype):
			return
		subtype_number = value
		update_texture()
@export var current_position: Array[int] = [0, 0]:
	set(value): 
		current_position = value
		update_position()
@export var tile_z_index: int = 0:
	set(value):
		tile_z_index = value
		z_index = value
		update_position()
@export var highlight: bool = false:
	set(value):
		highlight = value
		sprite_highlight.visible = value

var board: Board

signal mouse_pressed

func initialize(_board: Board, x: int, y: int, z: int, _subtype: String, number: int) -> void:
	if not Globals.texture_changed.is_connected(update_texture):
		Globals.texture_changed.connect(update_texture)
	
	z_index = z
	current_position = [x, y]
	
	subtype = _subtype
	subtype_number = number
	
	highlight = false
	board = _board


func update_texture() -> void:
	if not is_node_ready():
		return
	
	update_sprite(sprite_tile, "res://tiles/sprites/tile/" + Globals.color + "/0" + str(2 - int(Globals.corner)) + ".svg") # 01 = Corner, 02 = Cornerless
	update_sprite(sprite_outline, "res://tiles/sprites/tile/outline/0" + str(2 - int(Globals.corner)) + ".svg") # 01 = Corner, 02 = Cornerless
	update_sprite(sprite_symbol, "res://tiles/sprites/" + subtype + "/0" + str(subtype_number) + ".svg")
	
	sprite_shadow.texture = sprite_tile.texture
	sprite_highlight.texture = sprite_tile.texture


func update_sprite(sprite: Sprite2D, path: String) -> void:
	sprite.texture = load(path) as CompressedTexture2D


func update_position() -> void:
	var base_position: Vector2 = Vector2(current_position[0], current_position[1]) * ADJUST_POSITION
	var z_shift: Vector2 = Vector2(z_index * Z_MARGIN, -z_index * Z_MARGIN)
	position = base_position + z_shift


func mouse_clicked_on(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("leftMouseButton"):
		if board.is_clickable(self):
			mouse_pressed.emit(self)
