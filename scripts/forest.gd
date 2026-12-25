extends Node2D
# Floresta Sombria — profundidade em camadas, raízes e vegetação pixelada.
func _draw() -> void:
	draw_rect(Rect2(-100, 0, 2100, 360), Color("#0d1719"))
	for i in range(22):
		var x := i * 94 - 40
		var h := 100 + ((i * 43) % 100)
		draw_rect(Rect2(x, 270 - h, 14, h), Color("#172b29"))
		draw_rect(Rect2(x - 20, 236 - h, 58, 32), Color("#203b32"))
		draw_rect(Rect2(x - 12, 210 - h, 42, 30), Color("#29483a"))
		draw_rect(Rect2(x - 2, 218 - h, 8, 7), Color("#496044"))
	for i in range(11):
		var x := i * 185 + 55
		var w := 18 + (i % 3) * 5
		draw_rect(Rect2(x, 116, w, 190), Color("#302720"))
		draw_rect(Rect2(x + 4, 122, 5, 172), Color("#59412d"))
		draw_rect(Rect2(x - 14, 190, 48, 12), Color("#46362a"))
		draw_rect(Rect2(x - 8, 292, 38, 10), Color("#72513a"))
	for i in range(28):
		var x := (i * 67) % 1780
		var y := 270 + (i % 4) * 7
		draw_rect(Rect2(x, y, 8, 18), Color("#344d37"))
		draw_rect(Rect2(x - 5, y + 5, 18, 8), Color("#49613d"))
		if i % 3 == 0:
			draw_rect(Rect2(x + 3, y - 7, 5, 7), Color("#c28b55"))
			draw_rect(Rect2(x + 1, y - 9, 9, 3), Color("#9e5946"))
	draw_rect(Rect2(0, 302, 1800, 58), Color("#202c25"))
	draw_rect(Rect2(0, 302, 1800, 5), Color("#64704a"))
	for x in range(0, 1800, 32):
		draw_rect(Rect2(x, 310, 28, 5), Color("#40513a"))
		draw_rect(Rect2(x + 7, 324, 13, 3), Color("#17221d"))


func _ready() -> void:
	GameState.visit_region("DarkForest")
	$Player.position = GameState.consume_transition_spawn($Player.position)
