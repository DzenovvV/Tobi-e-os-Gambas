extends Node2D
## Lightweight deterministic ambient particles; no physics or gameplay interaction.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"
var _clock := 0.0
var _redraw_clock := 0.0

func _ready() -> void:
	z_index = -4
	set_process(true)

func _process(delta: float) -> void:
	_clock += delta
	_redraw_clock += delta
	if _redraw_clock >= 0.08:
		_redraw_clock = 0.0
		queue_redraw()

func _draw() -> void:
	var tint := _particle_color()
	for i in range(24):
		var seed_x := float((i * 79) % 1800)
		var seed_y := 142.0 + float((i * 47) % 128)
		var speed := _particle_speed(i)
		var x := fposmod(seed_x + _clock * speed, 1800.0)
		var drift := sin(_clock * (0.7 + float(i % 5) * 0.13) + float(i)) * 5.0
		var y := seed_y + drift
		var pulse := 0.35 + 0.35 * (0.5 + 0.5 * sin(_clock * 1.8 + float(i) * 0.9))
		var particle_color := Color(tint, pulse)
		if region_kind == "mountains":
			draw_line(Vector2(x, y - 2.0), Vector2(x - 1.0, y + 2.0), particle_color, 1.0)
		elif region_kind in ["fortress", "village"]:
			draw_rect(Rect2(x, y, 2.0, 2.0), particle_color)
		else:
			draw_circle(Vector2(x, y), 1.0 + float(i % 3) * 0.35, particle_color)

func _particle_color() -> Color:
	match region_kind:
		"forest": return Color("#b6d77a")
		"mountains": return Color("#d8e8ef")
		"manor": return Color("#c6a9a0")
		"swamp": return Color("#c4d66d")
		"fortress": return Color("#e18a69")
		"sanctum": return Color("#e8a9d0")
		_: return Color("#e7c98d")

func _particle_speed(index: int) -> float:
	match region_kind:
		"mountains": return 12.0 + float(index % 7) * 2.0
		"swamp": return -5.0 - float(index % 5) * 1.5
		"fortress": return 4.0 + float(index % 4) * 1.5
		_: return 7.0 + float(index % 6) * 2.0
