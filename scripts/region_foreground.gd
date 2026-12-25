extends Node2D
## Small pixel-art foreground accents that frame the walkable path without obscuring actors.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"
const GROUND_Y := 300.0
const CLUSTERS := [Vector2(42, 0), Vector2(205, 0), Vector2(392, 0), Vector2(575, 0), Vector2(782, 0), Vector2(1015, 0), Vector2(1235, 0), Vector2(1450, 0), Vector2(1710, 0)]

func _ready() -> void:
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	for i in range(CLUSTERS.size()):
		var x: float = CLUSTERS[i].x
		if region_kind == "village":
			_draw_grass(x, i, Color("#53613c"), Color("#a5a16b"))
		elif region_kind == "forest":
			_draw_fern(x, i)
		elif region_kind == "mountains":
			_draw_rock_cluster(x, i, Color("#667783"), Color("#c1ceca"))
		elif region_kind == "manor":
			_draw_cracked_stone(x, i)
		elif region_kind == "swamp":
			_draw_reeds(x, i)
		elif region_kind == "fortress":
			_draw_broken_brick(x, i)
		else:
			_draw_arcane_crystal(x, i)

func _draw_grass(x: float, i: int, dark: Color, light: Color) -> void:
	draw_rect(Rect2(x, GROUND_Y - 3.0, 8.0, 3.0), dark)
	draw_rect(Rect2(x + 2.0, GROUND_Y - 7.0, 2.0, 5.0), light)
	draw_rect(Rect2(x + 5.0, GROUND_Y - 6.0, 2.0, 4.0), dark)
	if i % 2 == 0:
		draw_rect(Rect2(x + 10.0, GROUND_Y - 2.0, 4.0, 2.0), light)

func _draw_fern(x: float, i: int) -> void:
	var leaf := Color("#66834e")
	var tip := Color("#a1b66c")
	draw_rect(Rect2(x + 5.0, GROUND_Y - 12.0, 2.0, 12.0), Color("#3b5740"))
	for n in range(3):
		var yy := GROUND_Y - 10.0 + float(n) * 3.0
		draw_rect(Rect2(x - 1.0 + float(n) * 2.0, yy, 7.0, 2.0), leaf)
		draw_rect(Rect2(x + 7.0 - float(n), yy - 2.0, 7.0, 2.0), leaf)
	draw_rect(Rect2(x + 4.0, GROUND_Y - 14.0, 3.0, 2.0), tip)

func _draw_rock_cluster(x: float, i: int, stone: Color, snow: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x, GROUND_Y), Vector2(x + 5.0, GROUND_Y - 9.0), Vector2(x + 12.0, GROUND_Y)]), stone)
	draw_colored_polygon(PackedVector2Array([Vector2(x + 3.0, GROUND_Y - 5.0), Vector2(x + 5.0, GROUND_Y - 9.0), Vector2(x + 8.0, GROUND_Y - 5.0)]), snow)
	if i % 2 == 0:
		draw_rect(Rect2(x + 14.0, GROUND_Y - 3.0, 5.0, 3.0), stone)

func _draw_cracked_stone(x: float, i: int) -> void:
	var stone := Color("#57475b")
	var edge := Color("#a8897b")
	draw_rect(Rect2(x, GROUND_Y - 4.0, 14.0, 4.0), stone)
	draw_rect(Rect2(x + 2.0, GROUND_Y - 5.0, 9.0, 1.0), edge)
	draw_line(Vector2(x + 7.0, GROUND_Y - 4.0), Vector2(x + 5.0, GROUND_Y - 1.0), Color("#2f2839"), 1.0)

func _draw_reeds(x: float, i: int) -> void:
	var stem := Color("#71804b")
	var glow := Color("#b0b36e")
	draw_rect(Rect2(x + 4.0, GROUND_Y - 15.0, 2.0, 15.0), stem)
	draw_rect(Rect2(x + 1.0, GROUND_Y - 10.0, 3.0, 2.0), stem)
	draw_rect(Rect2(x + 6.0, GROUND_Y - 7.0, 5.0, 2.0), stem)
	draw_rect(Rect2(x + 3.0, GROUND_Y - 18.0, 4.0, 3.0), glow)

func _draw_broken_brick(x: float, i: int) -> void:
	var brick := Color("#514653")
	var edge := Color("#a34f61")
	draw_rect(Rect2(x, GROUND_Y - 4.0, 13.0, 4.0), brick)
	draw_rect(Rect2(x + 2.0, GROUND_Y - 5.0, 8.0, 1.0), edge)
	draw_rect(Rect2(x + 15.0, GROUND_Y - 2.0, 5.0, 2.0), brick)

func _draw_arcane_crystal(x: float, i: int) -> void:
	var crystal := Color("#9c648d")
	var shine := Color("#e0a9c1")
	draw_colored_polygon(PackedVector2Array([Vector2(x + 3.0, GROUND_Y), Vector2(x + 6.0, GROUND_Y - 13.0), Vector2(x + 10.0, GROUND_Y), Vector2(x + 6.0, GROUND_Y - 2.0)]), crystal)
	draw_rect(Rect2(x + 6.0, GROUND_Y - 11.0, 2.0, 5.0), shine)
