extends Node2D

# Biblioteca da Mansão Abandonada — cenário de referência para a direção
# artística de Valdora. Desenho em pixel-grid, com arquitetura em camadas.
const W := 1800
const H := 360
const WALL := Color("#171721")
const WALL_MID := Color("#292532")
const STONE := Color("#51414a")
const STONE_HI := Color("#8b6a58")
const GOLD := Color("#c49a5d")
const WOOD_DARK := Color("#211821")
const WOOD := Color("#49302d")
const WOOD_HI := Color("#80583d")
const SHADOW := Color("#0b0b12")
var ambience_time := 0.0
var dust: Array[Vector2] = []

func _ready() -> void:
	GameState.visit_region("AbandonedManor")
	$Player.position = GameState.consume_transition_spawn($Player.position)
	for i in range(34):
		dust.append(Vector2(float((i * 137) % W), float(35 + (i * 53) % 245)))

func _process(delta: float) -> void:
	ambience_time += delta
	for i in range(dust.size()):
		dust[i].x += sin(ambience_time * 0.7 + i) * delta * 3.0
		dust[i].y -= (5.0 + float(i % 5)) * delta
		if dust[i].y < 24:
			dust[i].y = 270
			dust[i].x = float((i * 173 + int(ambience_time * 10.0)) % W)
	queue_redraw()

func _draw() -> void:
	_draw_backdrop()
	_draw_architecture()
	_draw_windows()
	_draw_atmospheric_light()
	_draw_bookshelves(430, 26, 210, 268, 0)
	_draw_bookshelves(1120, 18, 250, 276, 1)
	_draw_gallery()
	_draw_abandoned_portraits()
	_draw_scattered_tomes()
	_draw_cracked_mirror()
	_draw_sealed_archive_entrance()
	_draw_chandelier(820, 12)
	_draw_wall_sconces()
	_draw_furniture()
	_draw_floor()
	_draw_foreground()
	_draw_dust()

func _draw_backdrop() -> void:
	draw_rect(Rect2(0, 0, W, H), WALL)
	draw_rect(Rect2(0, 0, W, 300), Color("#24212d"))
	for y in range(0, 300, 24):
		for x in range((int(y / 24) % 2) * 20, W, 40):
			draw_rect(Rect2(x, y, 38, 21), Color("#342d38"))
			draw_rect(Rect2(x + 2, y + 2, 34, 1), Color("#51404a", 0.48))
			draw_line(Vector2(x, y + 21), Vector2(x + 38, y + 21), Color("#17151f"), 2)
	for x in range(0, W, 160):
		draw_rect(Rect2(x, 0, 9, 302), Color("#17141e"))
		draw_rect(Rect2(x + 9, 0, 3, 302), Color("#57434a"))
		draw_rect(Rect2(x + 15, 0, 2, 302), Color("#3c303b"))
	# Faixa de sombra sob a cornija superior.
	draw_rect(Rect2(0, 0, W, 10), Color("#0d0d15"))
	draw_rect(Rect2(0, 10, W, 4), GOLD.darkened(0.55))

func _draw_architecture() -> void:
	for x in range(0, W, 300):
		draw_rect(Rect2(x + 8, 18, 20, 284), Color("#17131d"))
		draw_rect(Rect2(x + 11, 18, 5, 284), STONE)
		draw_rect(Rect2(x + 17, 18, 3, 284), STONE_HI.darkened(0.35))
		draw_rect(Rect2(x - 7, 12, 50, 12), STONE_HI)
		draw_rect(Rect2(x - 4, 8, 44, 5), GOLD.darkened(0.25))
		draw_rect(Rect2(x - 3, 24, 42, 4), Color("#211a25"))
		# Capitel e base esculpidos.
		draw_rect(Rect2(x + 1, 26, 34, 5), GOLD.darkened(0.45))
		draw_rect(Rect2(x + 3, 292, 30, 8), STONE_HI.darkened(0.25))
		draw_rect(Rect2(x - 2, 299, 40, 4), GOLD.darkened(0.4))
	# Frisos repetidos entre as colunas.
	for x in range(42, W, 300):
		draw_rect(Rect2(x, 190, 230, 5), Color("#17141e"))
		draw_rect(Rect2(x, 194, 230, 2), GOLD.darkened(0.5))
		for dx in range(12, 225, 24):
			draw_rect(Rect2(x + dx, 181, 2, 9), STONE_HI.darkened(0.35))

