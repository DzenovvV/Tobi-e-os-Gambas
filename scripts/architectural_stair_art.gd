extends Node2D
## Decorative architectural stair silhouette. It never supplies collision; traversal remains defined by level geometry.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "manor"
@export_range(64.0, 320.0, 1.0) var stair_width := 160.0
@export_range(32.0, 160.0, 1.0) var stair_rise := 80.0
@export_range(4, 12, 1) var step_count := 8

func _ready() -> void:
	z_index = -6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	var palette := _palette()
	var tread_width := stair_width / float(step_count)
	var tread_height := stair_rise / float(step_count)
	for index in range(step_count):
		var x := -stair_width * 0.5 + float(index) * tread_width
		var y := stair_rise * 0.5 - float(index + 1) * tread_height
		var tread := Rect2(x, y, tread_width + 1.0, tread_height)
		draw_rect(tread, palette["body"])
		draw_rect(Rect2(x, y, tread_width + 1.0, 2.0), palette["edge"])
		draw_rect(Rect2(x + 2.0, y + 3.0, maxf(0.0, tread_width - 4.0), 1.0), palette["light"])
		draw_rect(Rect2(x + tread_width - 2.0, y + 2.0, 2.0, tread_height - 2.0), palette["shade"])
	draw_rect(Rect2(-stair_width * 0.5, stair_rise * 0.5 - 3.0, stair_width, 3.0), palette["deep"])

func _palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"body": Color("#344638"), "edge": Color("#9aa96a"), "light": Color("#c0c58a"), "shade": Color("#1e302a"), "deep": Color("#17251f")}
		"mountains":
			return {"body": Color("#465663"), "edge": Color("#aab9b8"), "light": Color("#d8e1dc"), "shade": Color("#293946"), "deep": Color("#202c36")}
		"manor":
			return {"body": Color("#493b4c"), "edge": Color("#a98283"), "light": Color("#d0aa98"), "shade": Color("#302735"), "deep": Color("#211c29")}
		"swamp":
			return {"body": Color("#3b4937"), "edge": Color("#8d9860"), "light": Color("#b6b477"), "shade": Color("#26342b"), "deep": Color("#1b2822")}
		"fortress":
			return {"body": Color("#41404e"), "edge": Color("#a34f61"), "light": Color("#d08a8b"), "shade": Color("#292b39"), "deep": Color("#20212d")}
		"sanctum":
			return {"body": Color("#49384f"), "edge": Color("#bd7f9d"), "light": Color("#e4b5c8"), "shade": Color("#30243a"), "deep": Color("#211a2b")}
		_:
			return {"body": Color("#5c5547"), "edge": Color("#c0a16e"), "light": Color("#e0c78d"), "shade": Color("#393b36"), "deep": Color("#292b2a")}
