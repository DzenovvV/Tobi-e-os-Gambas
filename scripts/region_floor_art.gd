extends Node2D
## Crisp, grid-aligned regional floor treatment. Decorative only; collision remains on Floor.
@export_enum("village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum") var region_kind := "village"

const TILE_WIDTH := 32.0
const TILE_TOP := -24.0
const TILE_HEIGHT := 16.0
const WORLD_WIDTH := 1800.0
const FLOOR_ATLAS := preload("res://assets/tiles/region_floor_atlas.svg")
const WALL_ATLAS := preload("res://assets/tiles/region_wall_atlas.svg")

func _ready() -> void:
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	var p := _palette()
	# Deep side wall and narrow top lip give the platform a readable silhouette.
	draw_rect(Rect2(-900.0, TILE_TOP, WORLD_WIDTH, 48.0), p.side)
	draw_rect(Rect2(-900.0, TILE_TOP, WORLD_WIDTH, 3.0), p.rim)
	draw_line(Vector2(-900.0, TILE_TOP + 3.0), Vector2(900.0, TILE_TOP + 3.0), p.rim_shadow, 1.0)
	for tile_index in range(57):
		var x := -900.0 + float(tile_index) * TILE_WIDTH
		_draw_tile_top(x, tile_index, p)
		_draw_tile_face(x, tile_index, p)

func _draw_tile_top(x: float, index: int, p: Dictionary) -> void:
	var region_index := ["village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum"].find(region_kind)
	if region_index < 0:
		region_index = 0
	var source := Rect2(float(region_index) * TILE_WIDTH, 0.0, TILE_WIDTH, 24.0)
	draw_texture_rect_region(FLOOR_ATLAS, Rect2(x, TILE_TOP, TILE_WIDTH, 24.0), source, Color.WHITE, false, true)
	_draw_material_mark(x, TILE_TOP, index, p)

func _draw_material_mark(x: float, top: float, index: int, p: Dictionary) -> void:
	match region_kind:
		"village":
			draw_rect(Rect2(x + 8.0, top + 6.0, 7.0, 2.0), p.accent)
			draw_rect(Rect2(x + 19.0, top + 9.0, 3.0, 2.0), p.highlight)
		"forest":
			draw_rect(Rect2(x + 7.0, top + 5.0, 2.0, 5.0), p.accent)
			draw_rect(Rect2(x + 9.0, top + 8.0, 5.0, 2.0), p.accent)
			draw_rect(Rect2(x + 22.0, top + 4.0, 3.0, 2.0), p.highlight)
		"mountains":
			draw_colored_polygon(PackedVector2Array([Vector2(x + 7.0, top + 10.0), Vector2(x + 13.0, top + 4.0), Vector2(x + 19.0, top + 10.0)]), p.accent)
			draw_rect(Rect2(x + 23.0, top + 5.0, 3.0, 2.0), p.highlight)
		"manor":
			draw_line(Vector2(x + 8.0, top + 5.0), Vector2(x + 14.0, top + 11.0), p.accent, 1.0)
			draw_line(Vector2(x + 14.0, top + 11.0), Vector2(x + 20.0, top + 5.0), p.accent, 1.0)
		"swamp":
			draw_rect(Rect2(x + 8.0, top + 5.0, 3.0, 3.0), p.accent)
			draw_rect(Rect2(x + 10.0, top + 8.0, 5.0, 2.0), p.accent)
			draw_rect(Rect2(x + 22.0, top + 5.0, 4.0, 1.0), p.highlight)
		"fortress":
			draw_rect(Rect2(x + 7.0, top + 5.0, 17.0, 2.0), p.accent)
			draw_rect(Rect2(x + 11.0, top + 8.0, 2.0, 3.0), p.highlight)
		"sanctum":
			draw_rect(Rect2(x + 14.0, top + 4.0, 2.0, 8.0), p.accent)
			draw_rect(Rect2(x + 11.0, top + 7.0, 8.0, 2.0), p.accent)
			draw_rect(Rect2(x + 23.0, top + 5.0, 2.0, 2.0), p.highlight)

func _draw_tile_face(x: float, index: int, p: Dictionary) -> void:
	var region_index := ["village", "forest", "mountains", "manor", "swamp", "fortress", "sanctum"].find(region_kind)
	if region_index < 0:
		region_index = 0
	var source := Rect2(float(region_index) * TILE_WIDTH, 0.0, TILE_WIDTH, 24.0)
	draw_texture_rect_region(WALL_ATLAS, Rect2(x, 0.0, TILE_WIDTH, 24.0), source, Color.WHITE, false, true)
	_draw_face_detail(x, index, p)