func _draw_windows() -> void:
	_draw_gothic_window(112, 54, 150, 174, Color("#344b60"))
	_draw_gothic_window(850, 64, 118, 150, Color("#293b52"))
	_draw_gothic_window(1510, 54, 150, 174, Color("#46364e"))

func _draw_gothic_window(x: int, y: int, w: int, h: int, glass: Color) -> void:
	draw_rect(Rect2(x - 13, y - 12, w + 26, h + 25), SHADOW)
	draw_rect(Rect2(x - 8, y - 8, w + 16, h + 17), GOLD.darkened(0.35))
	draw_rect(Rect2(x - 3, y - 3, w + 6, h + 7), STONE_HI)
	draw_rect(Rect2(x, y, w, h), Color("#101522"))
	draw_rect(Rect2(x + 6, y + 6, w - 12, h - 12), glass)
	draw_rect(Rect2(x + 12, y + 12, w - 24, h - 24), glass.lightened(0.13))
	# Lanceta ogivale e nervuras delgadas.
	draw_polygon(PackedVector2Array([
		Vector2(x + 6, y + 58), Vector2(x + w / 2, y - 13),
		Vector2(x + w - 6, y + 58), Vector2(x + w - 6, y + h - 6),
		Vector2(x + 6, y + h - 6)
	]), PackedColorArray([glass.lightened(0.1)]))
	draw_line(Vector2(x + w / 2, y + 4), Vector2(x + w / 2, y + h - 5), Color("#b8a17b"), 3)
	draw_line(Vector2(x + 5, y + h / 2), Vector2(x + w - 5, y + h / 2), Color("#b8a17b"), 3)
	draw_line(Vector2(x + w / 2, y + 8), Vector2(x + 13, y + 63), Color("#7d8a9a"), 2)
	draw_line(Vector2(x + w / 2, y + 8), Vector2(x + w - 13, y + 63), Color("#7d8a9a"), 2)
	draw_rect(Rect2(x - 16, y + h, w + 32, 9), GOLD)
	draw_rect(Rect2(x - 12, y + h + 9, w + 24, 5), WOOD_DARK)

func _draw_atmospheric_light() -> void:
	# Moonlight enters through the stained glass and breaks into broad,
	# deliberately pixel-edged shafts across the abandoned gallery.
	var moon_strength := 0.82 + 0.18 * sin(ambience_time * 0.42)
	var moon := Color(0.52, 0.68, 0.88, 0.055 * moon_strength)
	var moon_core := Color(0.68, 0.78, 0.94, 0.035 * moon_strength)
	draw_colored_polygon(PackedVector2Array([
		Vector2(126, 222), Vector2(164, 222), Vector2(260, 300), Vector2(88, 300)
	]), moon)
	draw_colored_polygon(PackedVector2Array([
		Vector2(882, 214), Vector2(928, 214), Vector2(1040, 300), Vector2(790, 300)
	]), moon_core)
	draw_colored_polygon(PackedVector2Array([
		Vector2(1520, 222), Vector2(1570, 222), Vector2(1710, 300), Vector2(1450, 300)
	]), moon)

	# The old chandelier and wall flames cast restrained amber pools.
	var flame := 0.72 + 0.28 * sin(ambience_time * 5.4)
	var warm := Color(1.0, 0.63, 0.29, 0.035 * flame)
	for x in range(270, W, 360):
		draw_rect(Rect2(x - 26, 74, 52, 3), warm)
		draw_rect(Rect2(x - 18, 77, 36, 2), Color(1.0, 0.72, 0.39, 0.045 * flame))
	draw_rect(Rect2(760, 68, 120, 3), Color(1.0, 0.66, 0.32, 0.035 * flame))
	draw_rect(Rect2(790, 71, 60, 2), Color(1.0, 0.76, 0.46, 0.05 * flame))

	# Thin floor reflections make the light readable without washing out combat.
	draw_rect(Rect2(110, 296, 150, 2), Color(0.56, 0.68, 0.82, 0.16 * moon_strength))
	draw_rect(Rect2(800, 296, 210, 2), Color(0.56, 0.68, 0.82, 0.11 * moon_strength))
	draw_rect(Rect2(1460, 296, 190, 2), Color(0.56, 0.68, 0.82, 0.14 * moon_strength))

