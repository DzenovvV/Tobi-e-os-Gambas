extends Node2D

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#182a29"))
	for i in range(10):
		var x := float(i) * 205.0
		draw_rect(Rect2(x, 72, 125, 245), Color("#263a32"))
		draw_line(Vector2(x + 20, 70), Vector2(x - 5, 220), Color("#50664b"), 7.0)
		draw_line(Vector2(x + 95, 74), Vector2(x + 135, 220), Color("#50664b"), 8.0)
		draw_circle(Vector2(x + 55, 120), 26, Color("#344c3c"))
		draw_circle(Vector2(x + 100, 150), 20, Color("#344c3c"))
	for i in range(8):
		var x := 80.0 + float(i) * 225.0
		draw_ellipse_placeholder(x)
	draw_rect(Rect2(0, 316, 1800, 44), Color("#34453a"))
	draw_rect(Rect2(0, 316, 1800, 5), Color("#73845b"))

func draw_ellipse_placeholder(x: float) -> void:
	draw_circle(Vector2(x, 310), 28, Color("#415d48"))
	draw_circle(Vector2(x + 12, 306), 16, Color("#61754d"))
