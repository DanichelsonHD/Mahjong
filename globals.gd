extends Node

const SUBTYPES: Dictionary[String, String] = {
	"bamboo": "suit",
	"character": "suit",
	"coin": "suit",
	"dragon": "honor",
	"flower": "bonus",
	"season": "bonus",
	"wind": "honor",
}
const COLORS: Array[String] = [ "black", "blue", "green", "pink", "purple", "yellow" ]
@export var color: String = "purple":
	set(value): 
		if not value in COLORS:
			return
		color = value
		texture_changed.emit()
@export var corner: bool = false:
	set(value):
		corner = value
		texture_changed.emit()

signal texture_changed