func _draw_bookshelves(x: int, y: int, w: int, h: int, variant: int) -> void:
	draw_rect(Rect2(x - 11, y - 9, w + 22, h + 18), SHADOW)
	draw_rect(Rect2(x - 5, y - 5, w + 10, h + 10), GOLD.darkened(0.4))
	draw_rect(Rect2(x, y, w, h), WOOD_DARK)
	draw_rect(Rect2(x + 7, y + 7, w - 14, h - 14), WOOD)
	for row in range(4):
		var yy := y + 12 + row * 62
		draw_rect(Rect2(x + 8, yy + 44, w - 16, 9), WOOD_HI)
		draw_rect(Rect2(x + 8, yy + 53, w - 16, 3), GOLD.darkened(0.2))
		draw_rect(Rect2(x + 8, yy + 56, w - 16, 3), SHADOW)
		var bx := x + 14
		while bx < x + w - 18:
			var seed := bx * 7 + row * 31 + variant * 19
			var bw := 8 + posmod(seed, 13)
			var bh := 23 + posmod(seed * 3, 21)
			var colors: Array[Color] = [
				Color("#713b3d"), Color("#a17a4b"), Color("#344c55"),
				Color("#57405d"), Color("#b18a55"), Color("#465342"),
				Color("#6b5140"), Color("#39465c")
			]
			var c := colors[posmod(seed + row, colors.size())]
			draw_rect(Rect2(bx, yy + 44 - bh, bw, bh), c.darkened(0.16))
			draw_rect(Rect2(bx + 2, yy + 44 - bh + 3, 2, bh - 6), c.lightened(0.5))
			draw_rect(Rect2(bx + 1, yy + 44 - bh, maxi(2, bw - 2), 2), c.lightened(0.24))
			bx += bw + 3
	# Molduras talhadas, encaixes e detalhes metálicos.
	draw_rect(Rect2(x - 7, y - 7, w + 14, 7), GOLD)
	draw_rect(Rect2(x - 4, y - 1, 4, h), WOOD_HI)
	draw_rect(Rect2(x + w, y - 1, 4, h), WOOD_HI)
	draw_rect(Rect2(x - 7, y + h - 1, w + 14, 8), WOOD_HI)
	for yy in range(y + 18, y + h - 10, 62):
		draw_rect(Rect2(x + 2, yy, 5, 8), GOLD.darkened(0.3))
		draw_rect(Rect2(x + w - 7, yy, 5, 8), GOLD.darkened(0.3))

func _draw_gallery() -> void:
	for x in [330, 720, 1010, 1450]:
		draw_rect(Rect2(x - 5, 42, 76, 112), SHADOW)
		draw_rect(Rect2(x, 38, 66, 110), GOLD.darkened(0.35))
		draw_rect(Rect2(x + 5, 43, 56, 100), WOOD_DARK)
		draw_rect(Rect2(x + 10, 48, 46, 90), Color("#34313d"))
		draw_rect(Rect2(x + 15, 53, 36, 80), Color("#51434b"))
		draw_rect(Rect2(x + 18, 57, 30, 25), Color("#68717a", 0.5))
		draw_rect(Rect2(x + 18, 87, 30, 40), Color("#252b35"))
		draw_rect(Rect2(x + 30, 82, 5, 7), GOLD)
		draw_rect(Rect2(x - 8, 150, 82, 4), GOLD.darkened(0.25))


