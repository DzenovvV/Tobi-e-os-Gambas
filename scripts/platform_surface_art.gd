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
	var remaining := surface_width
	var tile_index := 0
	while remaining > 0.0:
		var draw_width := minf(TILE_WIDTH, remaining)
		var destination := Rect2(-surface_width * 0.5 + float(tile_index) * TILE_WIDTH, -6.0, draw_width, TILE_HEIGHT)
		var source := Rect2(float(region_index) * TILE_WIDTH, 0.0, draw_width, TILE_HEIGHT)
		draw_texture_rect_region(ATLAS, destination, source, Color.WHITE, false, true)
		if tile_index % 2 == 1 and draw_width >= 20.0:
			draw_rect(Rect2(destination.position.x + 8.0, 7.0, 5.0, 1.0), Color(0.08, 0.12, 0.16, 0.55))
		remaining -= draw_width
		tile_index += 1