func _draw_face_detail(x: float, index: int, p: Dictionary) -> void:
	# Deterministic variation breaks repetition without introducing visual shimmer.
	match region_kind:
		"village":
			if index % 3 == 1:
				draw_rect(Rect2(x + 15.0, 7.0, 2.0, 12.0), p.seam)
				draw_rect(Rect2(x + 5.0, 21.0, 8.0, 1.0), p.highlight)
		"forest":
			if index % 2 == 0:
				draw_line(Vector2(x + 5.0, 8.0), Vector2(x + 8.0, 19.0), p.seam, 2.0)
				draw_line(Vector2(x + 8.0, 19.0), Vector2(x + 15.0, 22.0), p.seam, 2.0)
		"mountains":
			if index % 3 == 0:
				draw_line(Vector2(x + 20.0, 6.0), Vector2(x + 16.0, 12.0), p.seam, 1.0)
				draw_line(Vector2(x + 16.0, 12.0), Vector2(x + 21.0, 18.0), p.highlight, 1.0)
		"manor":
			if index % 2 == 1:
				draw_line(Vector2(x + 10.0, 5.0), Vector2(x + 6.0, 12.0), p.seam, 1.0)
				draw_line(Vector2(x + 6.0, 12.0), Vector2(x + 11.0, 18.0), p.seam, 1.0)
		"swamp":
			if index % 3 == 2:
				draw_rect(Rect2(x + 18.0, 12.0, 5.0, 2.0), p.accent)
				draw_rect(Rect2(x + 21.0, 14.0, 2.0, 3.0), p.seam)
		"fortress":
			if index % 2 == 0:
				draw_rect(Rect2(x + 14.0, 9.0, 2.0, 7.0), p.seam)
				draw_rect(Rect2(x + 13.0, 15.0, 5.0, 2.0), p.accent)
		"sanctum":
			if index % 3 == 1:
				draw_rect(Rect2(x + 6.0, 9.0, 2.0, 8.0), p.seam)
				draw_rect(Rect2(x + 5.0, 12.0, 5.0, 2.0), p.highlight)

func _palette() -> Dictionary:
	match region_kind:
		"forest":
			return {"side": Color("#182b29"), "top": Color("#354b38"), "rim": Color("#8a9a5c"), "rim_shadow": Color("#263c31"), "highlight": Color("#718653"), "seam": Color("#24392f"), "accent": Color("#9eae68"), "face_light": Color("#40543b"), "face_detail": Color("#2b402f")}
		"mountains":
			return {"side": Color("#303b48"), "top": Color("#596b75"), "rim": Color("#c4d0cb"), "rim_shadow": Color("#465663"), "highlight": Color("#9cabb0"), "seam": Color("#3d4c59"), "accent": Color("#c5d1cf"), "face_light": Color("#687c87"), "face_detail": Color("#435461")}
		"manor":
			return {"side": Color("#302735"), "top": Color("#514052"), "rim": Color("#b18b78"), "rim_shadow": Color("#493947"), "highlight": Color("#80677a"), "seam": Color("#392f3d"), "accent": Color("#c09b82"), "face_light": Color("#604b60"), "face_detail": Color("#403345")}
		"swamp":
			return {"side": Color("#26372e"), "top": Color("#46583b"), "rim": Color("#a0a36a"), "rim_shadow": Color("#394b38"), "highlight": Color("#71804b"), "seam": Color("#304334"), "accent": Color("#b0b36e"), "face_light": Color("#536343"), "face_detail": Color("#344936")}
		"fortress":
			return {"side": Color("#292b39"), "top": Color("#494451"), "rim": Color("#a34f61"), "rim_shadow": Color("#3c3948"), "highlight": Color("#71616b"), "seam": Color("#34313f"), "accent": Color("#c27679"), "face_light": Color("#57505d"), "face_detail": Color("#393744")}
		"sanctum":
			return {"side": Color("#30243a"), "top": Color("#59415a"), "rim": Color("#d29ab1"), "rim_shadow": Color("#49334e"), "highlight": Color("#8c6484"), "seam": Color("#3d2d47"), "accent": Color("#e0a9c1"), "face_light": Color("#694c68"), "face_detail": Color("#44314d")}
		_:
			return {"side": Color("#41413d"), "top": Color("#71694f"), "rim": Color("#d4bd86"), "rim_shadow": Color("#5a5548"), "highlight": Color("#a1956b"), "seam": Color("#514b40"), "accent": Color("#e0c78d"), "face_light": Color("#817456"), "face_detail": Color("#5a5344")}