func _draw_abandoned_portraits() -> void:
	# A family portrait preserves a subtle clue: the long-eared silhouette.
	for portrait in [
		{"x": 560.0, "y": 62.0, "w": 76.0, "h": 92.0, "covered": false},
		{"x": 1360.0, "y": 70.0, "w": 70.0, "h": 84.0, "covered": true}
	]:
		var x: float = portrait["x"]
		var y: float = portrait["y"]
		var w: float = portrait["w"]
		var h: float = portrait["h"]
		draw_rect(Rect2(x - 5, y - 5, w + 10, h + 10), SHADOW)
		draw_rect(Rect2(x - 2, y - 2, w + 4, h + 4), GOLD.darkened(0.28))
		draw_rect(Rect2(x + 3, y + 3, w - 6, h - 6), Color("#302631"))
		draw_rect(Rect2(x + 8, y + 8, w - 16, h - 16), Color("#51414a"))
		draw_circle(Vector2(x + w * 0.5, y + 35), 15.0, Color("#29232e"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + w * 0.5 - 10, y + 26), Vector2(x + w * 0.5 - 13, y + 8),
			Vector2(x + w * 0.5 - 3, y + 22), Vector2(x + w * 0.5 + 3, y + 22),
			Vector2(x + w * 0.5 + 13, y + 7), Vector2(x + w * 0.5 + 10, y + 28)
		]), Color("#887b83", 0.62))
		draw_rect(Rect2(x + 15, y + 61, w - 30, 17), Color("#302631"))
		if portrait["covered"]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 1, y + 2), Vector2(x + w + 2, y + 4),
				Vector2(x + w - 5, y + h * 0.48), Vector2(x + w - 17, y + h * 0.42),
				Vector2(x + 9, y + h - 2)
			]), Color("#211a25", 0.86))
			draw_line(Vector2(x + 8, y + 12), Vector2(x + w - 8, y + h - 10), GOLD.darkened(0.5), 1)

func _draw_scattered_tomes() -> void:
	# Fallen books and loose pages break the otherwise orderly library rhythm.
	for tome in [
		{"x": 352.0, "y": 286.0, "w": 31.0, "h": 8.0, "color": Color("#704044")},
		{"x": 392.0, "y": 291.0, "w": 24.0, "h": 7.0, "color": Color("#43515c")},
		{"x": 1260.0, "y": 286.0, "w": 36.0, "h": 9.0, "color": Color("#8b6946")}
	]:
		var x: float = tome["x"]
		var y: float = tome["y"]
		var w: float = tome["w"]
		var h: float = tome["h"]
		var cover: Color = tome["color"]
		draw_rect(Rect2(x, y, w, h), SHADOW)
		draw_rect(Rect2(x + 1, y - 2, w - 2, h - 2), cover)
		draw_rect(Rect2(x + 4, y - 1, 2, h - 3), GOLD.darkened(0.3))
		draw_rect(Rect2(x + 7, y, w - 10, 1), Color("#d5c4a5", 0.72))
	draw_colored_polygon(PackedVector2Array([
		Vector2(438, 289), Vector2(451, 284), Vector2(458, 291), Vector2(446, 297)
	]), Color("#d2c2a4", 0.68))
	draw_line(Vector2(444, 290), Vector2(451, 289), Color("#756b63", 0.7), 1)

func _draw_cracked_mirror() -> void:
	# A damaged mirror catches a thin cold glint, not a full-screen light wash.
	draw_rect(Rect2(1080, 58, 34, 104), SHADOW)
	draw_rect(Rect2(1083, 62, 28, 96), GOLD.darkened(0.32))
	draw_rect(Rect2(1086, 67, 22, 86), Color("#27313d"))
	draw_rect(Rect2(1088, 71, 18, 78), Color("#596b79", 0.42))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1088, 74), Vector2(1095, 71), Vector2(1104, 91),
		Vector2(1098, 104), Vector2(1102, 119), Vector2(1092, 145),
		Vector2(1090, 111), Vector2(1094, 98)
	]), Color("#c2d1d5", 0.66))
	draw_line(Vector2(1088, 74), Vector2(1107, 145), Color("#dce5e4", 0.72), 1)
	draw_rect(Rect2(1072, 160, 50, 4), GOLD.darkened(0.25))

