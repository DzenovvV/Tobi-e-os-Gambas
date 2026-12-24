extends Node2D

func _draw() -> void:
	draw_rect(Rect2(-100, 0, 2100, 360), Color("#111923"))
	# Cordilheiras em planos sucessivos.
	for i in range(9):
		var x := i * 245 - 80
		var peak := 55 + (i % 3) * 24
		var ridge := PackedVector2Array([
			Vector2(x - 100, 302), Vector2(x + 25, peak),
			Vector2(x + 125, 302)
		])
		draw_colored_polygon(ridge, Color("#263747"))
		var snow := PackedVector2Array([
			Vector2(x + 25, peak), Vector2(x + 2, peak + 48),
			Vector2(x + 27, peak + 34), Vector2(x + 48, peak + 53)
		])
		draw_colored_polygon(snow, Color("#a8bac2"))
	# Paredões e pinheiros próximos à trilha.
	for i in range(14):
		var x := i * 137 + 25
		draw_rect(Rect2(x, 178, 15, 124), Color("#3b4650"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 22, 210), Vector2(x + 7, 135 + (i % 3) * 9),
			Vector2(x + 36, 210)
		]), Color("#263b3b"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 16, 177), Vector2(x + 7, 112 + (i % 3) * 9),
			Vector2(x + 30, 177)
		]), Color("#31504a"))
	draw_rect(Rect2(0, 302, 1800, 24), Color("#454b4b"))
	for x in range(0, 1800, 36):
		draw_rect(Rect2(x, 302, 30, 4), Color("#77817b"))
		draw_rect(Rect2(x + 9, 316, 14, 3), Color("#293239"))
