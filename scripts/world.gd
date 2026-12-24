extends Node2D

const BACKDROP: Texture2D = preload("res://assets/village_background.svg")
const WORLD_WIDTH := 1920.0
const TILE_WIDTH := 640.0

var ambience_time := 0.0

func _ready() -> void:
	$Player.add_to_group("player")
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	queue_redraw()

func _draw() -> void:
	# Three connected painted panels keep the village continuous as the camera travels.
	for panel in range(3):
		draw_texture(BACKDROP, Vector2(float(panel) * TILE_WIDTH, 0.0))

	# A darker near-ground silhouette gives the scene depth without hiding collision.
	for x in range(0, int(WORLD_WIDTH), 160):
		var phase := float(x) * 0.031
		var sway := sin(ambience_time * 1.3 + phase) * 1.4
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x, 303), Vector2(x + 14, 282 + sway),
				Vector2(x + 29, 303), Vector2(x + 47, 287 - sway),
				Vector2(x + 66, 303)
			]),
			Color("#26392f")
		)

	# Foreground stones, weeds and broken fence posts are placed on a coarse pixel grid.
	for x in range(35, int(WORLD_WIDTH), 93):
		var offset := int(x / 93) % 3
		draw_rect(Rect2(x, 315 + offset * 8, 24, 4), Color("#777064"))
		draw_rect(Rect2(x + 3, 312 + offset * 8, 15, 2), Color("#a28a69"))
		draw_rect(Rect2(x + 35, 297, 3, 9), Color("#526447"))
		draw_rect(Rect2(x + 39, 293, 4, 13), Color("#344b38"))

	# Warm pools of light beneath the lanterns.
	for x in [15, 205, 402, 620, 655, 845, 1042, 1260, 1295, 1485, 1682, 1900]:
		var pulse := 0.88 + 0.12 * sin(ambience_time * 2.2 + float(x))
		draw_circle(Vector2(float(x), 231), 13.0, Color(1.0, 0.67, 0.32, 0.035 * pulse))
		draw_circle(Vector2(float(x), 231), 5.0, Color(1.0, 0.76, 0.45, 0.055 * pulse))

	# Ground lip and a crisp highlight establish a consistent platform edge.
	draw_rect(Rect2(0, 300, WORLD_WIDTH, 3), Color("#c0a078"))
	draw_rect(Rect2(0, 303, WORLD_WIDTH, 2), Color("#171f26"))
