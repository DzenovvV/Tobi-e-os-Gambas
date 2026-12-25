extends Node2D
## Landmark silhouettes and atmospheric props unique to each Valdora region.
## Kept behind actors; purely decorative and independent from collision geometry.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"
const GROUND := 300.0

func _ready() -> void:
	z_index = -5
	queue_redraw()

func _draw() -> void:
	match region_kind:
		"village": _draw_village()
		"forest": _draw_forest()
		"mountains": _draw_mountains()
		"manor": _draw_manor()
		"swamp": _draw_swamp()
		"fortress": _draw_fortress()
		"sanctum": _draw_sanctum()

func _draw_village() -> void:
	var wood := Color("#443b32")
	var light := Color("#d5ad68")
	for x in [110.0, 520.0, 980.0, 1450.0]:
		draw_rect(Rect2(x, 258.0, 5.0, 44.0), wood)
		draw_rect(Rect2(x + 38.0, 258.0, 5.0, 44.0), wood)
		draw_rect(Rect2(x - 5.0, 267.0, 53.0, 5.0), wood)
		draw_rect(Rect2(x + 13.0, 235.0, 16.0, 22.0), Color("#786149"))
		draw_circle(Vector2(x + 21.0, 246.0), 4.0, light)
	for x in [350.0, 1210.0]:
		draw_rect(Rect2(x, 230.0, 3.0, 70.0), wood)
		draw_line(Vector2(x + 1.0, 232.0), Vector2(x + 20.0, 247.0), light, 2.0)
	# Ancient exposed roots form a natural arch around the concealed village cache.
	draw_line(Vector2(1365.0, 300.0), Vector2(1372.0, 276.0), Color("#49392f"), 7.0)
	draw_line(Vector2(1372.0, 276.0), Vector2(1387.0, 267.0), Color("#594431"), 5.0)
	draw_line(Vector2(1387.0, 267.0), Vector2(1405.0, 272.0), Color("#594431"), 5.0)
	draw_line(Vector2(1405.0, 272.0), Vector2(1417.0, 300.0), Color("#49392f"), 7.0)
	draw_line(Vector2(1368.0, 291.0), Vector2(1381.0, 286.0), Color("#786044"), 2.0)
	draw_line(Vector2(1400.0, 287.0), Vector2(1412.0, 293.0), Color("#786044"), 2.0)

func _draw_forest() -> void:
	var trunk := Color("#172b28")
	var bark := Color("#52654a")
	for x in [75.0, 360.0, 760.0, 1160.0, 1570.0]:
		draw_rect(Rect2(x, 190.0, 18.0, 112.0), trunk)
		draw_line(Vector2(x + 8.0, 205.0), Vector2(x - 12.0, 246.0), bark, 5.0)
		draw_line(Vector2(x + 11.0, 222.0), Vector2(x + 35.0, 250.0), bark, 4.0)
		draw_circle(Vector2(x + 8.0, 186.0), 35.0, Color("#1d3933"))
		draw_circle(Vector2(x - 14.0, 205.0), 23.0, Color("#244638"))
	for x in [240.0, 620.0, 1030.0, 1390.0]:
		draw_line(Vector2(x, GROUND), Vector2(x + 4.0, 278.0), Color("#91a15f"), 2.0)
		draw_circle(Vector2(x + 4.0, 276.0), 5.0, Color("#a0ad70"))

func _draw_mountains() -> void:
	for x in [130.0, 480.0, 900.0, 1320.0, 1690.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 42.0, GROUND), Vector2(x, 222.0), Vector2(x + 47.0, GROUND)]), Color("#394b59"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 12.0, 252.0), Vector2(x, 222.0), Vector2(x + 17.0, 254.0)]), Color("#c3d0cd"))
		draw_line(Vector2(x - 30.0, 282.0), Vector2(x - 10.0, 274.0), Color("#71848e"), 2.0)
	for x in [300.0, 760.0, 1180.0, 1510.0]:
		draw_circle(Vector2(x, 291.0), 8.0, Color("#71818b"))
		draw_circle(Vector2(x + 10.0, 294.0), 5.0, Color("#9cabb0"))
	# Pale quartz traces form a restrained visual breadcrumb toward the upper ridge.
	_draw_route_crystal(Vector2(1018.0, 260.0), 0.72)
	_draw_route_crystal(Vector2(1154.0, 224.0), 0.88)
	_draw_route_crystal(Vector2(1488.0, 145.0), 1.0)

