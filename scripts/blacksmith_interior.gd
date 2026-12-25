extends Node2D
var ambience_time := 0.0

func _ready() -> void:
	$Player.add_to_group("player")
	$Player.position = GameState.consume_transition_spawn(Vector2(180.0, 260.0))
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	queue_redraw()

func _draw() -> void:
	# A layered, warm workshop with strong material separation and a readable forge focal point.
	draw_rect(Rect2(0, 0, 1800, 360), Color("#171c27"))
	draw_rect(Rect2(0, 0, 1800, 250), Color("#252b36"))
	# Stone blocks, mortar and timber ribs.
	for y in [52, 112, 174, 232]:
		for x in range(0, 1800, 96):
			draw_rect(Rect2(x + (24 if int(y / 52) % 2 == 0 else 0), y, 3, 3), Color("#41414a"))
			draw_line(Vector2(x, y + 58), Vector2(x + 96, y + 58), Color("#191e28"), 2)
	for x in [90, 390, 690, 990, 1590]:
		draw_rect(Rect2(x, 38, 12, 212), Color("#493b35"))
		draw_rect(Rect2(x + 12, 38, 5, 212), Color("#806047"))
		draw_rect(Rect2(x - 8, 34, 36, 9), Color("#a17a50"))
	# Wall-mounted racks, weapon silhouettes and pegs.
	draw_rect(Rect2(230, 104, 470, 12), Color("#75533d"))
	draw_rect(Rect2(230, 184, 470, 10), Color("#75533d"))
	for x in [280, 370, 470, 570]:
		draw_rect(Rect2(x, 66, 8, 38), Color("#a9a39a"))
		draw_line(Vector2(x + 4, 70), Vector2(x + 4, 98), Color("#e0c58d"), 2)
		draw_circle(Vector2(x + 4, 64), 3, Color("#d2a66d"))
	# Coal bins and chimney behind the furnace.
	draw_rect(Rect2(1420, 74, 54, 178), Color("#34313a"))
	draw_rect(Rect2(1430, 36, 34, 42), Color("#51434a"))
	draw_rect(Rect2(1424, 30, 46, 8), Color("#967052"))
	draw_rect(Rect2(1490, 206, 78, 48), Color("#29252c"))
	for i in range(5):
		draw_circle(Vector2(1502 + i * 13, 205 - (i % 2) * 5), 8, Color("#343039"))
	# Forge body, masonry lip, firebox and animated ember core.
	draw_rect(Rect2(1110, 166, 270, 112), Color("#34303a"))
	draw_rect(Rect2(1120, 158, 250, 12), Color("#8b654b"))
	draw_rect(Rect2(1140, 132, 210, 44), Color("#5b4140"))
	draw_rect(Rect2(1170, 178, 150, 72), Color("#171820"))
	draw_rect(Rect2(1180, 188, 130, 52), Color("#30232a"))
	var glow := 0.55 + 0.18 * sin(ambience_time * 3.2)
	draw_circle(Vector2(1245, 221), 52.0, Color(1.0, 0.31, 0.10, glow * 0.12))
	draw_circle(Vector2(1245, 221), 36.0, Color(1.0, 0.31, 0.10, glow * 0.22))
	draw_circle(Vector2(1245, 221), 24.0, Color(1.0, 0.56, 0.18, glow))
	draw_colored_polygon(PackedVector2Array([Vector2(1226, 236), Vector2(1235, 207), Vector2(1247, 229), Vector2(1260, 198), Vector2(1271, 236)]), Color("#ffd17a", glow))
	# Anvil station in the foreground, aligned with the repair interaction trigger.
	draw_rect(Rect2(1050, 247, 108, 16), Color("#493c3c"))
	draw_rect(Rect2(1070, 232, 68, 17), Color("#8d9297"))
	draw_rect(Rect2(1084, 219, 42, 15), Color("#c0c4c1"))
	draw_colored_polygon(PackedVector2Array([Vector2(1080, 219), Vector2(1132, 219), Vector2(1146, 225), Vector2(1127, 231), Vector2(1086, 231)]), Color("#d0d1c8"))
	draw_rect(Rect2(1098, 231, 13, 25), Color("#5b4438"))
	# Hammer and tongs resting beside the anvil.
	draw_line(Vector2(1150, 205), Vector2(1170, 232), Color("#b8a58b"), 4)
	draw_rect(Rect2(1142, 198, 20, 8), Color("#777d83"))
	draw_line(Vector2(1167, 237), Vector2(1191, 216), Color("#9a8063"), 3)
	draw_line(Vector2(1167, 237), Vector2(1181, 244), Color("#9a8063"), 3)
	# Floor boards, stone threshold and workshop sign.
	draw_rect(Rect2(0, 278, 1800, 82), Color("#302b2b"))
	draw_rect(Rect2(0, 278, 1800, 5), Color("#b18a5c"))
	for x in range(0, 1800, 64):
		draw_line(Vector2(x, 284), Vector2(x + 30, 358), Color("#443a36"), 2)
	draw_rect(Rect2(70, 46, 110, 150), Color("#111721"))
	draw_rect(Rect2(82, 58, 86, 126), Color("#c18b50", 0.16))
	draw_string(ThemeDB.fallback_font, Vector2(91, 111), "HUSKAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e7c995"))
	draw_string(ThemeDB.fallback_font, Vector2(91, 133), "FORJA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f4d7a0"))
