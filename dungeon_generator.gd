extends Node2D

@export var world_size: Vector2i = Vector2i(7, 5)
@export var _start: Vector2i = Vector2i(-1, -1)
@export var critical_path_length: int = 13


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

var dungeon := []
var door_frame_map := {} # Map de portas para frame index
var room_textures := {}
var frame_size := Vector2i(235, 140)
var generated_spritesheet: Texture2D
var path: Array[Vector2i] = []

func _ready():
	_initialize_dungeon()
	_place_entrace()
	_generate_critical_path(_start, critical_path_length)
	_generate_frame_map()
	_build_dungeon_visual()

# Dungeon Generation (igual ao seu código original)
func _initialize_dungeon():
	for x in world_size.x:
		dungeon.append([])
		for y in world_size.y:
			dungeon[x].append(0)

func _place_entrace():
	if _start.x < 0 or _start.x >= world_size.x:
		_start.x = randi_range(0, world_size.x - 1)
	if _start.y < 0 or _start.y >= world_size.y:
		_start.y = randi_range(0, world_size.y - 1)
	dungeon[_start.x][_start.y] = 14

func _generate_critical_path(from: Vector2i, length: int) -> bool:
	if length == 0:
		return true
	var currentRoom := from
	var direction: Vector2i
	match randi_range(0, 3):
		0: direction = Vector2i.DOWN
		1: direction = Vector2i.RIGHT
		2: direction = Vector2i.UP
		3: direction = Vector2i.LEFT
	for i in 4:
		var _x = currentRoom.x + direction.x
		var _y = currentRoom.y + direction.y
		if _x >= 0 and _x < world_size.x and _y >= 0 and _y < world_size.y and not dungeon[_x][_y]:
			currentRoom += direction
			dungeon[currentRoom.x][currentRoom.y] = length
			path.append(currentRoom)  # <<< adiciona ao caminho
			var newPath = _generate_critical_path(currentRoom, length - 1)
			if newPath:
				return true
			else:
				dungeon[currentRoom.x][currentRoom.y] = 0
				path.pop_back()  # <<< remove se recursão falhou
				currentRoom -= direction
		direction = Vector2(direction.y, -direction.x)
	return false

# Gera as combinações de portas
func _generate_frame_map():
	var combos := ["u", "d", "l", "r", "ud", "lr", "ul", "ulr", "ur", "dl", "dlr", "dr", "udl", "udlr", "udr"]
	for i in combos.size():
		door_frame_map[combos[i]] = i

# Gera visual da dungeon com AtlasTexture baseado nas conexões
func _build_dungeon_visual():
	for x in world_size.x:
		for y in world_size.y:
			if int(dungeon[x][y]) != 0 :
				var sprite_map := {
					"u": u,
					"d": d,
					"l": l,
					"r": r,
					"ud": ud,
					"lr": lr,
					"ul": ul,
					"ulr": ulr,
					"ur": ur,
					"dl": dl,
					"dlr": dlr,
					"dr": dr,
					"udl": udl,
					"udlr": udlr,
					"udr": udr
				}
				var doors = _get_room_doors(Vector2i(x, y))
				var key = ""
				if doors["u"]: key += "u"
				if doors["d"]: key += "d"
				if doors["l"]: key += "l"
				if doors["r"]: key += "r"
				if not door_frame_map.has(key):
					continue
				var sprite = Sprite2D.new()
				sprite.texture = sprite_map.get(key, null)
				sprite.position = Vector2i(x, y) * frame_size
				sprite.visible = true
				self.add_child(sprite)

# Verifica salas vizinhas para definir portas
func _get_room_doors(pos: Vector2i) -> Dictionary:
	var doors = {"u": false, "d": false, "l": false, "r": false}

	for i in range(path.size() - 1):
		var a = path[i]
		var b = path[i + 1]
		if pos == a:
			var dir = b - a
			if dir == Vector2i(0, -1): doors["u"] = true
			elif dir == Vector2i(0, 1): doors["d"] = true
			elif dir == Vector2i(1, 0): doors["r"] = true
			elif dir == Vector2i(-1, 0): doors["l"] = true
		elif pos == b:
			var dir = a - b
			if dir == Vector2i(0, -1): doors["u"] = true
			elif dir == Vector2i(0, 1): doors["d"] = true
			elif dir == Vector2i(1, 0): doors["r"] = true
			elif dir == Vector2i(-1, 0): doors["l"] = true

	return doors
