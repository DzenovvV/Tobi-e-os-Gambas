extends Node2D
## Decorative surface treatment for the main ground slab. No physics or collision changes.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"

func _ready() -> void:
	z_index = -1
	queue_redraw()

func _draw() -> void:
	var p := _palette()
	draw_rect(Rect2(-900.0, -24.0, 1800.0, 48.0), p.base)
	draw_rect(Rect2(-900.0, -25.0, 1800.0, 5.0), p.top)
	draw_line(Vector2(-900.0, -20.0), Vector2(900.0, -20.0), p.edge, 1.5)
	for i in range(30):
		var x := -870.0 + float(i) * 60.0
		var seam_y := -12.0 + float((i * 17) % 22)
		draw_line(Vector2(x, seam_y), Vector2(x + 18.0 + float(i % 4) * 4.0, seam_y + 3.0), p.seam, 1.0)
		draw_line(Vector2(x + 30.0, 4.0 + float(i % 3) * 5.0), Vector2(x + 48.0, 7.0 + float(i % 3) * 5.0), p.highlight, 1.0)
		match region_kind:
			"village":
				draw_rect(Rect2(x + 5.0, -23.0, 3.0, 2.0), p.accent)
				draw_line(Vector2(x + 12.0, 18.0), Vector2(x + 23.0, 16.0), p.accent, 1.0)
			"forest":
				draw_line(Vector2(x + 8.0, -22.0), Vector2(x + 13.0, -27.0), p.accent, 1.5)
				draw_line(Vector2(x + 13.0, -27.0), Vector2(x + 18.0, -22.0), p.accent, 1.0)
			"mountains":
				draw_colored_polygon(PackedVector2Array([Vector2(x + 8.0, -20.0), Vector2(x + 14.0, -25.0), Vector2(x + 20.0, -20.0)]), p.accent)
			"manor":
				draw_line(Vector2(x + 9.0, -22.0), Vector2(x + 14.0, -18.0), p.accent, 1.0)
				draw_line(Vector2(x + 14.0, -18.0), Vector2(x + 19.0, -22.0), p.accent, 1.0)
			"swamp":
				draw_circle(Vector2(x + 15.0, -22.0), 1.5, p.accent)
				draw_line(Vector2(x + 25.0, 13.0), Vector2(x + 39.0, 11.0), p.accent, 1.0)
			"fortress":
				draw_rect(Rect2(x + 8.0, -23.0, 14.0, 2.0), p.accent)
			"sanctum":
				draw_line(Vector2(x + 14.0, -25.0), Vector2(x + 14.0, -19.0), p.accent, 1.0)
				draw_line(Vector2(x + 11.0, -22.0), Vector2(x + 17.0, -22.0), p.accent, 1.0)

func _palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"base": Color("#182b29"), "top": Color("#526b45"), "edge": Color("#a0ad70"), "seam": Color("#30453a"), "highlight": Color("#71865a"), "accent": Color("#9eae68")}
		"mountains":
			return {"base": Color("#303b48"), "top": Color("#8b9da4"), "edge": Color("#d0d8d4"), "seam": Color("#465563"), "highlight": Color("#71838e"), "accent": Color("#c5d1cf")}
		"manor":
			return {"base": Color("#302735"), "top": Color("#665064"), "edge": Color("#b18b78"), "seam": Color("#493947"), "highlight": Color("#80677a"), "accent": Color("#c09b82")}
		"swamp":
			return {"base": Color("#26372e"), "top": Color("#68764b"), "edge": Color("#a0a36a"), "seam": Color("#394b38"), "highlight": Color("#536746"), "accent": Color("#b0b36e")}
		"fortress":
			return {"base": Color("#292b39"), "top": Color("#5d5260"), "edge": Color("#a34f61"), "seam": Color("#3c3948"), "highlight": Color("#71616b"), "accent": Color("#c27679")}
		"sanctum":
			return {"base": Color("#30243a"), "top": Color("#74516d"), "edge": Color("#d29ab1"), "seam": Color("#49334e"), "highlight": Color("#8c6484"), "accent": Color("#e0a9c1")}
		_:
			return {"base": Color("#41413d"), "top": Color("#8a805f"), "edge": Color("#d4bd86"), "seam": Color("#5a5548"), "highlight": Color("#a1956b"), "accent": Color("#e0c78d")}
