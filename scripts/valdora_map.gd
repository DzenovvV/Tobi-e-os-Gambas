extends Control

const MAP_POINTS := {
	"World": Vector2(18, 86),
	"DarkForest": Vector2(62, 62),
	"RockyMountains": Vector2(104, 30),
	"AbandonedManor": Vector2(145, 55),
	"SkunkSwamp": Vector2(187, 82),
	"BlackFortress": Vector2(145, 103),
	"RabbitSanctum": Vector2(194, 111),
	"GagongoForest": Vector2(62, 103)
}
const MAP_LABELS := {
	"World": "Vila",
	"DarkForest": "Floresta",
	"RockyMountains": "Montanhas",
	"AbandonedManor": "Mansão",
	"SkunkSwamp": "Pântano",
	"BlackFortress": "Fortaleza",
	"RabbitSanctum": "Santuário",
	"GagongoForest": "Gagongo"
}
const MAP_LINKS := [
	["World", "DarkForest"],
	["DarkForest", "RockyMountains"],
	["RockyMountains", "AbandonedManor"],
	["AbandonedManor", "SkunkSwamp"],
	["SkunkSwamp", "BlackFortress"],
	["BlackFortress", "RabbitSanctum"],
	["DarkForest", "GagongoForest"]
]

func _draw() -> void:
	var font := get_theme_default_font()
	var current_scene := get_tree().current_scene
	var current_region := current_scene.name if current_scene != null else ""
	for link in MAP_LINKS:
		if link[1] == "GagongoForest" and not GameState.visited_regions.get("GagongoForest", false):
			continue
		var start: Vector2 = MAP_POINTS[link[0]]
		var finish: Vector2 = MAP_POINTS[link[1]]
		var discovered := GameState.visited_regions.get(link[0], false) and GameState.visited_regions.get(link[1], false)
		draw_line(start, finish, Color("#b89563", 0.82) if discovered else Color("#5e5960", 0.72), 2.0, true)
	for region_id in MAP_POINTS:
		if region_id == "GagongoForest" and not GameState.visited_regions.get("GagongoForest", false):
			continue
		var point: Vector2 = MAP_POINTS[region_id]
		var visited: bool = GameState.visited_regions.get(region_id, false)
		var is_current := current_region == region_id
		var fill := Color("#d5b477") if visited else Color("#373943")
		var outline := Color("#f5dfad") if is_current else Color("#8c806d")
		if is_current:
			draw_circle(point, 9.0, Color("#e7bd6d", 0.22))
		draw_circle(point, 5.0, outline)
		draw_circle(point, 3.0, fill)
		var label_position := point + Vector2(-13, 15)
		if region_id == "RockyMountains":
			label_position += Vector2(-3, -3)
		elif region_id == "RabbitSanctum":
			label_position += Vector2(-17, 0)
		draw_string(font, label_position, MAP_LABELS[region_id], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#e9e1d4") if visited or is_current else Color("#99939a"))
	var boss_regions := {
		"DarkForest": ["sergeant_gamba", "captain_gamba"],
		"RockyMountains": ["lieutenant_gamba"],
		"AbandonedManor": ["commander_gamba"],
		"SkunkSwamp": ["general_gamba"],
		"BlackFortress": ["warlord_gamba"],
		"RabbitSanctum": ["exiled_rabbit"]
	}
	for region_id in boss_regions:
		var boss_ids: Array = boss_regions[region_id]
		var all_defeated := true
		for boss_id in boss_ids:
			if not GameState.has_defeated_boss(boss_id):
				all_defeated = false
				break
		var marker := MAP_POINTS[region_id] + Vector2(8, -7)
		draw_circle(marker, 2.5, Color("#8fc58c") if all_defeated else Color("#bd6b61"))
