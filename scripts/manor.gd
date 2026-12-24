extends Node2D

# Mansão Abandonada — interior gótico em pixel art, desenhado em blocos
# alinhados à grelha para manter os pixels nítidos em qualquer escala.
const WALL := Color("#211d25")
const STONE := Color("#514047")
const STONE_LIGHT := Color("#80645a")
const WOOD_DARK := Color("#241923")
const WOOD := Color("#49302b")
const WOOD_LIGHT := Color("#76503a")
const GOLD := Color("#c18b4e")
const SHADOW := Color("#100f18")

func _draw() -> void:
	_draw_backdrop()
	_draw_stonework()
	_draw_window(112, 54)
	_draw_shelves(430, 26, 210, 270)
	_draw_shelves(1120, 18, 250, 280)
	_draw_wall_panels()
	_draw_lamps()
	_draw_floor()

func _draw_backdrop() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), WALL)
	draw_rect(Rect2(0, 0, 1800, 300), Color("#302731"))
	for y in range(0, 300, 24):
		for x in range((int(y / 24) % 2) * 20, 1800, 40):
			draw_rect(Rect2(x, y, 38, 21), Color("#3b3039"))
			draw_rect(Rect2(x, y + 20, 38, 2), Color("#211d27"))
	# Profundidade no alto, como vigas de uma biblioteca antiga.
	for x in range(0, 1800, 160):
		draw_rect(Rect2(x, 0, 8, 302), Color("#211923"))
		draw_rect(Rect2(x + 8, 0, 3, 302), Color("#594047"))

func _draw_stonework() -> void:
	for x in range(0, 1800, 300):
		draw_rect(Rect2(x + 8, 0, 18, 304), Color("#211a25"))
		draw_rect(Rect2(x + 27, 0, 5, 304), Color("#68504d"))
		draw_rect(Rect2(x - 5, 0, 44, 12), Color("#80645a"))
		draw_rect(Rect2(x - 2, 12, 38, 5), Color("#30232d"))

func _draw_window(x: int, y: int) -> void:
	draw_rect(Rect2(x - 12, y - 12, 174, 198), Color("#17151e"))
	draw_rect(Rect2(x - 5, y - 5, 160, 184), Color("#9b795b"))
	draw_rect(Rect2(x, y, 150, 174), Color("#171d2a"))
	# Vidro rachado com luar frio.
	draw_rect(Rect2(x + 8, y + 8, 134, 158), Color("#263446"))
	draw_rect(Rect2(x + 14, y + 14, 122, 146), Color("#344454"))
	draw_polygon(PackedVector2Array([Vector2(x + 14, y + 14), Vector2(x + 70, y + 14), Vector2(x + 40, y + 72), Vector2(x + 14, y + 96)]), PackedColorArray([Color("#526273")]))
	draw_line(Vector2(x + 78, y + 8), Vector2(x + 62, y + 164), Color("#b5a18a"), 3)
	draw_line(Vector2(x + 8, y + 91), Vector2(x + 142, y + 76), Color("#9b8a7d"), 2)
	draw_line(Vector2(x + 62, y + 164), Vector2(x + 90, y + 118), Color("#a69a8b"), 2)
	draw_rect(Rect2(x + 70, y, 8, 174), Color("#332832"))
	draw_rect(Rect2(x, y + 84, 150, 7), Color("#332832"))
	draw_rect(Rect2(x - 15, y + 174, 180, 10), GOLD)

func _draw_shelves(x: int, y: int, w: int, h: int) -> void:
	draw_rect(Rect2(x - 8, y - 8, w + 16, h + 16), SHADOW)
	draw_rect(Rect2(x, y, w, h), WOOD_DARK)
	draw_rect(Rect2(x + 7, y + 7, w - 14, h - 14), WOOD)
	for row in range(4):
		var yy := y + 14 + row * 62
		draw_rect(Rect2(x + 8, yy + 43, w - 16, 8), WOOD_LIGHT)
		draw_rect(Rect2(x + 8, yy + 51, w - 16, 3), GOLD)
		var bx := x + 14
		while bx < x + w - 18:
			var bw := 9 + ((bx + row * 7) % 13)
			var bh := 24 + ((bx * 3 + row * 11) % 18)
			var colors := [Color("#6c3934"), Color("#9a7146"), Color("#354b50"), Color("#51384e"), Color("#b08a58"), Color("#39443b")]
			var c: Color = colors[(int(bx / 7) + row) % colors.size()]
			draw_rect(Rect2(bx, yy + 43 - bh, bw, bh), c)
			draw_rect(Rect2(bx + 2, yy + 43 - bh + 3, 2, bh - 7), Color("#d0a36a", 0.55))
			bx += bw + 3
	# Moldura e cantos entalhados.
	draw_rect(Rect2(x - 5, y - 5, w + 10, 7), GOLD)
	draw_rect(Rect2(x - 5, y + h - 3, w + 10, 8), WOOD_LIGHT)
	draw_rect(Rect2(x, y, 5, h), WOOD_LIGHT)
	draw_rect(Rect2(x + w - 5, y, 5, h), WOOD_DARK)

func _draw_wall_panels() -> void:
	for x in range(300, 1800, 300):
		draw_rect(Rect2(x, 210, 104, 92), Color("#29212b"))
		draw_rect(Rect2(x + 6, 216, 92, 80), Color("#634b48"))
		draw_rect(Rect2(x + 12, 222, 80, 68), Color("#302632"))
		draw_rect(Rect2(x + 18, 228, 68, 56), Color("#47333b"))
		draw_rect(Rect2(x + 48, 228, 7, 56), GOLD)
		draw_rect(Rect2(x + 12, 248, 80, 5), Color("#8d6b50"))

func _draw_lamps() -> void:
	for x in range(260, 1800, 360):
		draw_rect(Rect2(x - 3, 42, 6, 44), Color("#31242b"))
		draw_rect(Rect2(x - 11, 78, 22, 7), GOLD)
		draw_rect(Rect2(x - 7, 54, 14, 25), Color("#b87842"))
		draw_rect(Rect2(x - 4, 48, 8, 8), Color("#ffe0a0"))
		draw_rect(Rect2(x - 18, 88, 36, 2), Color("#d79b55", 0.4))

func _draw_floor() -> void:
	draw_rect(Rect2(0, 300, 1800, 60), Color("#241b25"))
	draw_rect(Rect2(0, 300, 1800, 6), Color("#b18a58"))
	for x in range(0, 1800, 48):
		draw_rect(Rect2(x, 308, 46, 23), Color("#59413a"))
		draw_rect(Rect2(x + 2, 310, 42, 2), Color("#8b6345"))
		draw_rect(Rect2(x, 333, 46, 23), Color("#49352f"))
		draw_rect(Rect2(x + 22, 308, 2, 23), Color("#2a2028"))
		draw_rect(Rect2(x + 2, 335, 42, 2), Color("#72503c"))
	draw_rect(Rect2(0, 356, 1800, 4), Color("#120f18"))
