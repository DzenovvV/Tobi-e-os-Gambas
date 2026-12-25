extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	var state = GameStateScript.new()
	var failures: Array[String] = []

	if state._safe_int("42", -1) != 42:
		failures.append("string integer parsing")
	if state._safe_int("not-a-number", 7) != 7:
		failures.append("invalid integer fallback")
	if state._safe_bool("false", true):
		failures.append("false string parsing")
	if not state._safe_bool("true", false):
		failures.append("true string parsing")
	if not state._is_supported_save_version(1) or not state._is_supported_save_version(2):
		failures.append("backward-compatible save versions")
	if state._is_supported_save_version(999):
		failures.append("future save version rejection")

	var flags := state._validated_flags({"dash": true, "unknown_ability": true}, GameStateScript.ABILITY_IDS)
	if not flags.has("dash") or flags.has("unknown_ability"):
		failures.append("ability allowlist")
	var boss_flags := state._validated_flags({"forest_crest": true, "warlord_crest": true}, GameStateScript.ABILITY_IDS)
	if not boss_flags.has("forest_crest") or not boss_flags.has("warlord_crest"):
		failures.append("boss unlock persistence")

	var forest_scene := load("res://scenes/forest.tscn") as PackedScene
	if forest_scene == null:
		failures.append("forest scene resource")
	else:
		var forest_root := forest_scene.instantiate()
		var quest_enemy_count := 0
		for node in forest_root.find_children("*", "", true, false):
			if node.is_in_group("forest_quest_enemy"):
				quest_enemy_count += 1
		if quest_enemy_count != 3:
			failures.append("Laika patrol enemy count")
		forest_root.free()

	var quests := state._validated_quests({
		"forest_patrol": {"state": "active", "progress": 99},
		"broken": {"state": "impossible", "progress": 1},
		"invalid_shape": "not a dictionary"
	})
	if quests.get("forest_patrol", {}).get("state", "") != "ready":
		failures.append("quest progress normalization")
	if quests.has("broken") or quests.has("invalid_shape"):
		failures.append("invalid quest filtering")

	var regions := state._validated_region_flags({"World": true, "UnknownRegion": true})
	if not regions.has("World") or regions.has("UnknownRegion"):
		failures.append("region allowlist")

	var weapons := state._validated_ids(["fake_weapon", "rusted_sword", "rusted_sword"], state.weapon_data, "rusted_sword")
	if weapons.size() != 1 or weapons[0] != "rusted_sword":
		failures.append("owned equipment filtering")

	var warlord = preload("res://scripts/skunk_warlord.gd").new()
	warlord.defeated = true
	warlord.take_damage(9999)
	if warlord.health != 1250:
		failures.append("one-time Lorde defeat guard")
	warlord.free()

	var protected_state = GameStateScript.new()
	protected_state.save_blocked = true
	if protected_state.save_game():
		failures.append("unsupported save overwrite protection")
	protected_state.free()

	var backup_test = GameStateScript.new()
	backup_test.level = 7
	backup_test.current_health = 124
	backup_test.current_mp = 58
	if not backup_test.save_game():
		failures.append("initial save write")
	backup_test.level = 9
	if not backup_test.save_game():
		failures.append("backup save write")
	var damaged_file := FileAccess.open("user://tobi_save.cfg", FileAccess.WRITE)
	if damaged_file == null:
		failures.append("corrupt primary save fixture")
	else:
		damaged_file.store_string("invalid config content")
		damaged_file.close()
	var recovered_state = GameStateScript.new()
	if not recovered_state.load_game() or recovered_state.level != 7:
		failures.append("backup recovery")
	if recovered_state.current_health != 100 or recovered_state.current_mp != 40:
		failures.append("equipment resource maximum normalization")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://tobi_save.cfg"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://tobi_save.bak"))
	backup_test.free()
	recovered_state.free()

	if failures.size() > 0:
		for failure in failures:
			push_error("GameState validation failed: " + failure)
		quit(1)
		return

	print("GameState validation passed: scalar parsing, abilities, quests, regions and equipment.")
	quit(0)
