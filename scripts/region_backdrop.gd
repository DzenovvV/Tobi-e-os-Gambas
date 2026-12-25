extends Node2D
## Layered, region-specific silhouette backdrop. Drawn behind gameplay geometry.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"
const WORLD_WIDTH := 1800.0
const HORIZON := 294.0

func _ready() -> void:
	z_index = -20
	queue_redraw()

func _draw() -> void:
	var palette := _palette()
	draw_rect(Rect2(0, 0, WORLD_WIDTH, 360), palette.sky)
	_draw_far_silhouette(palette)
	_draw_mid_silhouette(palette)
	_draw_ground_fog(palette)

func _palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"sky": Color("#111d25"), "far": Color("#1c3540"), "mid": Color("#24463f"), "accent": Color("#78916a"), "fog": Color(0.55, 0.72, 0.61, 0.10)}
		"mountains":
			return {"sky": Color("#182735"), "far": Color("#344c61"), "mid": Color("#536875"), "accent": Color("#b7c4bd"), "fog": Color(0.72, 0.81, 0.86, 0.10)}
		"manor":
			return {"sky": Color("#171724"), "far": Color("#30283d"), "mid": Color("#453447"), "accent": Color("#9c765c"), "fog": Color(0.73, 0.59, 0.68, 0.10)}
		"swamp":
			return {"sky": Color("#172522"), "far": Color("#263b35"), "mid": Color("#354b3b"), "accent": Color("#89945d"), "fog": Color(0.68, 0.78, 0.49, 0.13)}
		"fortress":
			return {"sky": Color("#111522"), "far": Color("#252c3e"), "mid": Color("#3b3447"), "accent": Color("#a04d61"), "fog": Color(0.70, 0.36, 0.52, 0.11)}
		"sanctum":
			return {"sky": Color("#171326"), "far": Color("#30223e"), "mid": Color("#4a2e4c"), "accent": Color("#bd7895"), "fog": Color(0.72, 0.43, 0.75, 0.12)}
		_:
			return {"sky": Color("#25313b"), "far": Color("#42535b"), "mid": Color("#65705d"), "accent": Color("#d2b47b"), "fog": Color(0.86, 0.76, 0.56, 0.08)}

func _draw_far_silhouette(p: Dictionary) -> void:
	var far: Color = p.far
	if region_kind == "mountains":
		for i in range(8):
			var x := float(i) * 260.0 - 80.0
			var peak := 72.0 + float((i * 37) % 95)
			draw_colored_polygon(PackedVector2Array([Vector2(x, HORIZON), Vector2(x + 125, peak), Vector2(x + 270, HORIZON)]), far)
			draw_colored_polygon(PackedVector2Array([Vector2(x + 91, peak + 31), Vector2(x + 125, peak), Vector2(x + 163, peak + 37), Vector2(x + 145, peak + 30), Vector2(x + 124, peak + 42)]), p.accent)
	elif region_kind in ["manor", "fortress", "sanctum"]:
		for i in range(5):
			var x := 80.0 + float(i) * 390.0
			var height := 90.0 + float((i * 23) % 75)
			draw_rect(Rect2(x, HORIZON - height, 150, height), far)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 12, HORIZON - height), Vector2(x + 75, HORIZON - height - 48), Vector2(x + 162, HORIZON - height)]), far)
			for window in range(3):
				draw_rect(Rect2(x + 22 + window * 43, HORIZON - height + 32, 12, 24), Color(p.accent, 0.28))
	else:
		for i in range(18):
			var x := float(i) * 112.0
			var h := 55.0 + float((i * 29) % 88)
			draw_rect(Rect2(x + 34, HORIZON - h, 12, h), far)
			draw_circle(Vector2(x + 40, HORIZON - h), 34.0 + float(i % 3) * 9.0, far)

func _draw_mid_silhouette(p: Dictionary) -> void:
	var mid: Color = p.mid
	for i in range(15):
		var x := float(i) * 132.0 - 30.0
		var h := 34.0 + float((i * 17) % 38)
		if region_kind == "village":
			draw_rect(Rect2(x, HORIZON - h, 74, h), mid)
			draw_colored_polygon(PackedVector2Array([Vector2(x - 8, HORIZON - h), Vector2(x + 37, HORIZON - h - 27), Vector2(x + 82, HORIZON - h)]), p.accent)
			draw_rect(Rect2(x + 30, HORIZON - 25, 13, 25), Color("#302b2a"))
		elif region_kind in ["manor", "fortress", "sanctum"]:
			draw_rect(Rect2(x + 20, HORIZON - h - 22, 18, h + 22), mid)
			draw_rect(Rect2(x + 7, HORIZON - h - 30, 44, 9), p.accent)
			draw_rect(Rect2(x + 27, HORIZON - h + 12, 5, 15), Color(p.accent, 0.45))
		else:
			draw_rect(Rect2(x + 34, HORIZON - h, 9, h), mid)
			draw_circle(Vector2(x + 39, HORIZON - h), 25.0 + float(i % 4) * 5.0, mid)
			if region_kind == "swamp":
				draw_line(Vector2(x + 39, HORIZON - h + 12), Vector2(x + 5, HORIZON - h - 7), p.accent, 3.0)
				draw_line(Vector2(x + 39, HORIZON - h + 12), Vector2(x + 72, HORIZON - h - 10), p.accent, 3.0)

func _draw_ground_fog(p: Dictionary) -> void:
	var fog: Color = p.fog
	for i in range(9):
		var x := float(i) * 230.0
		draw_rect(Rect2(x, 276.0 + float(i % 3) * 12.0, 180.0, 2.0), fog)
		draw_circle(Vector2(x + 72.0, 290.0), 24.0 + float(i % 2) * 12.0, fog)
