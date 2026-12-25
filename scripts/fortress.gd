extends Node2D

# Fortaleza Negra — pedra pesada, vitrais rubros e estandartes.
func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#11111b"))
	_draw_wall()
	_draw_arches()
	_draw_banners()
	_draw_floor()

func _draw_wall() -> void:
	draw_rect(Rect2(0, 0, 1800, 310), Color("#28232f"))
	for y in range(0, 304, 22):
		for x in range((int(y / 22) % 2) * 28, 1800, 56):
			draw_rect(Rect2(x, y, 53, 19), Color("#39313e"))
			draw_rect(Rect2(x + 2, y + 2, 49, 2), Color("#51414b"))
			draw_rect(Rect2(x, y + 19, 53, 3), Color("#171621"))
	for x in range(0, 1800, 225):
		draw_rect(Rect2(x, 0, 14, 306), Color("#17151f"))
		draw_rect(Rect2(x + 14, 0, 5, 306), Color("#66505a"))
		draw_rect(Rect2(x - 8, 292, 42, 12), Color("#8b6a5e"))

func _draw_arches() -> void:
	for x in range(75, 1800, 300):
		draw_rect(Rect2(x - 12, 38, 116, 258), Color("#17141f"))
		draw_rect(Rect2(x, 54, 92, 242), Color("#57404d"))
		draw_polygon(PackedVector2Array([Vector2(x - 8, 60), Vector2(x + 46, 0), Vector2(x + 100, 60)]), PackedColorArray([Color("#73505a")]))
		draw_rect(Rect2(x + 8, 70, 76, 214), Color("#1b1c2b"))
		draw_rect(Rect2(x + 15, 78, 62, 198), Color("#293044"))
		draw_rect(Rect2(x + 43, 78, 6, 198), Color("#5b3b4b"))
		draw_rect(Rect2(x + 15, 166, 62, 6), Color("#5b3b4b"))
		draw_rect(Rect2(x - 17, 286, 126, 12), Color("#a17a62"))

func _draw_banners() -> void:
	for x in range(190, 1800, 450):
		draw_rect(Rect2(x, 28, 8, 116), Color("#a88761"))
		draw_rect(Rect2(x - 24, 42, 56, 112), Color("#762e3d"))
		draw_rect(Rect2(x - 19, 47, 46, 96), Color("#a0444b"))
		draw_polygon(PackedVector2Array([Vector2(x - 24, 154), Vector2(x + 32, 154), Vector2(x + 4, 177)]), PackedColorArray([Color("#762e3d")]))
		draw_rect(Rect2(x - 3, 62, 14, 56), Color("#d0a15d"))
		draw_rect(Rect2(x - 11, 86, 30, 8), Color("#d0a15d"))

func _draw_floor() -> void:
	draw_rect(Rect2(0, 300, 1800, 60), Color("#211b28"))
	draw_rect(Rect2(0, 300, 1800, 6), Color("#b28a63"))
	for x in range(0, 1800, 48):
		draw_rect(Rect2(x, 308, 46, 22), Color("#493742"))
		draw_rect(Rect2(x + 2, 310, 42, 2), Color("#806052"))
		draw_rect(Rect2(x, 332, 46, 24), Color("#392c39"))
		draw_rect(Rect2(x + 20, 308, 2, 22), Color("#201923"))
	draw_rect(Rect2(0, 356, 1800, 4), Color("#0d0d16"))


func _ready() -> void:
	GameState.visit_region("BlackFortress")
	$Player.position = GameState.consume_transition_spawn($Player.position)
