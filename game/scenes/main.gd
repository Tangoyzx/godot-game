extends Node2D

## 主场景：在 _ready 时通过脚本绘制一个示范关卡
## 图集坐标约定（对应 assets/tiles.png 的 16x16 格子）:
##   (0,0) 泥土   (1,0) 草顶泥土   (2,0) 石头   (3,0) 单向平台(黄)

const SOURCE_ID := 0
const DIRT := Vector2i(0, 0)
const GRASS := Vector2i(1, 0)
const STONE := Vector2i(2, 0)
const ONE_WAY := Vector2i(3, 0)

@onready var tile_map: TileMapLayer = $TileMapLayer


func _ready() -> void:
	pass


func _build_level() -> void:
	_fill_ground(-4, 30, 9, 12)
	_fill_platform(4, 6, 7, STONE)
	_fill_platform(10, 12, 6, GRASS)
	_fill_platform(15, 17, 7, ONE_WAY)
	_fill_platform(20, 22, 5, STONE)
	_column(26, 5, 8, STONE)


func _fill_ground(x_start: int, x_end: int, top_y: int, bottom_y: int) -> void:
	for x in range(x_start, x_end + 1):
		tile_map.set_cell(Vector2i(x, top_y), SOURCE_ID, GRASS)
		for y in range(top_y + 1, bottom_y + 1):
			tile_map.set_cell(Vector2i(x, y), SOURCE_ID, DIRT)


func _fill_platform(x_start: int, x_end: int, y: int, atlas: Vector2i) -> void:
	for x in range(x_start, x_end + 1):
		tile_map.set_cell(Vector2i(x, y), SOURCE_ID, atlas)


func _column(x: int, y_start: int, y_end: int, atlas: Vector2i) -> void:
	for y in range(y_start, y_end + 1):
		tile_map.set_cell(Vector2i(x, y), SOURCE_ID, atlas)
