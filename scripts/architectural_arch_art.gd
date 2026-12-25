extends Node2D
## Decorative gothic arch frame for regional entrances and hidden galleries; no collision is created.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "manor"
@export_range(64.0, 220.0, 1.0) var opening_width := 128.0
@export_range(56.0, 180.0, 1.0) var opening_height := 104.0

func _ready() -> void:
	z_index = -5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	var p := _palette()
	var half := opening_width * 0.5
	var radius := half
	var spring_y := -opening_height * 0.5 + radius * 0.72
	var points := PackedVector2Array()
	for index in range(25):
		var angle := PI + PI * float(index) / 24.0
		points.append(Vector2(cos(angle) * radius, spring_y + sin(angle) * radius * 0.72))
	draw_polyline(points, p["shadow"], 12.0, false)
	draw_polyline(points, p["edge"], 7.0, false)
	draw_polyline(points, p["light"], 2.0, false)
	for side in [-1.0, 1.0]:
		var x := side * (half - 4.0)
		draw_rect(Rect2(x - 7.0, spring_y, 14.0, opening_height * 0.5 - spring_y), p["shadow"])
		draw_rect(Rect2(x - 4.0, spring_y, 8.0, opening_height * 0.5 - spring_y), p["body"])
		draw_rect(Rect2(x - 5.0, spring_y, 2.0, opening_height * 0.5 - spring_y), p["light"])
		for band in range(3):
			var band_y := spring_y + 12.0 + float(band) * 20.0
			draw_rect(Rect2(x - 7.0, band_y, 14.0, 2.0), p["edge"])
	draw_rect(Rect2(-half - 10.0, opening_height * 0.5 - 5.0, opening_width + 20.0, 6.0), p["shadow"])
	draw_rect(Rect2(-half - 8.0, opening_height * 0.5 - 5.0, opening_width + 16.0, 2.0), p["edge"])

func _palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"body": Color("#344638"), "edge": Color("#82945b"), "light": Color("#c0c58a"), "shadow": Color("#17251f")}
		"mountains":
			return {"body": Color("#465663"), "edge": Color("#9aaeb0"), "light": Color("#d8e1dc"), "shadow": Color("#202c36")}
		"manor":
			return {"body": Color("#493b4c"), "edge": Color("#a98283"), "light": Color("#d0aa98"), "shadow": Color("#211c29")}
		"swamp":
			return {"body": Color("#3b4937"), "edge": Color("#8d9860"), "light": Color("#b6b477"), "shadow": Color("#1b2822")}
		"fortress":
			return {"body": Color("#41404e"), "edge": Color("#a34f61"), "light": Color("#d08a8b"), "shadow": Color("#20212d")}
		"sanctum":
			return {"body": Color("#49384f"), "edge": Color("#bd7f9d"), "light": Color("#e4b5c8"), "shadow": Color("#211a2b")}
		_:
			return {"body": Color("#5c5547"), "edge": Color("#c0a16e"), "light": Color("#e0c78d"), "shadow": Color("#292b2a")}