func _draw_sealed_archive_entrance() -> void:
	# The covered family portrait conceals a second, lower seam in the masonry.
	var unlocked := GameState.has_ability("manor_seal") and GameState.has_defeated_boss("commander_gamba")
	var seal_pulse := 0.55 + 0.45 * sin(ambience_time * 2.2)
	draw_rect(Rect2(1351, 207, 88, 94), Color("#100f18"))
	draw_rect(Rect2(1356, 212, 78, 88), Color("#28232e"))
	draw_rect(Rect2(1361, 218, 68, 82), Color("#1a1b27"))
	draw_rect(Rect2(1367, 224, 56, 76), Color("#302b37"))
	draw_line(Vector2(1395, 224), Vector2(1395, 298), Color("#78614d", 0.72), 2.0)
	draw_line(Vector2(1368, 262), Vector2(1422, 262), Color("#78614d", 0.5), 1.0)
	draw_rect(Rect2(1387, 254, 16, 18), Color("#17151e"))
	var sigil_color := Color("#a9dce9", 0.35 + 0.45 * seal_pulse) if unlocked else Color("#8d7965", 0.38)
	draw_circle(Vector2(1395, 244), 10.0, Color(sigil_color.r, sigil_color.g, sigil_color.b, 0.12))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1395, 235), Vector2(1402, 244), Vector2(1395, 253), Vector2(1388, 244)
	]), sigil_color)
	draw_line(Vector2(1395, 238), Vector2(1395, 250), Color("#e7e2d2", 0.7 if unlocked else 0.25), 1.0)

func _draw_chandelier(x: int, y: int) -> void:
	draw_rect(Rect2(x - 2, y, 4, 30), Color("#16121a"))
	draw_rect(Rect2(x - 58, y + 27, 116, 5), GOLD.darkened(0.25))
	draw_rect(Rect2(x - 45, y + 32, 90, 4), WOOD_DARK)
	for index in range(5):
		var dx := -48 + index * 24
		var flicker := 0.72 + 0.28 * sin(ambience_time * 7.0 + float(index) * 1.7)
		var flame_height := 5.0 + flicker * 3.0
		draw_circle(Vector2(x + dx, y + 47), 10.0 + flicker * 3.0, Color(1.0, 0.58, 0.22, 0.025 * flicker))
		draw_line(Vector2(x + dx, y + 31), Vector2(x + dx, y + 48), GOLD, 2)
		draw_rect(Rect2(x + dx - 4, y + 45, 8, flame_height), Color("#e2a85c", 0.85))
		draw_rect(Rect2(x + dx - 2, y + 43, 4, flame_height * 0.58), Color("#fff0b2", 0.92))
		draw_rect(Rect2(x + dx - 7, y + 55, 14, 2), GOLD.darkened(0.25))
	draw_rect(Rect2(x - 8, y + 24, 16, 7), GOLD)
	draw_rect(Rect2(x - 3, y + 16, 6, 8), GOLD.lightened(0.15))

func _draw_wall_sconces() -> void:
	for index in range(270, W, 360):
		var flicker := 0.76 + 0.24 * sin(ambience_time * 6.2 + float(index) * 0.013)
		draw_circle(Vector2(index, 57), 18.0 + flicker * 4.0, Color(1.0, 0.55, 0.22, 0.035 * flicker))
		draw_rect(Rect2(index - 3, 42, 6, 30), WOOD_DARK)
		draw_rect(Rect2(index - 11, 68, 22, 6), GOLD.darkened(0.2))
		draw_rect(Rect2(index - 7, 48, 14, 22), Color("#a66b3e"))
		draw_rect(Rect2(index - 4, 43 - flicker * 2.0, 8, 8 + flicker * 2.0), Color("#ffe2a1", 0.9))
		draw_rect(Rect2(index - 17, 78, 34, 2), Color("#d79b55", 0.45))
		draw_rect(Rect2(index - 12, 82, 24, 2), Color("#d79b55", 0.2))

