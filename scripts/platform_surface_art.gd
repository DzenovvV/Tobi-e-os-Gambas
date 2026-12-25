extends Node2D
## Reusable pixel-art skin for elevated platforms. Decorative only; collision stays on the parent body.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "mountains"
@export_range(32.0, 640.0, 1.0) var surface_width := 128.0

const ATLAS := preload("res://assets/tiles/region_platform_atlas.svg")
const TILE_WIDTH := 32.0
const TILE_HEIGHT := 24.0
const REGION_ORDER := ["village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum"]

func _ready() -> void:
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	var region_index := REGION_ORDER.find(region_kind)
	if region_index < 0:
		region_index = 0
	var left := -surface_width * 0.5
	var remaining := surface_width
	var tile_index := 0
	while remaining > 0.0:
		var draw_width := minf(TILE_WIDTH, remaining)
		var destination := Rect2(left + float(tile_index) * TILE_WIDTH, -6.0, draw_width, TILE_HEIGHT)
		var source := Rect2(float(region_index) * TILE_WIDTH, 0.0, draw_width, TILE_HEIGHT)
		draw_texture_rect_region(ATLAS, destination, source, Color.WHITE, false, true)
		if tile_index % 2 == 1 and draw_width >= 20.0:
			draw_rect(Rect2(destination.position.x + 8.0, 7.0, 5.0, 1.0), Color(0.08, 0.12, 0.16, 0.55))
		remaining -= draw_width
		tile_index += 1
	_draw_edge_caps(left)
	_draw_underside_shadow(left)
	_draw_surface_highlight(left)

func _draw_edge_caps(left: float) -> void:
	var edge := _edge_palette()
	draw_rect(Rect2(left, -6.0, 2.0, 24.0), edge["shadow"])
	draw_rect(Rect2(left, -6.0, 1.0, 7.0), edge["highlight"])
	draw_rect(Rect2(left + surface_width - 2.0, -6.0, 2.0, 24.0), edge["shadow"])
	draw_rect(Rect2(left + surface_width - 1.0, -6.0, 1.0, 7.0), edge["highlight"])

func _draw_underside_shadow(left: float) -> void:
	var edge := _edge_palette()
	draw_rect(Rect2(left + 2.0, 16.0, maxf(0.0, surface_width - 4.0), 2.0), edge["shadow"])
	draw_rect(Rect2(left + 4.0, 18.0, maxf(0.0, surface_width - 8.0), 1.0), edge["deep"])

func _draw_surface_highlight(left: float) -> void:
	var edge := _edge_palette()
	draw_rect(Rect2(left + 2.0, -6.0, maxf(0.0, surface_width - 4.0), 1.0), edge["highlight"])

func _edge_palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"highlight": Color("#a8bb70"), "shadow": Color("#24392f"), "deep": Color("#172823")}
		"mountains":
			return {"highlight": Color("#e0e8e2"), "shadow": Color("#3d4c59"), "deep": Color("#263440")}
		"manor":
			return {"highlight": Color("#cba18a"), "shadow": Color("#392f3d"), "deep": Color("#251f2b")}
		"swamp":
			return {"highlight": Color("#c1c27a"), "shadow": Color("#304334"), "deep": Color("#1d2d27")}
		"fortress":
			return {"highlight": Color("#d08a8b"), "shadow": Color("#34313f"), "deep": Color("#20212d")}
		"sanctum":
			return {"highlight": Color("#f0c2d2"), "shadow": Color("#3d2d47"), "deep": Color("#261d32")}
		_:
			return {"highlight": Color("#e0c78d"), "shadow": Color("#393b36"), "deep": Color("#292b2a")}
