extends Node2D
class_name Room

#region Sprites
# Texture references for room sprites based on door configurations
@export var u: Texture2D
@export var d: Texture2D
@export var l: Texture2D
@export var r: Texture2D
@export var ud: Texture2D
@export var lr: Texture2D
@export var ul: Texture2D
@export var ulr: Texture2D
@export var ur: Texture2D
@export var dl: Texture2D
@export var dlr: Texture2D
@export var dr: Texture2D
@export var udl: Texture2D
@export var udlr: Texture2D
@export var udr: Texture2D
#endregion

#region Properties
# Room properties
var grid_pos: Vector2
var type: int
#endregion

#region Doors
# Boolean properties to indicate which doors this room has
var door_top: bool
var door_bot: bool
var door_left: bool
var door_right: bool
#endregion

# Default colors for room visuals
@export var normal_color: Color = Color.CORNSILK # Default color for rooms
@export var enter_color: Color = Color.CHARTREUSE  # Default color for starting room

# Reference to the Sprite2D node used for room visuals
@onready var sprite: Sprite2D = $Sprite2D

# Called when the room is instantiated
func _init(pos: Vector2 = Vector2.ZERO, room_type: int = 0) -> void:
	grid_pos = pos
	type = room_type

# Called when the room is added to the scene tree
func _ready():
	pick_sprite()

func pick_sprite():
	var key = ""
	if door_top: key += "U"
	if door_bot: key += "D"
	if door_left: key += "L"
	if door_right: key += "R"


	var sprite_map := {
		"U": u,
		"D": d,
		"L": l,
		"R": r,
		"UD": ud,
		"LR": lr,
		"UL": ul,
		"ULR": ulr,
		"UR": ur,
		"DL": dl,
		"DLR": dlr,
		"DR": dr,
		"UDL": udl,
		"UDLR": udlr,
		"UDR": udr
	}

	print("Chave gerada:", key)
	sprite.texture = sprite_map.get(key, null)
