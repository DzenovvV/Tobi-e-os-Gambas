extends Node2D
## Subtle region lighting accents, drawn behind actors and independent from physics.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"
var _clock := 0.0

func _ready() -> void:
	z_index = -3
	set_process(true)

func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()

func _draw() -> void:
	var tint := _glow_color()
	var anchors := _light_anchors()
	for i in range(anchors.size()):
		var center: Vector2 = anchors[i]
		var pulse := 0.82 + 0.18 * sin(_clock * (1.1 + float(i % 3) * 0.27) + float(i))
		_draw_soft_glow(center, tint, pulse)
		if region_kind in ["village", "manor", "fortress"]:
			draw_circle(center, 2.0 + pulse, Color(tint, 0.78))

func _draw_soft_glow(center: Vector2, tint: Color, pulse: float) -> void:
	for ring in range(7, 0, -1):
		var radius := float(ring) * 5.0 * pulse
		var alpha := (0.012 + (8.0 - float(ring)) * 0.002) * pulse
		draw_circle(center, radius, Color(tint, alpha))

func _light_anchors() -> Array[Vector2]:
	match region_kind:
		"village": return [Vector2(131.0, 244.0), Vector2(1001.0, 244.0), Vector2(1471.0, 244.0)]
		"forest": return [Vector2(244.0, 210.0), Vector2(624.0, 190.0), Vector2(1034.0, 220.0), Vector2(1394.0, 205.0)]
		"mountains": return [Vector2(310.0, 270.0), Vector2(770.0, 260.0), Vector2(1190.0, 275.0), Vector2(1520.0, 265.0), Vector2(1152.0, 222.0), Vector2(1518.0, 145.0)]
		"manor": return [Vector2(127.0, 236.0), Vector2(547.0, 236.0), Vector2(967.0, 236.0), Vector2(1387.0, 236.0), Vector2(826.0, 174.0), Vector2(974.0, 174.0)]
		"swamp": return [Vector2(385.0, 260.0), Vector2(725.0, 268.0), Vector2(1235.0, 258.0), Vector2(1525.0, 266.0)]
		"fortress": return [Vector2(101.0, 246.0), Vector2(491.0, 246.0), Vector2(881.0, 246.0), Vector2(1271.0, 246.0), Vector2(1661.0, 246.0)]
		_: return [Vector2(130.0, 250.0), Vector2(520.0, 250.0), Vector2(900.0, 250.0), Vector2(1280.0, 250.0), Vector2(1660.0, 250.0)]

func _glow_color() -> Color:
	match region_kind:
		"forest": return Color("#9fc66d")
		"mountains": return Color("#c4e2ef")
		"manor": return Color("#d6a17b")
		"swamp": return Color("#c0d66c")
		"fortress": return Color("#d46b76")
		"sanctum": return Color("#d88dbd")
		_: return Color("#e7bd72")
