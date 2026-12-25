extends Node2D
# Montanhas Rochosas — picos, penhascos e pinheiros em pixel art.
func _ready() -> void:
	# RegionalBackdrop owns the sky; keep mountain silhouettes behind architecture,
	# landmarks, lighting and the pixel-art floor instead of painting over them.
	z_index = -10
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	for i in range(10):
		var x := i * 215 - 90
		var peak := 42 + (i % 4) * 19
		draw_polygon(PackedVector2Array([Vector2(x - 90, 304), Vector2(x + 30, peak), Vector2(x + 150, 304)]), PackedColorArray([Color("#263747")]))
		draw_polygon(PackedVector2Array([Vector2(x + 30, peak), Vector2(x + 5, peak + 54), Vector2(x + 30, peak + 40), Vector2(x + 58, peak + 57)]), PackedColorArray([Color("#aabac1")]))
	for i in range(8):
		var x := i * 250 - 20
		draw_rect(Rect2(x, 170, 68, 135), Color("#35424a"))
		draw_rect(Rect2(x + 8, 182, 12, 110), Color("#59636a"))
		draw_rect(Rect2(x + 24, 202, 30, 9), Color("#242f38"))
		draw_rect(Rect2(x - 8, 294, 90, 10), Color("#7a7c76"))
	for i in range(17):
		var x := i * 112 + 18
		var h := 70 + (i % 4) * 13
		draw_rect(Rect2(x + 8, 302 - h, 8, h), Color("#3d3b34"))
		for layer in range(3):
			var yy := 302 - h + layer * 25
			var half := 19 + layer * 9
			draw_polygon(PackedVector2Array([Vector2(x + 12, yy - 18), Vector2(x + 12 - half, yy + 18), Vector2(x + 12 + half, yy + 18)]), PackedColorArray([Color("#315149")]))
	draw_rect(Rect2(0, 302, 1800, 58), Color("#353c40"))
	draw_rect(Rect2(0, 302, 1800, 5), Color("#aab0a9"))
	for x in range(0, 1800, 36):
		draw_rect(Rect2(x, 310, 31, 18), Color("#596268"))
		draw_rect(Rect2(x + 3, 312, 24, 2), Color("#879197"))


func _ready() -> void:
	GameState.visit_region("RockyMountains")
	$Player.position = GameState.consume_transition_spawn($Player.position)