func _draw_furniture() -> void:
	# Mesa de leitura e cadeira, parcialmente encobertas pela penumbra.
	draw_rect(Rect2(690, 267, 130, 8), WOOD_DARK)
	draw_rect(Rect2(682, 274, 146, 6), WOOD_HI)
	draw_rect(Rect2(696, 280, 7, 23), WOOD_DARK)
	draw_rect(Rect2(807, 280, 7, 23), WOOD_DARK)
	draw_rect(Rect2(715, 255, 32, 10), Color("#8d6548"))
	draw_rect(Rect2(719, 251, 25, 4), Color("#b08a59"))
	# Poltrona antiga.
	draw_rect(Rect2(930, 260, 56, 35), Color("#3c2939"))
	draw_rect(Rect2(935, 249, 46, 17), Color("#684052"))
	draw_rect(Rect2(925, 291, 8, 13), WOOD_DARK)
	draw_rect(Rect2(982, 291, 8, 13), WOOD_DARK)
	draw_rect(Rect2(948, 270, 4, 20), GOLD.darkened(0.35))

func _draw_floor() -> void:
	draw_rect(Rect2(0, 300, W, 60), Color("#211923"))
	draw_rect(Rect2(0, 300, W, 5), GOLD)
	draw_rect(Rect2(0, 306, W, 3), Color("#6c4d3c"))
	for x in range(0, W, 48):
		draw_rect(Rect2(x, 310, 46, 21), Color("#594039"))
		draw_rect(Rect2(x + 2, 312, 42, 2), Color("#98704a"))
		draw_rect(Rect2(x, 333, 46, 22), Color("#49332f"))
		draw_rect(Rect2(x + 22, 310, 2, 21), Color("#2b2028"))
		draw_rect(Rect2(x + 2, 335, 42, 2), Color("#76503c"))
		draw_line(Vector2(x + 4, 325), Vector2(x + 16, 325), Color("#34252b"), 1)
	# Tapete central com borda e medalhões.
	draw_rect(Rect2(610, 310, 360, 45), Color("#3c2434"))
	draw_rect(Rect2(616, 314, 348, 37), Color("#6a3540"))
	draw_rect(Rect2(622, 318, 336, 29), Color("#452638"))
	for x in range(630, 960, 24):
		draw_rect(Rect2(x, 315, 3, 4), GOLD)
		draw_rect(Rect2(x, 346, 3, 4), GOLD)
	draw_rect(Rect2(770, 326, 40, 12), Color("#9b704a"))
	draw_rect(Rect2(786, 322, 8, 20), GOLD)
	draw_rect(Rect2(0, 356, W, 4), SHADOW)

func _draw_foreground() -> void:
	# Silhuetas laterais para reforçar a profundidade do plano jogável.
	for x in [0, 1760]:
		draw_rect(Rect2(x, 210, 40, 90), Color("#111019", 0.78))
		draw_rect(Rect2(x + 8, 220, 5, 80), Color("#49343b", 0.7))
		draw_rect(Rect2(x + 27, 220, 5, 80), Color("#49343b", 0.7))
	draw_rect(Rect2(0, 297, W, 3), Color("#d4a66a", 0.55))

func _draw_dust() -> void:
	for i in range(dust.size()):
		var p := dust[i]
		var alpha := 0.18 + 0.16 * (0.5 + 0.5 * sin(ambience_time * 1.8 + i))
		draw_rect(Rect2(round(p.x), round(p.y), 2, 2), Color(1.0, 0.78, 0.48, alpha))
