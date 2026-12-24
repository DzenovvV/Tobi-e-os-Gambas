extends StaticBody2D

@export var required_ability := "dash"
@export var display_name := "Barreira antiga"

func _physics_process(_delta: float) -> void:
	if GameState.has_ability(required_ability):
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(-9, -34, 18, 34), Color("#302a39"))
	draw_rect(Rect2(-6, -31, 12, 28), Color("#65506e"))
	draw_rect(Rect2(-2, -27, 4, 20), Color("#c28b54"))
	draw_rect(Rect2(-12, -36, 24, 4), Color("#9b805d"))
