extends Node2D

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#11131e"))
	for i in range(8):
		var x := float(i) * 250.0
		draw_rect(Rect2(x + 20, 40, 42, 276), Color("#272538"))
		draw_rect(Rect2(x + 28, 58, 26, 250), Color("#3a2c3d"))
		draw_polygon(PackedVector2Array([Vector2(x, 42), Vector2(x + 41, 0), Vector2(x + 82, 42)]), PackedColorArray([Color("#393047")]))
		draw_rect(Rect2(x + 33, 120, 16, 76), Color("#a34d48"))
	draw_rect(Rect2(0, 316, 1800, 44), Color("#302b38"))
	draw_rect(Rect2(0, 316, 1800, 5), Color("#9b7471"))
