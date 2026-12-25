extends Node2D
# Pântano dos Gambás — árvores retorcidas, água escura e fungos luminosos.
func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#142321"))
	for i in range(9):
		var x := i * 220
		draw_rect(Rect2(x, 70 + (i % 3) * 28, 150, 5), Color("#53614b", 0.22))
	for i in range(10):
		var x := i * 205 + 28
		var trunk_h := 145 + (i % 3) * 22
		draw_rect(Rect2(x, 302 - trunk_h, 20, trunk_h), Color("#302b24"))
		draw_rect(Rect2(x + 5, 302 - trunk_h + 8, 5, trunk_h - 20), Color("#554632"))
		draw_rect(Rect2(x - 35, 168 + (i % 3) * 12, 48, 10), Color("#3c3528"))
		draw_rect(Rect2(x + 13, 142 + (i % 2) * 16, 52, 9), Color("#3c3528"))
		draw_rect(Rect2(x - 28, 168 + (i % 3) * 12, 7, 28), Color("#302b24"))
		draw_rect(Rect2(x + 56, 142 + (i % 2) * 16, 7, 24), Color("#302b24"))
	for i in range(8):
		var x := 80 + i * 225
		draw_rect(Rect2(x, 290, 68, 13), Color("#243e34"))
		draw_rect(Rect2(x + 8, 293, 48, 4), Color("#6b8054"))
		for reed in range(3):
			draw_rect(Rect2(x + reed * 17, 254 + reed * 8, 3, 39), Color("#596b43"))
			draw_rect(Rect2(x - 2 + reed * 17, 249 + reed * 8, 7, 7), Color("#9a9454"))
	for i in range(18):
		var x := (i * 103) % 1780
		draw_rect(Rect2(x, 260 + (i % 3) * 12, 5, 5), Color("#b1b66b"))
		draw_rect(Rect2(x - 2, 258 + (i % 3) * 12, 9, 2), Color("#d0c77b"))
	draw_rect(Rect2(0, 302, 1800, 58), Color("#2c3b30"))
	draw_rect(Rect2(0, 302, 1800, 5), Color("#798357"))
	for x in range(0, 1800, 40):
		draw_rect(Rect2(x, 310, 36, 18), Color("#43513a"))
		draw_rect(Rect2(x + 4, 312, 27, 2), Color("#68734a"))


func _ready() -> void:
	GameState.visit_region("SkunkSwamp")
	$Player.position = GameState.consume_transition_spawn($Player.position)
