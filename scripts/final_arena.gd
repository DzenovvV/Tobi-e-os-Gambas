extends Node2D

@onready var story_panel: ColorRect = $Story/Panel
@onready var victory_panel: ColorRect = $Victory/Panel

func _ready() -> void:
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

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1800, 360), Color("#100d1b"))
	for i in range(9):
		var x := float(i) * 220.0
		draw_rect(Rect2(x + 22, 24, 34, 292), Color("#282137"))
		draw_rect(Rect2(x + 29, 44, 20, 270), Color("#46304f"))
		draw_polygon(PackedVector2Array([Vector2(x, 28), Vector2(x + 39, 0), Vector2(x + 78, 28)]), PackedColorArray([Color("#51334f")]))
		draw_rect(Rect2(x + 34, 116, 10, 74), Color("#9a405d"))
	draw_rect(Rect2(0, 316, 1800, 44), Color("#30263b"))
	draw_rect(Rect2(0, 316, 1800, 5), Color("#a36a86"))
