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

	var flags := state._validated_flags({"dash": true, "unknown_ability": true}, GameStateScript.ABILITY_IDS)
	if not flags.has("dash") or flags.has("unknown_ability"):
		failures.append("ability allowlist")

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

	if failures.size() > 0:
		for failure in failures:
			push_error("GameState validation failed: " + failure)
		quit(1)
		return

	print("GameState validation passed: scalar parsing, abilities, quests, regions and equipment.")
	quit(0)
