extends Node2D

@onready var story_panel: ColorRect = $Story/Panel
@onready var victory_panel: ColorRect = $Victory/Panel

func _ready() -> void:
	GameState.visit_region("RabbitSanctum")
	$Player.position = GameState.consume_transition_spawn($Player.position)
	victory_panel.visible = false
	$ExiledRabbit.defeated_boss.connect(_on_final_boss_defeated)
	_hide_opening_dialogue()

func _hide_opening_dialogue() -> void:
	await get_tree().create_timer(6.0).timeout
	if is_instance_valid(story_panel):
		story_panel.visible = false

func _on_final_boss_defeated() -> void:
	story_panel.visible = false
	victory_panel.visible = true

# Santuário do Exílio: salão ancestral com vitrais violeta e pedra negra.
func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#100e19"))
	_draw_stone()
	_draw_vitrals()
	_draw_statues()
	_draw_floor()

func _draw_stone() -> void:
	draw_rect(Rect2(0, 0, 1800, 306), Color("#211c2b"))
	for y in range(0, 304, 24):
		for x in range((int(y / 24) % 2) * 24, 1800, 48):
			draw_rect(Rect2(x, y, 45, 21), Color("#30283a"))
			draw_rect(Rect2(x + 2, y + 2, 41, 2), Color("#4a3a50"))
			draw_rect(Rect2(x, y + 21, 45, 3), Color("#15121e"))
	for x in range(0, 1800, 240):
		draw_rect(Rect2(x, 0, 12, 304), Color("#15121e"))
		draw_rect(Rect2(x + 12, 0, 4, 304), Color("#64455f"))

func _draw_vitrals() -> void:
	for x in [145, 735, 1325]:
		draw_rect(Rect2(x - 12, 20, 144, 204), Color("#0b0b13"))
		draw_rect(Rect2(x - 5, 27, 130, 190), Color("#70506f"))
		draw_polygon(PackedVector2Array([Vector2(x, 205), Vector2(x + 60, 35), Vector2(x + 120, 205)]), PackedColorArray([Color("#392b58")]))
		draw_rect(Rect2(x + 12, 48, 106, 150), Color("#28233f"))
		draw_line(Vector2(x + 60, 28), Vector2(x + 60, 215), Color("#b17c9c"), 4)
		draw_line(Vector2(x, 122), Vector2(x + 120, 122), Color("#a16e91"), 3)
		draw_rect(Rect2(x + 18, 65, 12, 90), Color("#69406b"))
		draw_rect(Rect2(x + 90, 65, 12, 90), Color("#69406b"))
		draw_rect(Rect2(x - 18, 215, 156, 8), Color("#a37a86"))

func _draw_statues() -> void:
	for x in range(330, 1800, 480):
		draw_rect(Rect2(x, 130, 42, 160), Color("#17151f"))
		draw_rect(Rect2(x + 5, 140, 32, 145), Color("#514052"))
		draw_circle(Vector2(x + 21, 120), 17, Color("#6d5267"))
		draw_rect(Rect2(x + 12, 113, 18, 8), Color("#b48a9b"))
		draw_rect(Rect2(x - 9, 286, 60, 12), Color("#927080"))

func _draw_floor() -> void:
	draw_rect(Rect2(0, 300, 1800, 60), Color("#1d1727"))
	draw_rect(Rect2(0, 300, 1800, 6), Color("#b18a91"))
	for x in range(0, 1800, 48):
		draw_rect(Rect2(x, 308, 46, 22), Color("#493449"))
		draw_rect(Rect2(x + 2, 310, 42, 2), Color("#79566e"))
		draw_rect(Rect2(x, 332, 46, 24), Color("#302638"))
		draw_rect(Rect2(x + 20, 308, 2, 22), Color("#17121f"))
	draw_rect(Rect2(0, 356, 1800, 4), Color("#090910"))
