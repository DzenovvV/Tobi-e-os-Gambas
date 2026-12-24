extends Node2D
# Vila dos Animais — fachadas de madeira, telhados e pedra em pixel art.
func _ready() -> void:
	$Player.add_to_group("player")
	queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(-100, 0, 2000, 360), Color("#18232b"))
	for i in range(8):
		var x := i * 260 - 70
		draw_polygon(PackedVector2Array([Vector2(x, 286), Vector2(x + 115, 145 + (i % 3) * 18), Vector2(x + 235, 286)]), PackedColorArray([Color("#263b3b")]))
	for i in range(6):
		var x := i * 310 + 25
		var y := 118 + (i % 2) * 28
		draw_rect(Rect2(x + 12, y + 38, 190, 150), Color("#171923"))
		draw_rect(Rect2(x + 20, y + 44, 174, 138), Color("#604331"))
		for beam in range(4):
			draw_rect(Rect2(x + 35 + beam * 42, y + 52, 8, 130), Color("#39272a"))
		draw_polygon(PackedVector2Array([Vector2(x, y + 48), Vector2(x + 108, y - 32), Vector2(x + 216, y + 48)]), PackedColorArray([Color("#75433a")]))
		draw_rect(Rect2(x + 87, y + 106, 42, 76), Color("#211b25"))
		draw_rect(Rect2(x + 94, y + 113, 28, 62), Color("#a66b42"))
		for wx in [x + 42, x + 145]:
			draw_rect(Rect2(wx, y + 75, 30, 34), Color("#211b25"))
			draw_rect(Rect2(wx + 4, y + 79, 22, 26), Color("#e2a45d"))
			draw_rect(Rect2(wx + 13, y + 79, 4, 26), Color("#51342e"))
		draw_rect(Rect2(x + 18, y + 180, 178, 7), Color("#b18a58"))
	for x in range(150, 1800, 360):
		draw_rect(Rect2(x, 88, 5, 45), Color("#33272a"))
		draw_rect(Rect2(x - 8, 124, 21, 7), Color("#9c754b"))
		draw_rect(Rect2(x - 5, 101, 15, 24), Color("#d28b4a"))
		draw_rect(Rect2(x - 2, 105, 9, 15), Color("#ffe0a0"))
	draw_rect(Rect2(0, 302, 1800, 58), Color("#292b30"))
	draw_rect(Rect2(0, 302, 1800, 6), Color("#b18b5e"))
	for y in range(310, 360, 24):
		for x in range((int(y / 24) % 2) * 24, 1800, 48):
			draw_rect(Rect2(x, y, 45, 20), Color("#56504a"))
			draw_rect(Rect2(x + 2, y + 2, 41, 2), Color("#807064"))
			draw_rect(Rect2(x, y + 20, 45, 3), Color("#1c2028"))