func _draw_route_crystal(origin: Vector2, scale: float) -> void:
	var deep := Color("#496675")
	var body := Color("#8eabb4")
	var glint := Color("#d7edf0", 0.82)
	var left := PackedVector2Array([
		origin + Vector2(-7.0, 4.0) * scale,
		origin + Vector2(-4.0, -8.0) * scale,
		origin + Vector2(0.0, -17.0) * scale,
		origin + Vector2(2.0, 3.0) * scale
	])
	var right := PackedVector2Array([
		origin + Vector2(1.0, 3.0) * scale,
		origin + Vector2(4.0, -12.0) * scale,
		origin + Vector2(8.0, 1.0) * scale
	])
	draw_colored_polygon(left, deep)
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(-4.0, -8.0) * scale,
		origin + Vector2(0.0, -17.0) * scale,
		origin + Vector2(2.0, 3.0) * scale
	]), body)
	draw_colored_polygon(right, deep)
	draw_line(origin + Vector2(-2.0, -6.0) * scale, origin + Vector2(0.0, -14.0) * scale, glint, 1.0)
	draw_line(origin + Vector2(-9.0, 6.0) * scale, origin + Vector2(9.0, 6.0) * scale, Color("#344a55", 0.8), 1.0)

func _draw_manor() -> void:
	var stone := Color("#332c3b")
	var trim := Color("#9a796b")
	for x in [120.0, 540.0, 960.0, 1380.0]:
		draw_rect(Rect2(x, 208.0, 15.0, 94.0), stone)
		draw_rect(Rect2(x - 7.0, 205.0, 29.0, 6.0), trim)
		draw_rect(Rect2(x + 4.0, 225.0, 7.0, 20.0), Color("#b18a73", 0.55))
		draw_arc(Vector2(x + 7.5, 225.0), 7.0, PI, TAU, 12, trim, 1.5)
	for x in [320.0, 1120.0, 1600.0]:
		draw_line(Vector2(x, 230.0), Vector2(x + 24.0, 256.0), Color("#746276"), 1.0)
		draw_line(Vector2(x + 24.0, 256.0), Vector2(x + 48.0, 230.0), Color("#746276"), 1.0)
		draw_line(Vector2(x + 12.0, 243.0), Vector2(x + 36.0, 243.0), Color("#746276"), 1.0)

func _draw_swamp() -> void:
	var reed := Color("#71804b")
	var dark := Color("#293d32")
	for x in [90.0, 270.0, 510.0, 840.0, 1110.0, 1390.0, 1660.0]:
		draw_line(Vector2(x, GROUND), Vector2(x - 5.0, 252.0), dark, 3.0)
		draw_line(Vector2(x - 5.0, 270.0), Vector2(x + 12.0, 244.0), reed, 2.0)
		draw_line(Vector2(x, 260.0), Vector2(x - 15.0, 238.0), reed, 2.0)
		draw_circle(Vector2(x - 5.0, 251.0), 2.0, Color("#b0b36e"))
	for x in [390.0, 730.0, 1240.0, 1530.0]:
		draw_arc(Vector2(x, 298.0), 22.0, PI, TAU, 18, Color("#9ca56a", 0.6), 1.0)

func _draw_fortress() -> void:
	var stone := Color("#292b3a")
	var red := Color("#9d4d60")
	for x in [80.0, 470.0, 860.0, 1250.0, 1640.0]:
		draw_rect(Rect2(x, 218.0, 42.0, 84.0), stone)
		for notch in range(3):
			draw_rect(Rect2(x + float(notch) * 15.0, 210.0, 9.0, 12.0), stone)
		draw_line(Vector2(x + 21.0, 230.0), Vector2(x + 21.0, 270.0), Color("#71616b"), 2.0)
		draw_line(Vector2(x + 21.0, 232.0), Vector2(x + 38.0, 241.0), red, 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 38.0, 241.0), Vector2(x + 25.0, 249.0), Vector2(x + 25.0, 233.0)]), red)

func _draw_sanctum() -> void:
	var stone := Color("#392b48")
	var glow := Color("#c17c9b")
	for x in [130.0, 520.0, 900.0, 1280.0, 1660.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 20.0, GROUND), Vector2(x - 13.0, 220.0), Vector2(x + 13.0, 220.0), Vector2(x + 22.0, GROUND)]), stone)
		draw_line(Vector2(x, 236.0), Vector2(x, 280.0), glow, 2.0)
		draw_arc(Vector2(x, 250.0), 10.0, 0.0, TAU, 20, glow, 1.5)
		draw_circle(Vector2(x, 250.0), 2.0, Color("#f0c0d3"))
	for x in [330.0, 720.0, 1100.0, 1480.0]:
		draw_arc(Vector2(x, 286.0), 18.0, PI, TAU, 20, Color("#9c6d91", 0.6), 1.0)
