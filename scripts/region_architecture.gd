extends Node2D
## Mid-distance architectural silhouettes that give each region a readable skyline.
## Kept behind landmarks and actors; decorative only.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"

const WORLD_WIDTH := 1800.0
const GROUND := 300.0

func _ready() -> void:
	z_index = -8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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

func _draw_house(x: float, y: float, width: float, wall: Color, roof: Color, trim: Color) -> void:
	draw_rect(Rect2(x, y + 25.0, width, GROUND - y - 25.0), wall)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 8.0, y + 26.0), Vector2(x + width * 0.5, y), Vector2(x + width + 8.0, y + 26.0)]), roof)
	draw_line(Vector2(x - 8.0, y + 26.0), Vector2(x + width * 0.5, y), trim, 2.0)
	draw_line(Vector2(x + width * 0.5, y), Vector2(x + width + 8.0, y + 26.0), trim, 2.0)
	for wx in [x + 12.0, x + width - 24.0]:
		draw_rect(Rect2(wx, y + 42.0, 12.0, 18.0), Color("#242b32", 0.8))
		draw_line(Vector2(wx + 6.0, y + 42.0), Vector2(wx + 6.0, y + 60.0), trim, 1.0)
		draw_line(Vector2(wx, y + 51.0), Vector2(wx + 12.0, y + 51.0), trim, 1.0)

func _draw_village() -> void:
	var wall := Color("#635b4c", 0.72)
	var roof := Color("#3d3540", 0.82)
	var trim := Color("#b99a68", 0.72)
	_draw_house(185.0, 150.0, 92.0, wall, roof, trim)
	_draw_house(690.0, 174.0, 78.0, Color("#575747", 0.72), Color("#343a38", 0.82), trim)
	# The workshop facade is deliberately centered on the entrance trigger at x=900.
	_draw_house(850.0, 148.0, 100.0, Color("#66513f", 0.94), Color("#493744", 0.96), Color("#d0a56c", 0.92))
	_draw_workshop_entry()
	_draw_house(1260.0, 142.0, 108.0, wall, Color("#453742", 0.82), trim)
	_draw_house(1570.0, 180.0, 72.0, Color("#575747", 0.72), roof, trim)

func _draw_workshop_entry() -> void:
	# Stone surround, recessed timber door, lintel and warm forge-lit window.
	draw_rect(Rect2(878.0, 222.0, 44.0, 80.0), Color("#302b31"))
	draw_rect(Rect2(883.0, 229.0, 34.0, 73.0), Color("#9a704b"))
	draw_rect(Rect2(888.0, 235.0, 24.0, 67.0), Color("#29232b"))
	draw_rect(Rect2(892.0, 242.0, 16.0, 60.0), Color("#51382f"))
	draw_rect(Rect2(895.0, 246.0, 10.0, 52.0), Color("#76503a"))
	draw_circle(Vector2(904.0, 274.0), 2.0, Color("#e8c47d"))
	draw_rect(Rect2(873.0, 216.0, 54.0, 7.0), Color("#d0a56c"))
	draw_rect(Rect2(868.0, 224.0, 7.0, 78.0), Color("#8a674b"))
	draw_rect(Rect2(925.0, 224.0, 7.0, 78.0), Color("#8a674b"))
	draw_rect(Rect2(856.0, 183.0, 88.0, 18.0), Color("#211f29"))
	draw_rect(Rect2(860.0, 186.0, 80.0, 12.0), Color("#a77a4f"))
	draw_string(ThemeDB.fallback_font, Vector2(866.0, 195.0), "HUSKAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#fff0c9"))

func _draw_forest() -> void:
	for x in [150.0, 470.0, 850.0, 1210.0, 1580.0]:
		var trunk := Color("#142723", 0.8)
		var canopy := Color("#1d3930", 0.84)
		draw_rect(Rect2(x, 104.0 + fposmod(x, 3.0) * 12.0, 22.0, GROUND - 104.0), trunk)
		draw_circle(Vector2(x + 10.0, 116.0), 58.0, canopy)
		draw_circle(Vector2(x - 25.0, 145.0), 38.0, Color("#244638", 0.82))
		draw_circle(Vector2(x + 45.0, 151.0), 42.0, Color("#203e32", 0.82))
		draw_line(Vector2(x + 11.0, 170.0), Vector2(x - 24.0, 215.0), Color("#52654a", 0.75), 5.0)

