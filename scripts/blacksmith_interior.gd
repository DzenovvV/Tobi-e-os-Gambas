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
	# A warm, enclosed workshop: layered stone, timber rafters and forge glow.
	draw_rect(Rect2(0, 0, 1800, 360), Color("#171c27"))
	draw_rect(Rect2(0, 0, 1800, 250), Color("#252b36"))
	for x in range(0, 1800, 96):
		draw_rect(Rect2(x, 0, 3, 250), Color("#343640"))
		draw_line(Vector2(x, 250), Vector2(x + 96, 250), Color("#171a22"), 2)
	for x in [90, 390, 690, 990, 1290, 1590]:
		draw_rect(Rect2(x, 38, 12, 212), Color("#493b35"))
		draw_rect(Rect2(x + 12, 38, 5, 212), Color("#806047"))
		draw_rect(Rect2(x - 8, 34, 36, 9), Color("#a17a50"))
	# Back wall shelves and weapon silhouettes.
	draw_rect(Rect2(230, 104, 470, 12), Color("#75533d"))
	draw_rect(Rect2(230, 184, 470, 10), Color("#75533d"))
	for x in [280, 370, 470, 570]:
		draw_rect(Rect2(x, 66, 8, 38), Color("#a9a39a"))
		draw_line(Vector2(x + 4, 70), Vector2(x + 4, 98), Color("#e0c58d"), 2)
	# The forge and its animated ember core.
	draw_rect(Rect2(1110, 166, 270, 112), Color("#34303a"))
	draw_rect(Rect2(1140, 132, 210, 44), Color("#5b4140"))
	draw_rect(Rect2(1170, 178, 150, 72), Color("#171820"))
	var glow := 0.55 + 0.18 * sin(ambience_time * 3.2)
	draw_circle(Vector2(1245, 221), 43.0, Color(1.0, 0.31, 0.10, glow * 0.24))
	draw_circle(Vector2(1245, 221), 24.0, Color(1.0, 0.56, 0.18, glow))
	draw_rect(Rect2(0, 278, 1800, 82), Color("#302b2b"))
	draw_rect(Rect2(0, 278, 1800, 5), Color("#b18a5c"))
	for x in range(0, 1800, 64):
		draw_line(Vector2(x, 284), Vector2(x + 30, 358), Color("#443a36"), 2)
	draw_rect(Rect2(70, 46, 110, 150), Color("#111721"))
	draw_rect(Rect2(82, 58, 86, 126), Color("#c18b50", 0.16))
	draw_string(ThemeDB.fallback_font, Vector2(91, 111), "HUSKAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e7c995"))
	draw_string(ThemeDB.fallback_font, Vector2(91, 133), "FORJA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f4d7a0"))
