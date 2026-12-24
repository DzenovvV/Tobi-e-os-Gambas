extends Node2D

func _draw() -> void:
	draw_rect(Rect2(-100, 0, 2100, 360), Color("#101b1c"))
	# Névoa distante e copas em planos de profundidade.
	for i in range(18):
		var x := i * 118 - 35
		var h := 115 + ((i * 43) % 95)
		draw_rect(Rect2(x, 270 - h, 18, h), Color("#1a302b"))
		draw_rect(Rect2(x - 22, 245 - h, 62, 38), Color("#203b32"))
		draw_rect(Rect2(x - 12, 220 - h, 42, 34), Color("#29483a"))
		draw_rect(Rect2(x + 5, 275 - h, 4, 28), Color("#536044"))
	# Troncos e raízes próximos da trilha.
	for i in range(10):
		var x := i * 205 + 80
		draw_rect(Rect2(x, 175, 13, 127), Color("#332d26"))
		draw_rect(Rect2(x - 14, 190, 42, 12), Color("#493c2d"))
		draw_rect(Rect2(x - 9, 292, 30, 10), Color("#5a4933"))
	# Solo úmido com musgo.
	draw_rect(Rect2(0, 302, 1800, 24), Color("#283b30"))
	for x in range(0, 1800, 32):
		draw_rect(Rect2(x, 302, 28, 4), Color("#526344"))
		draw_rect(Rect2(x + 7, 313, 13, 3), Color("#172822"))
	for i in range(12):
		var x := 65 + i * 143
		draw_rect(Rect2(x, 258 + (i % 3) * 8, 3, 10), Color("#b2a16a"))
