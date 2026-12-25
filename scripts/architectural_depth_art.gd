extends Node2D
## Mid-ground architectural wall bays add depth behind actors without affecting traversal.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "manor"
@export_range(2, 8, 1) var bay_count := 4

func _ready() -> void:
	z_index = -7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	if region_kind not in ["manor", "fortress", "sanctum"]:
		return
	var p := _palette()
	var spacing := 1800.0 / float(bay_count)
	_draw_backing_masonry(p)
	_draw_pier_joints(spacing, p)
	for index in range(bay_count):
		var center_x := spacing * (float(index) + 0.5)
		var width := spacing * 0.56
		var top := 118.0 + float(index % 2) * 12.0
		var wall := Rect2(center_x - width * 0.5, top, width, 184.0 - float(index % 2) * 12.0)
		draw_rect(wall, p["wall"])
		draw_rect(Rect2(wall.position.x, wall.position.y, 4.0, wall.size.y), p["shadow"])
		draw_rect(Rect2(wall.position.x + 4.0, wall.position.y, 2.0, wall.size.y), p["light"])
		draw_rect(Rect2(wall.position.x + 8.0, wall.position.y + 8.0, wall.size.x - 16.0, 3.0), p["trim"])
		var window_width := 24.0
		var window_height := 58.0
		var window_x := center_x - window_width * 0.5
		var window_y := top + 34.0
		draw_rect(Rect2(window_x - 4.0, window_y - 4.0, window_width + 8.0, window_height + 8.0), p["shadow"])
		draw_rect(Rect2(window_x, window_y, window_width, window_height), p["recess"])
		draw_arc(Vector2(center_x, window_y + 3.0), window_width * 0.5, PI, TAU, 12, p["trim"], 2.0)
		draw_rect(Rect2(center_x - 1.0, window_y + 2.0, 2.0, window_height - 4.0), p["mullion"])
		draw_rect(Rect2(window_x + 3.0, window_y + 12.0, window_width - 6.0, 2.0), p["mullion"])
		draw_rect(Rect2(center_x - 20.0, top + 104.0, 40.0, 3.0), p["trim"])
		draw_rect(Rect2(center_x - 15.0, top + 109.0, 30.0, 2.0), p["shadow"])

func _draw_backing_masonry(p: Dictionary) -> void:
	# Low-contrast stonework fills the gaps so the facade reads as one structure.
	var backing := Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.48)
	var seam := Color(p["light"].r, p["light"].g, p["light"].b, 0.16)
	draw_rect(Rect2(0.0, 112.0, 1800.0, 190.0), backing)
	for row in range(4):
		var y := 148.0 + float(row) * 44.0
		draw_rect(Rect2(0.0, y, 1800.0, 1.0), seam)
		for column in range(21):
			var offset := 0.0 if row % 2 == 0 else 42.0
			var x := float(column) * 86.0 + offset
			if x > 0.0 and x < 1800.0:
				draw_rect(Rect2(x, y - 18.0, 1.0, 18.0), seam)

func _draw_pier_joints(spacing: float, p: Dictionary) -> void:
	# Projecting piers visually join separate wall bays into one believable facade.
	for index in range(bay_count + 1):
		var x := spacing * float(index)
		var height := 190.0 if index % 2 == 0 else 178.0
		var top := 108.0 if index % 2 == 0 else 120.0
		var pier_width := 18.0
		draw_rect(Rect2(x - pier_width * 0.5 - 3.0, top, pier_width + 6.0, height), p["shadow"])
		draw_rect(Rect2(x - pier_width * 0.5, top + 2.0, pier_width, height - 4.0), p["wall"])
		draw_rect(Rect2(x - pier_width * 0.5 + 3.0, top + 3.0, 2.0, height - 8.0), p["light"])
		draw_rect(Rect2(x - 13.0, top - 3.0, 26.0, 7.0), p["shadow"])
		draw_rect(Rect2(x - 11.0, top - 2.0, 22.0, 3.0), p["trim"])
		draw_rect(Rect2(x - 14.0, top + height - 5.0, 28.0, 8.0), p["shadow"])
		draw_rect(Rect2(x - 12.0, top + height - 4.0, 24.0, 3.0), p["trim"])
	# A broken cornice gives the wall a readable horizontal construction line.
	for index in range(bay_count):
		var center_x := spacing * (float(index) + 0.5)
		var width := spacing * 0.56
		var top := 118.0 + float(index % 2) * 12.0
		draw_rect(Rect2(center_x - width * 0.5 - 2.0, top - 5.0, width + 4.0, 4.0), p["shadow"])
		draw_rect(Rect2(center_x - width * 0.5, top - 4.0, width, 2.0), p["trim"])

func _palette() -> Dictionary:
	match region_kind:
		"fortress":
			return {"wall": Color("#292b39", 0.82), "shadow": Color("#171b29", 0.92), "light": Color("#57505d", 0.82), "trim": Color("#a34f61", 0.82), "recess": Color("#171b2a", 0.94), "mullion": Color("#c27679", 0.72)}
		"sanctum":
			return {"wall": Color("#382a48", 0.82), "shadow": Color("#211a2b", 0.92), "light": Color("#694c68", 0.82), "trim": Color("#bd7f9d", 0.82), "recess": Color("#171326", 0.94), "mullion": Color("#e0a9c1", 0.72)}
		_:
			return {"wall": Color("#302838", 0.82), "shadow": Color("#211c29", 0.92), "light": Color("#604b60", 0.82), "trim": Color("#9a796b", 0.82), "recess": Color("#171b2a", 0.94), "mullion": Color("#c09b82", 0.72)}
