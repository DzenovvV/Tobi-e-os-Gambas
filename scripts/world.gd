extends Node2D

func _ready() -> void:
	$Player.add_to_group("player")
	queue_redraw()

func _draw() -> void:
	# Fundo em camadas e silhuetas para a primeira área de exploração.
	draw_rect(Rect2(-100, 0, 2000, 360), Color("#111a20"))
	for i in range(14):
		var x := i * 155 - 40
		var h := 95 + ((i * 37) % 85)
		draw_rect(Rect2(x, 270 - h, 82, h), Color("#1b2b30"))
		draw_rect(Rect2(x + 12, 280 - h, 10, 35), Color("#26383a"))
		draw_rect(Rect2(x + 48, 280 - h + 18, 9, 28), Color("#26383a"))
	# Linha de horizonte e chão em blocos de pedra.
	draw_rect(Rect2(0, 302, 1800, 24), Color("#35413d"))
	for x in range(0, 1800, 32):
		draw_rect(Rect2(x, 302, 30, 5), Color("#596052"))
		draw_rect(Rect2(x + 4, 312, 12, 3), Color("#222e2e"))
	# Pequenas luzes quentes para quebrar a paleta fria.
	for i in range(9):
		var x := 95 + i * 190
		draw_rect(Rect2(x, 235 + (i % 3) * 15, 4, 8), Color("#c18b4d"))