func _draw_mountains() -> void:
	for i in range(7):
		var x := float(i) * 300.0 - 80.0
		var peak := 92.0 + float((i * 37) % 58)
		draw_colored_polygon(PackedVector2Array([Vector2(x, GROUND), Vector2(x + 145.0, peak), Vector2(x + 300.0, GROUND)]), Color("#354653", 0.72))
		draw_colored_polygon(PackedVector2Array([Vector2(x + 105.0, peak + 42.0), Vector2(x + 145.0, peak), Vector2(x + 188.0, peak + 44.0), Vector2(x + 164.0, peak + 35.0), Vector2(x + 145.0, peak + 22.0), Vector2(x + 128.0, peak + 39.0)]), Color("#c2d0ce", 0.72))

func _draw_manor() -> void:
	var stone := Color("#302838", 0.88)
	var trim := Color("#816575", 0.82)
	for x in [170.0, 720.0, 1290.0]:
		draw_rect(Rect2(x, 112.0, 250.0, GROUND - 112.0), stone)
		for wx in range(4):
			var px := x + 22.0 + float(wx) * 58.0
			draw_rect(Rect2(px, 145.0, 28.0, 46.0), Color("#171b2a", 0.9))
			draw_arc(Vector2(px + 14.0, 145.0), 14.0, PI, TAU, 12, trim, 2.0)
			draw_line(Vector2(px + 14.0, 147.0), Vector2(px + 14.0, 190.0), trim, 1.0)
		draw_rect(Rect2(x - 8.0, 105.0, 266.0, 8.0), trim)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 95.0, 112.0), Vector2(x + 125.0, 72.0), Vector2(x + 155.0, 112.0)]), Color("#292332", 0.9))

func _draw_swamp() -> void:
	for x in [170.0, 620.0, 1080.0, 1510.0]:
		var wood := Color("#293a30", 0.82)
		draw_rect(Rect2(x, 180.0, 112.0, 100.0), wood)
		draw_rect(Rect2(x - 10.0, 171.0, 132.0, 9.0), Color("#65704b", 0.84))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 14.0, 171.0), Vector2(x + 56.0, 137.0), Vector2(x + 126.0, 171.0)]), Color("#3d4935", 0.86))
		for wx in [x + 20.0, x + 72.0]:
			draw_rect(Rect2(wx, 202.0, 18.0, 22.0), Color("#b0a16a", 0.48))
		for px in [x + 12.0, x + 96.0]:
			draw_rect(Rect2(px, 280.0, 5.0, 22.0), Color("#202d27", 0.9))

func _draw_fortress() -> void:
	var stone := Color("#292b3b", 0.92)
	var red := Color("#813d54", 0.86)
	for x in [100.0, 500.0, 900.0, 1300.0, 1700.0]:
		draw_rect(Rect2(x, 125.0, 86.0, GROUND - 125.0), stone)
		draw_rect(Rect2(x - 8.0, 116.0, 102.0, 12.0), Color("#47404d", 0.92))
		for notch in range(3):
			draw_rect(Rect2(x + float(notch) * 32.0, 101.0, 18.0, 16.0), stone)
		draw_rect(Rect2(x + 37.0, 155.0, 12.0, 70.0), Color("#171c2a", 0.9))
		draw_line(Vector2(x + 43.0, 156.0), Vector2(x + 43.0, 224.0), red, 2.0)
		draw_rect(Rect2(x + 84.0, 145.0, 4.0, 45.0), red)

func _draw_sanctum() -> void:
	var stone := Color("#382a48", 0.88)
	var glow := Color("#bd7f9d", 0.86)
	for x in [140.0, 540.0, 940.0, 1340.0, 1740.0]:
		draw_rect(Rect2(x, 144.0, 34.0, 156.0), stone)
		draw_rect(Rect2(x + 82.0, 144.0, 34.0, 156.0), stone)
		draw_arc(Vector2(x + 58.0, 174.0), 58.0, PI, TAU, 24, glow, 5.0)
		draw_rect(Rect2(x + 53.0, 188.0, 10.0, 62.0), Color("#171a2c", 0.82))
		draw_circle(Vector2(x + 58.0, 174.0), 4.0, Color("#f0c0d3", 0.9))
