extends Node2D

func _draw() -> void:
	var sky := Color("#171a27")
	draw_rect(Rect2(0, 0, 1800, 360), sky)
	for i in range(9):
		var x := float(i) * 220.0
		draw_rect(Rect2(x, 72, 150, 254), Color("#252638"))
		draw_rect(Rect2(x + 14, 90, 122, 220), Color("#343044"))
		draw_rect(Rect2(x + 34, 120, 30, 68), Color("#b46d50"))
		draw_rect(Rect2(x + 88, 120, 30, 68), Color("#b46d50"))
		draw_rect(Rect2(x + 55, 238, 42, 88), Color("#171521"))
		draw_rect(Rect2(x + 40, 206, 72, 8), Color("#716078"))
	for i in range(12):
		var x := float(i) * 155.0
		draw_line(Vector2(x, 0), Vector2(x, 54), Color("#55445b"), 3.0)
		draw_circle(Vector2(x, 58), 8, Color("#d19a63"))
	draw_rect(Rect2(0, 316, 1800, 44), Color("#39303b"))
	draw_rect(Rect2(0, 316, 1800, 5), Color("#8d7484"))
