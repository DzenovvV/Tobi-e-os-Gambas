extends Node2D
## Optional post-boss archive: a quiet narrative chamber behind the covered portrait.
var ambience_time := 0.0

func _ready() -> void:
	$Player.position = GameState.consume_transition_spawn(Vector2(160.0, 260.0))

func _process(delta: float) -> void:
	ambience_time += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#111722"))
	draw_rect(Rect2(0, 0, 1800, 300), Color("#202936"))
	# Recessed stone blocks and tall ribs.
	for y in range(18, 286, 34):
		for x in range((int(y / 34) % 2) * 28, 1800, 56):
			draw_rect(Rect2(x, y, 53, 30), Color("#2b3541"))
			draw_line(Vector2(x + 2, y + 29), Vector2(x + 51, y + 29), Color("#151d29"), 2)
	for x in [90, 390, 690, 990, 1290, 1590]:
		draw_rect(Rect2(x, 24, 12, 266), Color("#111923"))
		draw_rect(Rect2(x + 12, 24, 4, 266), Color("#66717a", 0.65))
		draw_rect(Rect2(x - 8, 20, 36, 8), Color("#9b805d"))
	# Archive shelves and sealed folios.
	for shelf_x in [250, 1180, 1460]:
		draw_rect(Rect2(shelf_x - 8, 72, 176, 190), Color("#11131d"))
		draw_rect(Rect2(shelf_x, 82, 160, 8), Color("#886b51"))
		draw_rect(Rect2(shelf_x, 158, 160, 8), Color("#886b51"))
		draw_rect(Rect2(shelf_x, 234, 160, 8), Color("#886b51"))
		for row in range(3):
			for book in range(9):
				var bx := shelf_x + 7 + book * 17
				var by := 132 + row * 76 - (book % 3) * 5
				var book_color: Color = [Color("#74434a"), Color("#465e68"), Color("#9a7952"), Color("#51445f")][(book + row) % 4]
				draw_rect(Rect2(bx, by - 38, 12, 38), book_color)
				draw_rect(Rect2(bx + 2, by - 34, 2, 30), Color("#d3b982", 0.65))
	# A cold beam marks the record left by the exiled rabbit.
	var pulse := 0.75 + 0.25 * sin(ambience_time * 1.4)
	draw_colored_polygon(PackedVector2Array([
		Vector2(824, 24), Vector2(976, 24), Vector2(1080, 292), Vector2(720, 292)
	]), Color(0.48, 0.72, 0.86, 0.035 * pulse))
	draw_rect(Rect2(760, 202, 280, 10), Color("#5a463c"))
	draw_rect(Rect2(778, 212, 244, 8), Color("#342a2b"))
	draw_rect(Rect2(850, 170, 100, 30), Color("#8b755d"))
	draw_rect(Rect2(862, 164, 76, 6), Color("#d3c2a0"))
	draw_rect(Rect2(890, 150, 20, 14), Color("#c4d9df"))
	draw_circle(Vector2(900, 152), 28.0, Color(0.62, 0.82, 0.9, 0.045 * pulse))
	# The inscription is deliberately fragmentary: a clue, not the whole reveal.
	draw_string(ThemeDB.fallback_font, Vector2(770, 112), "REGISTRO DE EXILIO", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e0c18c"))
	draw_string(ThemeDB.fallback_font, Vector2(770, 132), "Ele conhecia os nomes. E vendeu cada um.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#c8d4d8"))
	draw_string(ThemeDB.fallback_font, Vector2(770, 148), "A sentenca foi escrita antes da partida.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#8fa4ae"))
	# Floor, threshold and restrained brass inlay.
	draw_rect(Rect2(0, 300, 1800, 60), Color("#171d27"))
	draw_rect(Rect2(0, 300, 1800, 5), Color("#9b805d"))
	for x in range(0, 1800, 48):
		draw_rect(Rect2(x, 310, 46, 42), Color("#34323a"))
		draw_rect(Rect2(x + 2, 312, 42, 2), Color("#74604c"))
		draw_line(Vector2(x + 22, 310), Vector2(x + 22, 352), Color("#1b2029"), 2)
	draw_rect(Rect2(0, 356, 1800, 4), Color("#0b1018"))
