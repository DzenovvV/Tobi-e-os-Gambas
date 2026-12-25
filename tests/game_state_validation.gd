extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")
const BossCodexScript = preload("res://scripts/boss_codex.gd")
const PlayerScript = preload("res://scripts/player.gd")

func _initialize() -> void:
	# Camera anticipation follows momentum as well as facing, with bounded travel.
	var camera_right: Vector2 = PlayerScript.get_camera_lookahead(150.0, -180.0, 1)
	var camera_left: Vector2 = PlayerScript.get_camera_lookahead(-150.0, 180.0, -1)
	var camera_clamped: Vector2 = PlayerScript.get_camera_lookahead(1200.0, -1200.0, 1)
	if camera_right.x <= 0.0 or camera_left.x >= 0.0:
		failures.append("camera lookahead follows movement direction")
	if camera_right.y <= 0.0 or camera_left.y >= 0.0:
		failures.append("camera lookahead previews vertical movement")
	if absf(camera_clamped.x) > 28.001 or absf(camera_clamped.y) > 9.001:
		failures.append("camera lookahead remains bounded during high-speed movement")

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
	if not state._is_supported_save_version(1) or not state._is_supported_save_version(2) or not state._is_supported_save_version(3) or not state._is_supported_save_version(4) or not state._is_supported_save_version(5) or not state._is_supported_save_version(6) or not state._is_supported_save_version(7):
		failures.append("backward-compatible save versions")
	if state._is_supported_save_version(999):
		failures.append("future save version rejection")
	if state._safe_float("12.5", -1.0) != 12.5 or state._safe_float("bad", 4.0) != 4.0:
		failures.append("safe checkpoint coordinate parsing")
	if not state.is_valid_checkpoint_scene("res://scenes/fortress.tscn") or state.is_valid_checkpoint_scene("res://scenes/unknown.tscn"):
		failures.append("checkpoint scene allowlist")
	if state.checkpoint_scene_path != "res://scenes/world.tscn" or state.checkpoint_position != Vector2(120.0, 260.0):
		failures.append("default checkpoint")

	var flags := state._validated_flags({"dash": true, "shadow_step": "false", "unknown_ability": true}, GameStateScript.ABILITY_IDS)
	if not flags.has("dash") or flags.has("shadow_step") or flags.has("unknown_ability"):
		failures.append("ability allowlist")
	var boss_flags := state._validated_flags({"forest_crest": true, "warlord_crest": true}, GameStateScript.ABILITY_IDS)
	if not boss_flags.has("forest_crest") or not boss_flags.has("warlord_crest"):
		failures.append("boss unlock persistence")
	var boss_reward_abilities: Array[String] = ["sergeant_badge", "forest_crest", "mountain_breaker", "manor_seal", "swamp_ward", "warlord_crest"]
	for ability_id in boss_reward_abilities:
		if not GameStateScript.ABILITY_IDS.has(ability_id):
			failures.append("missing boss ability: " + ability_id)
	var official_boss_ids: Array[String] = ["sergeant_gamba", "captain_gamba", "lieutenant_gamba", "commander_gamba", "general_gamba", "warlord_gamba", "exiled_rabbit"]
	for boss_id in official_boss_ids:
		if not state.BOSS_NAMES.has(boss_id):
			failures.append("missing boss registry entry: " + boss_id)

	var first_boss_rank: Dictionary = BossCodexScript.get_next_rank([])
	if first_boss_rank.get("id", "") != "sergeant_gamba" or int(first_boss_rank.get("tier", 0)) != 1:
		failures.append("boss codex starts with the sergeant")
	var post_commander_rank: Dictionary = BossCodexScript.get_next_rank(["sergeant_gamba", "captain_gamba", "lieutenant_gamba", "commander_gamba"])
	if post_commander_rank.get("id", "") != "general_gamba" or post_commander_rank.get("region", "") != "Pântano dos Gambás":
		failures.append("boss codex advances through the campaign hierarchy")
	var final_boss_rank: Dictionary = BossCodexScript.get_next_rank(["sergeant_gamba", "captain_gamba", "lieutenant_gamba", "commander_gamba", "general_gamba", "warlord_gamba"])
	if final_boss_rank.get("id", "") != "exiled_rabbit" or int(final_boss_rank.get("tier", 0)) != 7:
		failures.append("boss codex reveals the exiled rabbit after the warlord")
	if not BossCodexScript.get_next_rank(["sergeant_gamba", "captain_gamba", "lieutenant_gamba", "commander_gamba", "general_gamba", "warlord_gamba", "exiled_rabbit"]).is_empty():
		failures.append("boss codex completes after the exiled rabbit")

	# Load every campaign region, not just the starting area. This catches
	# broken PackedScene references before the player reaches a later chapter.
	var campaign_scenes: Array[String] = [
		"res://scenes/world.tscn",
		"res://scenes/forest.tscn",
		"res://scenes/mountains.tscn",
		"res://scenes/manor.tscn",
		"res://scenes/swamp.tscn",
		"res://scenes/fortress.tscn",
		"res://scenes/rabbit_sanctum.tscn",
		"res://scenes/gagongo_forest.tscn"
	]
	for scene_path in campaign_scenes:
		var campaign_scene := load(scene_path) as PackedScene
		if campaign_scene == null:
			failures.append("campaign scene resource: " + scene_path)
			continue
		var campaign_root := campaign_scene.instantiate()
		if campaign_root.find_child("Player", true, false) == null:
			failures.append("campaign scene missing player: " + scene_path)
		if campaign_root.find_child("HUD", true, false) == null:
			failures.append("campaign scene missing HUD: " + scene_path)
		campaign_root.free()

	var backdrop_script_file := FileAccess.open("res://scripts/region_backdrop.gd", FileAccess.READ)
	if backdrop_script_file == null:
		failures.append("regional backdrop renderer resource")
	else:
		var backdrop_source := backdrop_script_file.get_as_text()
		for backdrop_feature in ["func _draw_far_silhouette", "func _draw_mid_silhouette", "func _draw_ground_fog", '"forest"', '"mountains"', '"manor"', '"swamp"', '"fortress"', '"sanctum"']:
			if not backdrop_source.contains(backdrop_feature):
				failures.append("regional backdrop feature: " + backdrop_feature)
		backdrop_script_file.close()
	var backdrop_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for backdrop_scene_path in backdrop_expectations:
		var backdrop_scene := load(backdrop_scene_path) as PackedScene
		if backdrop_scene == null:
			failures.append("backdrop scene load: " + backdrop_scene_path)
			continue
		var backdrop_root := backdrop_scene.instantiate()
		var backdrop_node := backdrop_root.get_node_or_null("RegionalBackdrop")
		if backdrop_node == null or backdrop_node.region_kind != backdrop_expectations[backdrop_scene_path]:
			failures.append("backdrop theme assignment: " + backdrop_scene_path)
		backdrop_root.free()

	# Mountain silhouettes must not paint an opaque full-screen layer over the regional backdrop.
	var mountains_art_file := FileAccess.open("res://scripts/mountains.gd", FileAccess.READ)
	if mountains_art_file == null:
		failures.append("mountain silhouette renderer resource")
	else:
		var mountains_art_source := mountains_art_file.get_as_text()
		if not mountains_art_source.contains("z_index = -10") or not mountains_art_source.contains("texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST"):
			failures.append("mountain silhouette layer and pixel filtering")
		if mountains_art_source.contains('draw_rect(Rect2(-100, 0, 2100, 360), Color("#111923"))'):
			failures.append("mountain silhouette must preserve regional backdrop sky")
		mountains_art_file.close()

	var architecture_file := FileAccess.open("res://scripts/region_architecture.gd", FileAccess.READ)
	if architecture_file == null:
		failures.append("regional architecture renderer resource")
	else:
		var architecture_source := architecture_file.get_as_text()
		for architecture_feature in ["func _draw_village()", "func _draw_forest()", "func _draw_mountains()", "func _draw_manor()", "func _draw_swamp()", "func _draw_fortress()", "func _draw_sanctum()", "texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST"]:
			if not architecture_source.contains(architecture_feature):
				failures.append("regional architecture feature: " + architecture_feature)
		architecture_file.close()
	var architecture_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for architecture_scene_path in architecture_expectations:
		var architecture_scene := load(architecture_scene_path) as PackedScene
		if architecture_scene == null:
			failures.append("architecture scene load: " + architecture_scene_path)
			continue
		var architecture_root := architecture_scene.instantiate()
		var architecture_node := architecture_root.get_node_or_null("RegionalArchitecture")
		if architecture_node == null or architecture_node.region_kind != architecture_expectations[architecture_scene_path]:
			failures.append("architecture theme assignment: " + architecture_scene_path)
		architecture_root.free()

	if not FileAccess.file_exists("res://assets/tiles/region_floor_atlas.svg"):
		failures.append("regional pixel floor atlas missing")
	if not FileAccess.file_exists("res://assets/tiles/region_wall_atlas.svg"):
		failures.append("regional pixel wall atlas missing")
	var floor_art_file := FileAccess.open("res://scripts/region_floor_art.gd", FileAccess.READ)
	if floor_art_file == null:
		failures.append("regional floor art renderer resource")
	else:
		var floor_art_source := floor_art_file.get_as_text()
		for floor_feature in ["const TILE_WIDTH := 32.0", "const FLOOR_ATLAS := preload(\"res://assets/tiles/region_floor_atlas.svg\")", "const WALL_ATLAS := preload(\"res://assets/tiles/region_wall_atlas.svg\")", "draw_texture_rect_region", "TEXTURE_FILTER_NEAREST", "func _draw()", "func _draw_tile_top(", "func _draw_material_mark(", " _draw_material_mark(x, TILE_TOP, index, p)".trim(), "func _draw_tile_face(", "func _draw_face_detail(", "Deterministic variation breaks repetition", "func _palette()", "draw_colored_polygon", '"forest"', '"mountains"', '"manor"', '"swamp"', '"fortress"', '"sanctum"']:
			if not floor_art_source.contains(floor_feature):
				failures.append("regional floor art feature: " + floor_feature)
		floor_art_file.close()
	var floor_art_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for floor_scene_path in floor_art_expectations:
		var floor_scene := load(floor_scene_path) as PackedScene
		if floor_scene == null:
			failures.append("floor art scene load: " + floor_scene_path)
			continue
		var floor_root := floor_scene.instantiate()
		var floor_art_node := floor_root.get_node_or_null("Floor/SurfaceArt")
		if floor_art_node == null or floor_art_node.region_kind != floor_art_expectations[floor_scene_path]:
			failures.append("floor art theme assignment: " + floor_scene_path)
		floor_root.free()

	var foreground_file := FileAccess.open("res://scripts/region_foreground.gd", FileAccess.READ)
	if foreground_file == null:
		failures.append("regional foreground renderer resource")
	else:
		var foreground_source := foreground_file.get_as_text()
		for foreground_feature in ["func _draw()", "func _draw_fern(", "func _draw_rock_cluster(", "func _draw_reeds(", "func _draw_arcane_crystal(", "texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST"]:
			if not foreground_source.contains(foreground_feature):
				failures.append("regional foreground feature: " + foreground_feature)
		foreground_file.close()
	var foreground_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for foreground_scene_path in foreground_expectations:
		var foreground_scene := load(foreground_scene_path) as PackedScene
		if foreground_scene == null:
			failures.append("foreground scene load: " + foreground_scene_path)
			continue
		var foreground_root := foreground_scene.instantiate()
		var foreground_node := foreground_root.get_node_or_null("RegionalForeground")
		if foreground_node == null or foreground_node.region_kind != foreground_expectations[foreground_scene_path]:
			failures.append("foreground theme assignment: " + foreground_scene_path)
		foreground_root.free()

	var landmark_file := FileAccess.open("res://scripts/region_landmarks.gd", FileAccess.READ)
	if landmark_file == null:
		failures.append("regional landmark renderer resource")
	else:
		var landmark_source := landmark_file.get_as_text()
		for landmark_feature in ["func _draw_village()", "func _draw_forest()", "func _draw_mountains()", "func _draw_manor()", "func _draw_swamp()", "func _draw_fortress()", "func _draw_sanctum()"]:
			if not landmark_source.contains(landmark_feature):
				failures.append("regional landmark feature: " + landmark_feature)
		for mountain_clue in ["func _draw_route_crystal(", "Vector2(1018.0, 260.0)", "Vector2(1154.0, 224.0)", "Vector2(1488.0, 145.0)", 'Color("#d7edf0", 0.82)']:
			if not landmark_source.contains(mountain_clue):
				failures.append("mountain ascent visual clue: " + mountain_clue)
		landmark_file.close()
	var landmark_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for landmark_scene_path in landmark_expectations:
		var landmark_scene := load(landmark_scene_path) as PackedScene
		if landmark_scene == null:
			failures.append("landmark scene load: " + landmark_scene_path)
			continue
		var landmark_root := landmark_scene.instantiate()
		var landmark_node := landmark_root.get_node_or_null("RegionalLandmarks")
		if landmark_node == null or landmark_node.region_kind != landmark_expectations[landmark_scene_path]:
			failures.append("landmark theme assignment: " + landmark_scene_path)
		landmark_root.free()

	var lighting_file := FileAccess.open("res://scripts/region_lighting.gd", FileAccess.READ)
	if lighting_file == null:
		failures.append("regional lighting renderer resource")
	else:
		var lighting_source := lighting_file.get_as_text()
		for lighting_feature in ["Vector2(1152.0, 222.0)", "Vector2(1518.0, 145.0)"]:
			if not lighting_source.contains(lighting_feature):
				failures.append("mountain upper route lighting anchor: " + lighting_feature)
		lighting_file.close()
	var ambience_file := FileAccess.open("res://scripts/region_ambience.gd", FileAccess.READ)
	if ambience_file == null:
		failures.append("regional ambience renderer resource")
	else:
		var ambience_source := ambience_file.get_as_text()
		for ambience_feature in ["func _process(delta: float)", "func _draw()", "func _particle_color()", "func _particle_speed(index: int)"]:
			if not ambience_source.contains(ambience_feature):
				failures.append("regional ambience feature: " + ambience_feature)
		ambience_file.close()
	var ambience_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for ambience_scene_path in ambience_expectations:
		var ambience_scene := load(ambience_scene_path) as PackedScene
		if ambience_scene == null:
			failures.append("ambience scene load: " + ambience_scene_path)
			continue
		var ambience_root := ambience_scene.instantiate()
		var ambience_node := ambience_root.get_node_or_null("RegionalAmbience")
		if ambience_node == null or ambience_node.region_kind != ambience_expectations[ambience_scene_path]:
			failures.append("ambience theme assignment: " + ambience_scene_path)
		ambience_root.free()

	var lighting_file := FileAccess.open("res://scripts/region_lighting.gd", FileAccess.READ)
	if lighting_file == null:
		failures.append("regional lighting renderer resource")
	else:
		var lighting_source := lighting_file.get_as_text()
		for lighting_feature in ["func _process(delta: float)", "func _draw()", "func _draw_soft_glow(", "func _light_anchors()", "func _glow_color()"]:
			if not lighting_source.contains(lighting_feature):
				failures.append("regional lighting feature: " + lighting_feature)
		lighting_file.close()
	var lighting_expectations := {
		"res://scenes/world.tscn": "village",
		"res://scenes/forest.tscn": "forest",
		"res://scenes/mountains.tscn": "mountains",
		"res://scenes/manor.tscn": "manor",
		"res://scenes/swamp.tscn": "swamp",
		"res://scenes/fortress.tscn": "fortress",
		"res://scenes/rabbit_sanctum.tscn": "sanctum"
	}
	for lighting_scene_path in lighting_expectations:
		var lighting_scene := load(lighting_scene_path) as PackedScene
		if lighting_scene == null:
			failures.append("lighting scene load: " + lighting_scene_path)
			continue
		var lighting_root := lighting_scene.instantiate()
		var lighting_node := lighting_root.get_node_or_null("RegionalLighting")
		if lighting_node == null or lighting_node.region_kind != lighting_expectations[lighting_scene_path]:
			failures.append("lighting theme assignment: " + lighting_scene_path)
		lighting_root.free()

	var region_scripts: Array[String] = [
		"res://scripts/world.gd",
		"res://scripts/forest.gd",
		"res://scripts/mountains.gd",
		"res://scripts/manor.gd",
		"res://scripts/swamp.gd",
		"res://scripts/fortress.gd",
		"res://scripts/final_arena.gd",
		"res://scripts/gagongo_arena.gd"
	]
	for script_path in region_scripts:
		var script_file := FileAccess.open(script_path, FileAccess.READ)
		if script_file == null:
			failures.append("region script resource: " + script_path)
			continue
		var script_source := script_file.get_as_text()
		if not script_source.contains("consume_transition_spawn"):
			failures.append("region does not consume transition spawn: " + script_path)
		script_file.close()

	var checkpoint_sources := {
		"res://scripts/world.gd": "var has_arrival_spawn := GameState.pending_transition_spawn.x >= 0.0",
		"res://scripts/save_shrine.gd": "set_checkpoint(current_scene.scene_file_path, player.global_position)",
		"res://scripts/player.gd": "GameState.checkpoint_scene_path"
	}
	for script_path in checkpoint_sources:
		var checkpoint_file := FileAccess.open(script_path, FileAccess.READ)
		if checkpoint_file == null:
			failures.append("checkpoint integration script: " + script_path)
			continue
		if not checkpoint_file.get_as_text().contains(checkpoint_sources[script_path]):
			failures.append("missing checkpoint integration: " + script_path)
		checkpoint_file.close()

	var hud_portrait_file := FileAccess.open("res://scripts/hud.gd", FileAccess.READ)
	if hud_portrait_file == null:
		failures.append("HUD portrait integration")
	else:
		var hud_portrait_source := hud_portrait_file.get_as_text()
		for portrait_feature in [
			"res://assets/tobi_approved_portrait.png",
			"portrait.texture = TOBI_PORTRAIT",
			"TextureRect.STRETCH_KEEP_ASPECT_CENTERED"
		]:
			if not hud_portrait_source.contains(portrait_feature):
				failures.append("approved Tobi portrait: " + portrait_feature)
		hud_portrait_file.close()
	if not FileAccess.file_exists("res://assets/tobi_approved_portrait.png"):
		failures.append("approved Tobi portrait asset missing")

	var shield_catalog := state.get_equipped_shield_data()
	if str(shield_catalog.get("name", "")) != "Broquel da Vila":
		failures.append("starter buckler is equipped by default")
	if state.shield_data.size() != 3 or not state.shield_data.has("ranger_shield") or not state.shield_data.has("fortress_shield"):
		failures.append("three shield archetypes are available")
	if float(state.shield_data["fortress_shield"].get("max_stamina", 0.0)) <= float(state.shield_data["village_buckler"].get("max_stamina", 0.0)):
		failures.append("fortress shield has higher stamina capacity")

	if state.gloves_data.size() < 4 or state.boots_data.size() < 4:
		failures.append("glove and boot catalogs contain multiple equipment choices")
	if str(state.get_equipped_gloves_data().get("name", "")) != "Luvas de Aprendiz":
		failures.append("starter gloves are equipped by default")
	if str(state.get_equipped_boots_data().get("name", "")) != "Botas de Caminhante":
		failures.append("starter boots are equipped by default")
	if not state.equip_gloves("duelist_gauntlets") or state.get_total_strength() <= state.strength:
		failures.append("gloves contribute their strength bonus")
	state.equip_gloves("apprentice_gloves")
	if not state.equip_boots("mountain_greaves") or state.get_total_defense() <= state.defense + int(state.get_equipped_armor_data().get("defense", 0)):
		failures.append("boots contribute their defense bonus")
	state.equip_boots("walker_boots")

	var merchant_script = FileAccess.open("res://scripts/village_npc.gd", FileAccess.READ)
	if merchant_script != null:
		var merchant_source := merchant_script.get_as_text()
		for shop_feature in ["_purchase_ranger_gloves", "_purchase_ranger_boots", "RANGER_GLOVES_PRICE", "RANGER_BOOTS_PRICE", "GameState.add_gloves(\"ranger_gloves\")", "GameState.add_boots(\"ranger_boots\")"]:
			if not merchant_source.contains(shop_feature):
				failures.append("Bolota merchant gear integration: " + shop_feature)
		merchant_script.close()

	var player_combat_script = load("res://scripts/player.gd")
	if player_combat_script != null:
		var light_attack: Dictionary = player_combat_script.get_attack_classification(1)
		var heavy_attack: Dictionary = player_combat_script.get_attack_classification(2)
		var devastating_attack: Dictionary = player_combat_script.get_attack_classification(3)
		var special_attack: Dictionary = player_combat_script.get_attack_classification(4)
		if not bool(light_attack.get("parryable", false)) or not bool(heavy_attack.get("parryable", false)) or bool(devastating_attack.get("parryable", true)) or bool(special_attack.get("parryable", true)):
			failures.append("attack tiers separate parryable and unavoidable threats")
		if float(state.shield_data["fortress_shield"].get("block_reduction", 0.0)) <= float(state.shield_data["village_buckler"].get("block_reduction", 0.0)):
			failures.append("fortress shield improves block mitigation")
		if player_combat_script.is_attack_active(0.0) or player_combat_script.is_attack_active(0.21) or player_combat_script.is_attack_active(0.79) or player_combat_script.is_attack_active(1.0):
			failures.append("player attack has no damage during anticipation or recovery")
		if not player_combat_script.is_attack_active(0.22) or not player_combat_script.is_attack_active(0.5) or not player_combat_script.is_attack_active(0.78):
			failures.append("player attack active window includes readable swing frames")
		if player_combat_script.get_weapon_impact_color("sword") == player_combat_script.get_weapon_impact_color("whip"):
			failures.append("sword and whip impact palettes remain distinct")
		if player_combat_script.get_weapon_impact_color("axe") == player_combat_script.get_weapon_impact_color("dagger"):
			failures.append("axe and dagger impact palettes remain distinct")
		if player_combat_script.get_weapon_impact_scale("axe", 1) <= player_combat_script.get_weapon_impact_scale("sword", 1):
			failures.append("axe impact carries heavier visual weight")
		if player_combat_script.get_weapon_impact_scale("dagger", 1) >= player_combat_script.get_weapon_impact_scale("whip", 1):
			failures.append("dagger impact remains the lightest profile")
		if player_combat_script.get_weapon_impact_scale("sword", 3) <= player_combat_script.get_weapon_impact_scale("sword", 1):
			failures.append("combo finisher impact escalates")
		var sword_visual: Dictionary = player_combat_script.get_attack_visual_profile("sword")
		var whip_visual: Dictionary = player_combat_script.get_attack_visual_profile("whip")
		var axe_visual: Dictionary = player_combat_script.get_attack_visual_profile("axe")
		var dagger_visual: Dictionary = player_combat_script.get_attack_visual_profile("dagger")
		if int(whip_visual.trails) <= 1 or int(dagger_visual.trails) <= 1:
			failures.append("whip and dagger request layered swing trails")
		if float(whip_visual.reach) <= float(sword_visual.reach) or int(whip_visual.trails) != 2:
			failures.append("whip swing has an extended double-trail profile")
		if float(axe_visual.width) <= float(sword_visual.width):
			failures.append("axe swing carries a heavier visual profile")
		if float(dagger_visual.reach) >= float(sword_visual.reach) or int(dagger_visual.trails) != 2:
			failures.append("dagger swing stays compact with paired trails")
		var idle_shear := player_combat_script.get_visual_skew("idle", 1.0, 1)
		var run_shear := player_combat_script.get_visual_skew("run", 1.0, 1)
		var reverse_run_shear := player_combat_script.get_visual_skew("run", 1.0, -1)
		var dodge_shear := player_combat_script.get_visual_skew("dodge", 0.0, 1)
		if absf(idle_shear) > 0.01:
			failures.append("Tobi idle shear remains almost imperceptible")
		if run_shear >= 0.0 or reverse_run_shear <= 0.0:
			failures.append("Tobi run shear follows facing direction")
		if dodge_shear >= 0.0:
			failures.append("Tobi dodge pose leans into travel")
		var run_transition: Vector2 = player_combat_script.get_transition_scale("idle", "run", 1.0)
		var jump_transition: Vector2 = player_combat_script.get_transition_scale("run", "jump", 1.0)
		var landing_transition: Vector2 = player_combat_script.get_transition_scale("jump", "fall", 1.0)
		var stop_transition: Vector2 = player_combat_script.get_transition_scale("run", "idle", 1.0)
		if run_transition.x <= 1.0 or run_transition.y >= 1.0:
			failures.append("idle-to-run transition has a restrained acceleration squash")
		if jump_transition.y <= 1.0 or jump_transition.x >= 1.0:
			failures.append("run-to-jump transition stretches vertically")
		if landing_transition.x <= 1.0 or landing_transition.y >= 1.0:
			failures.append("jump-to-fall transition prepares a soft landing")
		if stop_transition.x <= 1.0 or stop_transition.y >= 1.0:
			failures.append("run-to-idle transition settles the character")
		var sword_hitbox: Dictionary = player_combat_script.get_attack_hitbox(30.0, 1, "sword")
		var whip_hitbox: Dictionary = player_combat_script.get_attack_hitbox(30.0, 1, "whip")
		var dagger_hitbox: Dictionary = player_combat_script.get_attack_hitbox(30.0, 1, "dagger")
		var finisher_hitbox: Dictionary = player_combat_script.get_attack_hitbox(30.0, 3, "sword")
		if float(whip_hitbox.height) <= float(sword_hitbox.height):
			failures.append("whip vertical reach specialization")
		if float(dagger_hitbox.width) >= float(sword_hitbox.width):
			failures.append("dagger narrower attack profile")
		if float(finisher_hitbox.width) <= float(sword_hitbox.width) or float(finisher_hitbox.reach) <= float(sword_hitbox.reach):
			failures.append("combo finisher hitbox scaling")

	var enemy_combat_script = load("res://scripts/enemy.gd")
	if enemy_combat_script != null:
		if enemy_combat_script.get_hit_stop_duration(0) <= 0.0 or enemy_combat_script.get_hit_stop_duration(2) <= enemy_combat_script.get_hit_stop_duration(0):
			failures.append("enemy hit-stop scales slightly for heavier guard")
		if not enemy_combat_script._is_attack_range(110.0, 1):
			failures.append("scout engages inside ranged band")
		if enemy_combat_script._is_attack_range(40.0, 1) or enemy_combat_script._is_attack_range(170.0, 1):
			failures.append("scout maintains safe attack distance")
		if not enemy_combat_script._is_attack_range(36.0, 2) or enemy_combat_script._is_attack_range(50.0, 2):
			failures.append("guard melee engagement range")
		if enemy_combat_script.calculate_received_damage(20, 2, 1, 40.0) != 11:
			failures.append("guard frontal damage reduction")
		if enemy_combat_script.calculate_received_damage(20, 2, 1, -40.0) != 20:
			failures.append("guard rear vulnerability")
		if enemy_combat_script.calculate_received_damage(20, 0, 1, 40.0) != 20:
			failures.append("bruiser damage remains unchanged")
		if not enemy_combat_script._is_attack_range(30.0, 0) or enemy_combat_script._is_attack_range(110.0, 0):
			failures.append("bruiser retains melee engagement range")
	var scout_projectile_scene := load("res://scenes/skunk_spit.tscn") as PackedScene
	if scout_projectile_scene == null:
		failures.append("skunk scout projectile scene")
	else:
		var scout_projectile = scout_projectile_scene.instantiate()
		if not scout_projectile is Area2D:
			failures.append("skunk scout projectile collision area")
		scout_projectile.free()
	var enemy_source_file := FileAccess.open("res://scripts/enemy.gd", FileAccess.READ)
	if enemy_source_file == null:
		failures.append("enemy archetype source")
	else:
		var enemy_source := enemy_source_file.get_as_text()
		for scout_feature in ["enum Archetype", "SPIT_PROJECTILE", "SCOUT_MIN_RANGE", "SCOUT_RANGE", "Color(\"#e8e0d8\")", "Color(\"#b7d5a1\")", "Poison shooters announce the projectile lane", "aim_end", "Archetype.GUARD", "calculate_received_damage", "skunk_guard.svg"]:
			if not enemy_source.contains(scout_feature):
				failures.append("scout archetype feature: " + scout_feature)
		enemy_source_file.close()
	if enemy_combat_script == null:
		failures.append("enemy combat script")
	else:
		if not enemy_combat_script.is_strike_connected(Vector2(40, 0), 1):
			failures.append("enemy strike valid forward target")
		if enemy_combat_script.is_strike_connected(Vector2(-20, 0), 1):
			failures.append("enemy strike rejects target behind")
		if enemy_combat_script.is_strike_connected(Vector2(20, 31), 1):
			failures.append("enemy strike rejects vertical mismatch")
		if enemy_combat_script.is_strike_connected(Vector2(47, 0), 1):
			failures.append("enemy strike rejects target outside reach")
		if not enemy_combat_script.is_strike_connected(Vector2(-40, 0), -1):
			failures.append("enemy strike mirrored facing")

	if player_combat_script == null:
		failures.append("player combat script")
	else:
		if player_combat_script.get_next_combo_stage(1, 0.01) != 2 or player_combat_script.get_next_combo_stage(2, 0.01) != 3 or player_combat_script.get_next_combo_stage(3, 0.01) != 1:
			failures.append("combo stage progression inside link window")
		if player_combat_script.get_next_combo_stage(3, 0.0) != 1 or player_combat_script.get_next_combo_stage(9, 1.0) != 1:
			failures.append("combo stage reset and bounds")
		if not player_combat_script.can_begin_attack(0.01, 0.0, 0.0):
			failures.append("buffered attack becomes available after cooldown")
		if player_combat_script.can_begin_attack(0.0, 0.0, 0.0) or player_combat_script.can_begin_attack(0.1, 0.01, 0.0) or player_combat_script.can_begin_attack(0.1, 0.0, 0.1):
			failures.append("attack eligibility rejects empty buffer, cooldown and dodge")
		if player_combat_script.calculate_attack_damage(10, 15, 1, "sword") != 25:
			failures.append("first combo damage")
		if player_combat_script.calculate_attack_damage(10, 15, 2, "sword") != 30:
			failures.append("second combo damage")
		if player_combat_script.calculate_attack_damage(10, 15, 3, "sword") != 37:
			failures.append("finisher combo damage")
		if player_combat_script.calculate_attack_damage(10, 15, 3, "axe") != 42:
			failures.append("axe finisher specialization")
		if player_combat_script.calculate_attack_damage(10, 15, 0, "sword") != 25:
			failures.append("combo stage lower-bound normalization")
		if player_combat_script.calculate_attack_damage(10, 15, 9, "sword") != 37:
			failures.append("combo stage upper-bound normalization")

	var sergeant_art_file := FileAccess.open("res://assets/boss_sergeant.svg", FileAccess.READ)
	if sergeant_art_file == null:
		failures.append("sergeant boss art resource")
	else:
		var sergeant_art_source := sergeant_art_file.get_as_text()
		for art_feature in ["width=\"64\"", "height=\"64\"", "#c77f84", "#d7b45f"]:
			if not sergeant_art_source.contains(art_feature):
				failures.append("sergeant boss art detail: " + art_feature)
		sergeant_art_file.close()
	var sergeant_script_file := FileAccess.open("res://scripts/forest_sergeant.gd", FileAccess.READ)
	if sergeant_script_file == null:
		failures.append("sergeant boss visual script")
	else:
		var sergeant_source := sergeant_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"brace\"", "state == \"bash\"", "draw_arc(", "draw_line("]:
			if not sergeant_source.contains(visual_feature):
				failures.append("sergeant boss visual feature: " + visual_feature)
		sergeant_script_file.close()
	if not ResourceLoader.exists("res://scenes/forest_sergeant.tscn"):
		failures.append("sergeant boss scene resource")

	var captain_art_file := FileAccess.open("res://assets/boss_captain.svg", FileAccess.READ)
	if captain_art_file == null:
		failures.append("captain boss art resource")
	else:
		var captain_art_source := captain_art_file.get_as_text()
		for art_feature in ["width=\"68\"", "height=\"68\"", "#263c50", "#d0a74e"]:
			if not captain_art_source.contains(art_feature):
				failures.append("captain boss art detail: " + art_feature)
		captain_art_file.close()
	var captain_script_file := FileAccess.open("res://scripts/forest_captain.gd", FileAccess.READ)
	if captain_script_file == null:
		failures.append("captain boss visual script")
	else:
		var captain_source := captain_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"windup\"", "state == \"charge\"", "target_rotation", "draw_arc("]:
			if not captain_source.contains(visual_feature):
				failures.append("captain boss visual feature: " + visual_feature)
		for charge_feature in ["var charge_lane_length := 115.0", "charge_lane_length = clampf(absf(distance) + 42.0, 78.0, 190.0)", "var charge_travelled := absf(global_position.x - charge_start_x)", "charge_travelled >= charge_lane_length", "draw_line(Vector2(facing * 10.0, -22.0), Vector2(facing * (10.0 + charge_lane_length), -22.0)"]:
			if not captain_source.contains(charge_feature):
				failures.append("captain committed charge lane: " + charge_feature)
		captain_script_file.close()
	if not ResourceLoader.exists("res://scenes/forest_captain.tscn"):
		failures.append("captain boss scene resource")

	var lieutenant_art_file := FileAccess.open("res://assets/boss_lieutenant.svg", FileAccess.READ)
	if lieutenant_art_file == null:
		failures.append("lieutenant boss art resource")
	else:
		var lieutenant_art_source := lieutenant_art_file.get_as_text()
		for art_feature in ["width=\"68\"", "height=\"68\"", "#344657", "#c6a65b", "#9d7770"]:
			if not lieutenant_art_source.contains(art_feature):
				failures.append("lieutenant boss art detail: " + art_feature)
		lieutenant_art_file.close()
	var lieutenant_script_file := FileAccess.open("res://scripts/mountain_lieutenant.gd", FileAccess.READ)
	if lieutenant_script_file == null:
		failures.append("lieutenant boss visual script")
	else:
		var lieutenant_source := lieutenant_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"impact\"", "draw_arc(", "visual_clock"]:
			if not lieutenant_source.contains(visual_feature):
				failures.append("lieutenant boss visual feature: " + visual_feature)
		lieutenant_script_file.close()
	if not ResourceLoader.exists("res://scenes/mountain_lieutenant.tscn"):
		failures.append("lieutenant boss scene resource")

	var commander_art_file := FileAccess.open("res://assets/boss_commander.svg", FileAccess.READ)
	if commander_art_file == null:
		failures.append("commander boss art resource")
	else:
		var commander_art_source := commander_art_file.get_as_text()
		for art_feature in ["width=\"72\"", "height=\"72\"", "#4c2638", "#d6b75d", "#c18d82"]:
			if not commander_art_source.contains(art_feature):
				failures.append("commander boss art detail: " + art_feature)
		commander_art_file.close()
	var commander_script_file := FileAccess.open("res://scripts/manor_commander.gd", FileAccess.READ)
	if commander_script_file == null:
		failures.append("commander boss visual script")
	else:
		var commander_source := commander_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"signal\"", "state == \"sweep\"", "draw_arc(", "visual_clock"]:
			if not commander_source.contains(visual_feature):
				failures.append("commander boss visual feature: " + visual_feature)
		for guard_feature in ["func calculate_guarded_damage(amount: int, attacker_is_front: bool)", "roundi(float(amount) * 0.42)", "attacker_is_front = (player.global_position.x - global_position.x) * float(facing) >= 0.0", "if state == \"guard\":", "Color(0.72, 0.79, 0.88, 0.62)"]:
			if not commander_source.contains(guard_feature):
				failures.append("commander directional guard: " + guard_feature)
		commander_script_file.close()
	if not ResourceLoader.exists("res://scenes/manor_commander.tscn"):
		failures.append("commander boss scene resource")

	var general_art_file := FileAccess.open("res://assets/boss_general.svg", FileAccess.READ)
	if general_art_file == null:
		failures.append("general boss art resource")
	else:
		var general_art_source := general_art_file.get_as_text()
		for art_feature in ["width=\"72\"", "height=\"72\"", "#345044", "#a8c5a0"]:
			if not general_art_source.contains(art_feature):
				failures.append("general boss art detail: " + art_feature)
		general_art_file.close()
	var general_script_file := FileAccess.open("res://scripts/swamp_general.gd", FileAccess.READ)
	if general_script_file == null:
		failures.append("general boss visual script")
	else:
		var general_source := general_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"spore_windup\"", "draw_arc(", "visual_clock"]:
			if not general_source.contains(visual_feature):
				failures.append("general boss visual feature: " + visual_feature)
		for hazard_feature in ["var spore_lanes: Array[Vector2] = []", "func _mark_spore_lanes()", "spore_lanes = [Vector2(predicted_x, 8.0)", "var player_local := to_local(player.global_position)", "absf(player_local.x - lane.x) <= 34.0", "draw_arc(lane, 34.0", "for lane in spore_lanes"]:
			if not general_source.contains(hazard_feature):
				failures.append("general swamp spore hazard: " + hazard_feature)
		general_script_file.close()
	var warlord_art_file := FileAccess.open("res://assets/boss_warlord.svg", FileAccess.READ)
	if warlord_art_file == null:
		failures.append("warlord boss art resource")
	else:
		var warlord_art_source := warlord_art_file.get_as_text()
		for art_feature in ["width=\"76\"", "height=\"76\"", "#29213d", "#e0bd69"]:
			if not warlord_art_source.contains(art_feature):
				failures.append("warlord boss art detail: " + art_feature)
		warlord_art_file.close()
	var warlord_script_file := FileAccess.open("res://scripts/skunk_warlord.gd", FileAccess.READ)
	if warlord_script_file == null:
		failures.append("warlord boss visual script")
	else:
		var warlord_source := warlord_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"slam_windup\"", "draw_arc(", "visual_clock"]:
			if not warlord_source.contains(visual_feature):
				failures.append("warlord boss visual feature: " + visual_feature)
		for phase_feature in ["var phase := 1", "if health <= MAX_HEALTH / 2 and phase == 1:", "phase = 2", "player.take_damage(34 if phase == 1 else 42)", "var size_factor := 1.0 if phase == 1 else 1.07"]:
			if not warlord_source.contains(phase_feature):
				failures.append("warlord phase escalation: " + phase_feature)
		for feint_feature in ["feint_windup", "feint_dash", "feint_has_hit", "feint_cycle_complete", "player.take_damage(28)", "draw_line(Vector2(-facing * 35, -18)"]:
			if not warlord_source.contains(feint_feature):
				failures.append("warlord phase-two feint attack: " + feint_feature)
		warlord_script_file.close()

	var rabbit_art_file := FileAccess.open("res://assets/exiled_rabbit.svg", FileAccess.READ)
	if rabbit_art_file == null:
		failures.append("exiled rabbit boss art resource")
	else:
		var rabbit_art_source := rabbit_art_file.get_as_text()
		for art_feature in ["width=\"96\"", "height=\"112\"", "#171522", "#9b405b", "#f0d38c"]:
			if not rabbit_art_source.contains(art_feature):
				failures.append("exiled rabbit boss art detail: " + art_feature)
		rabbit_art_file.close()
	var rabbit_script_file := FileAccess.open("res://scripts/exiled_rabbit.gd", FileAccess.READ)
	if rabbit_script_file == null:
		failures.append("exiled rabbit boss visual script")
	else:
		var rabbit_source := rabbit_script_file.get_as_text()
		for visual_feature in ["func _update_boss_visual", "sprite.flip_h", "state == \"sigil_windup\"", "state == \"shadow_dash\"", "draw_arc(", "visual_clock", "phase == 2"]:
			if not rabbit_source.contains(visual_feature):
				failures.append("exiled rabbit boss visual feature: " + visual_feature)
		rabbit_script_file.close()
	if not ResourceLoader.exists("res://scenes/exiled_rabbit.tscn"):
		failures.append("exiled rabbit boss scene resource")

	# Each boss must retain a distinct attack vocabulary; this guards against accidental copy/paste homogenization.
	var boss_pattern_requirements := {
		"res://scripts/forest_sergeant.gd": ["brace", "bash", "func get_boss_health_data()"],
		"res://scripts/forest_captain.gd": ["windup", "charge", "attack_has_hit", "func get_boss_health_data()"],
		"res://scripts/mountain_lieutenant.gd": ["leap_windup", "impact", "func get_boss_health_data()"],
		"res://scripts/manor_commander.gd": ["signal", "sweep", "retreat", "func get_boss_health_data()"],
		"res://scripts/swamp_general.gd": ["spore_windup", "spore_burst", "rush_windup", "func get_boss_health_data()"],
		"res://scripts/skunk_warlord.gd": ["combo_windup", "slam_windup", "slam", "func get_boss_health_data()"],
		"res://scripts/exiled_rabbit.gd": ["phase = 2", "sigil_windup", "shadow_dash", "func get_boss_health_data()"]
	}
	for boss_path in boss_pattern_requirements:
		var boss_file := FileAccess.open(boss_path, FileAccess.READ)
		if boss_file == null:
			failures.append("boss pattern script: " + boss_path)
			continue
		var boss_source := boss_file.get_as_text()
		for pattern_token in boss_pattern_requirements[boss_path]:
			if not boss_source.contains(pattern_token):
				failures.append("boss pattern missing " + pattern_token + " in " + boss_path)
		boss_file.close()

	var player_input_file := FileAccess.open("res://scripts/player.gd", FileAccess.READ)
	if player_input_file == null:
		failures.append("player input script")
	else:
		var player_input_source := player_input_file.get_as_text()
		for binding in [
			"func _register_gamepad_actions()",
			"JOY_AXIS_LEFT_X",
			"JOY_BUTTON_A",
			"JOY_BUTTON_X",
			"JOY_BUTTON_RIGHT_SHOULDER",
			"match visual_state:",
			"target_rotation += 0.16 * facing",
			"target_x = -sin(visual_time",
			"target_x = -3.0 * facing",
			"target_x = 1.0 * facing"
		]:
			if not player_input_source.contains(binding):
				failures.append("player visual/input feature: " + binding)
		player_input_file.close()

	# Huskar's blacksmith offer must use existing currency and weapon catalog APIs.
	var blacksmith_file := FileAccess.open("res://scripts/village_npc.gd", FileAccess.READ)
	if blacksmith_file == null:
		failures.append("village blacksmith script")
	else:
		var blacksmith_source := blacksmith_file.get_as_text()
		for shop_feature in [
			'@export_enum("none", "blacksmith", "merchant") var service_id',
			'const VILLAGE_BLADE_PRICE := 85',
			'GameState.spend_coins(VILLAGE_BLADE_PRICE)',
			'GameState.add_weapon("village_blade")',
			'GameState.equip_weapon("village_blade")',
			'const RANGER_VEST_PRICE := 120',
			'GameState.add_armor("ranger_vest")',
			'GameState.equip_armor("ranger_vest")'
		]:
			if not blacksmith_source.contains(shop_feature):
				failures.append("blacksmith feature: " + shop_feature)
		blacksmith_file.close()
	var bolota_scene_file := FileAccess.open("res://scenes/bolota.tscn", FileAccess.READ)
	if bolota_scene_file == null:
		failures.append("Bolota merchant scene")
	else:
		var bolota_source := bolota_scene_file.get_as_text()
		if not bolota_source.contains('service_id = "merchant"'):
			failures.append("Bolota merchant role assignment")
		bolota_scene_file.close()
	var huskar_scene_file := FileAccess.open("res://scenes/huskar.tscn", FileAccess.READ)
	if huskar_scene_file == null:
		failures.append("Huskar blacksmith scene")
	else:
		var huskar_source := huskar_scene_file.get_as_text()
		if not huskar_source.contains('service_id = "blacksmith"'):
			failures.append("Huskar blacksmith role assignment")
		huskar_scene_file.close()

	# Village residents must preserve their authored sprite scale during idle animation
	# and expose the same proximity interaction affordance, including Meg.
	for resident_path in ["res://scripts/village_npc.gd", "res://scripts/meg_advisor.gd"]:
		var resident_file := FileAccess.open(resident_path, FileAccess.READ)
		if resident_file == null:
			failures.append("village resident interaction script: " + resident_path)
			continue
		var resident_source := resident_file.get_as_text()
		for resident_feature in [
			"base_sprite_scale = character_sprite.scale",
			"character_sprite.scale = base_sprite_scale * Vector2(1.0 / breath, breath)",
			"func _create_interaction_hint()",
			"E  •  CONVERSAR",
			"interaction_hint.visible = true",
			"interaction_hint.visible = false"
		]:
			if not resident_source.contains(resident_feature):
				failures.append("resident interaction feature " + resident_feature + " in " + resident_path)
		resident_file.close()

	var gagongo_source_file := FileAccess.open("res://scripts/gagongo_arena.gd", FileAccess.READ)
	if gagongo_source_file == null:
		failures.append("Gagongo survival arena script")
	else:
		var gagongo_source := gagongo_source_file.get_as_text()
		for arena_feature in [
			"RECORDE %d",
			"GameState.record_gagongo_wave(wave)",
			"timer.time_left",
			"MARCO %d! Bônus recebido."
		]:
			if not gagongo_source.contains(arena_feature):
				failures.append("Gagongo arena feature: " + arena_feature)
		gagongo_source_file.close()

	var boss_hud_file := FileAccess.open("res://scripts/hud.gd", FileAccess.READ)
	if boss_hud_file == null:
		failures.append("boss HUD script")
	else:
		var boss_hud_source := boss_hud_file.get_as_text()
		for boss_hud_feature in [
			"func _build_boss_panel()",
			"func _update_boss_panel()",
			"get_nodes_in_group(\"boss\")",
			"boss_health_bar.value",
			"boss_health_displayed = move_toward",
			"COELHO EXILADO"
		]:
			if not boss_hud_source.contains(boss_hud_feature):
				failures.append("boss HUD feature: " + boss_hud_feature)
		boss_hud_file.close()

	var hud_source_file := FileAccess.open("res://scripts/hud.gd", FileAccess.READ)
	if hud_source_file == null:
		failures.append("HUD pause menu script")
	else:
		var hud_source := hud_source_file.get_as_text()
		for pause_feature in [
			"func _build_pause_panel()",
			"pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS",
			"func _return_to_checkpoint()",
			"KEY_ESCAPE"
		]:
			if not hud_source.contains(pause_feature):
				failures.append("pause menu feature: " + pause_feature)
		hud_source_file.close()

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
		var scout_node := forest_root.get_node_or_null("SkunkScout")
		var guard_node := forest_root.get_node_or_null("SkunkHunter")
		var bruiser_node := forest_root.get_node_or_null("SkunkAmbusher")
		if scout_node == null or scout_node.archetype != 1:
			failures.append("forest scout role assignment")
		if guard_node == null or guard_node.archetype != 2:
			failures.append("forest armored guard role assignment")
		if bruiser_node == null or bruiser_node.archetype != 0:
			failures.append("forest bruiser role assignment")
		if not ResourceLoader.exists("res://assets/skunk_guard.svg"):
			failures.append("armored guard sprite resource")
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
	state.quests = {"forest_patrol": {"state": "active", "progress": 2}}
	if not state.get_map_status_text().contains("2/3"):
		failures.append("map mission progress display")
	if state.get_map_status_text().contains("Floresta Gagongo") or state.get_map_status_text().contains("GAGONGO • recorde"):
		failures.append("secret Gagongo map visibility before discovery")
	state.visited_regions["GagongoForest"] = true
	if not state.get_map_status_text().contains("Floresta Gagongo") or not state.get_map_status_text().contains("GAGONGO • recorde"):
		failures.append("Gagongo map visibility after discovery")

	var regions := state._validated_region_flags({"World": true, "GagongoForest": "false", "UnknownRegion": true})
	if not regions.has("World") or regions.has("GagongoForest") or regions.has("UnknownRegion"):
		failures.append("region allowlist")
	state.discovered_secrets = {}
	if not state._validated_secrets({"village_root_cache": "true", "mountain_sky_cache": true, "manor_mirror_cache": true, "manor_archive_cache": true, "unknown_cache": true}).has("village_root_cache") or not state._validated_secrets({"mountain_sky_cache": true}).has("mountain_sky_cache") or not state._validated_secrets({"manor_mirror_cache": true}).has("manor_mirror_cache") or not state._validated_secrets({"manor_archive_cache": true}).has("manor_archive_cache"):
		failures.append("secret discovery save validation")
	if state._validated_secrets({"unknown_cache": true}).has("unknown_cache"):
		failures.append("unknown secret rejection")
	if state._validated_secrets({"mountain_sky_cache": "false"}).has("mountain_sky_cache"):
		failures.append("mountain secret false flag rejection")
	state.visited_regions = {"World": true, "DarkForest": true}
	state.defeated_bosses = ["sergeant_gamba", "captain_gamba"]
	state.discovered_secrets = {}
	if state.get_visited_region_count() != 2 or state.get_discovered_secret_count() != 0:
		failures.append("exploration journal initial counters")
	var initial_map_status := state.get_map_status_text()
	if not initial_map_status.contains("Regiões: 2/8") or not initial_map_status.contains("Chefes: 2/7") or initial_map_status.contains("Segredos descobertos"):
		failures.append("exploration journal map progress before secret")
	state.discovered_secrets["village_root_cache"] = true
	if state.get_discovered_secret_count() != 1 or not state.get_map_status_text().contains("Segredos descobertos: 1"):
		failures.append("exploration journal discovered secret counter")
	state.coins = 0
	state.experience = 0
	if not state.discover_secret("village_root_cache", 45, 55):
		failures.append("village secret first discovery")
	if state.coins != 45 or state.experience != 55 or not state.has_discovered_secret("village_root_cache"):
		failures.append("village secret reward")
	if state.discover_secret("village_root_cache", 45, 55) or state.coins != 45:
		failures.append("village secret cannot be farmed")
	if not state.discover_secret("mountain_sky_cache", 95, 110):
		failures.append("mountain sky cache first discovery")
	if state.coins != 140 or state.experience != 165 or not state.has_discovered_secret("mountain_sky_cache"):
		failures.append("mountain sky cache reward and persistence")
	if state.discover_secret("mountain_sky_cache", 95, 110) or state.coins != 140:
		failures.append("mountain sky cache cannot be farmed")
	if not state.discover_secret("manor_mirror_cache", 130, 150):
		failures.append("manor mirror cache first discovery")
	if state.coins != 270 or state.experience != 315 or not state.has_discovered_secret("manor_mirror_cache"):
		failures.append("manor mirror cache reward and persistence")
	if state.discover_secret("manor_mirror_cache", 130, 150) or state.coins != 270:
		failures.append("manor mirror cache cannot be farmed")
	if not state.discover_secret("manor_archive_cache", 180, 220):
		failures.append("manor archive cache first discovery")
	if state.coins != 450 or state.experience != 535 or not state.has_discovered_secret("manor_archive_cache"):
		failures.append("manor archive cache reward and persistence")
	if state.discover_secret("manor_archive_cache", 180, 220) or state.coins != 450:
		failures.append("manor archive cache cannot be farmed")
	var blocked_secret_state = GameStateScript.new()
	blocked_secret_state.save_blocked = true
	blocked_secret_state.coins = 12
	blocked_secret_state.experience = 8
	if blocked_secret_state.discover_secret("village_root_cache", 45, 55):
		failures.append("secret reward must fail when persistence is blocked")
	if blocked_secret_state.coins != 12 or blocked_secret_state.experience != 8 or blocked_secret_state.has_discovered_secret("village_root_cache"):
		failures.append("failed secret save must roll back rewards and discovery")
	blocked_secret_state.free()

	var weapons := state._validated_ids(["fake_weapon", "rusted_sword", "rusted_sword"], state.weapon_data, "rusted_sword")
	if weapons.size() != 1 or weapons[0] != "rusted_sword":
		failures.append("owned equipment filtering")
	state.owned_weapons.assign(["rusted_sword", "village_blade"])
	state.equipped_weapon = "Lâmina da Vila"
	state.coins = 300
	state.weapon_upgrade_levels = {}
	if state.get_weapon_upgrade_cost("village_blade") != 60 or not state.temper_equipped_weapon():
		failures.append("first weapon temper transaction")
	if state.get_weapon_upgrade_level("village_blade") != 1 or state.get_equipped_weapon_damage() != 25 or state.coins != 240:
		failures.append("weapon temper damage and currency")
	if state.get_weapon_upgrade_cost("village_blade") != 105:
		failures.append("weapon temper escalating cost")
	state.weapon_upgrade_levels = state._validated_weapon_upgrades({"village_blade": 99, "fake_weapon": 3, "rusted_sword": -2})
	if state.weapon_upgrade_levels.get("village_blade", 0) != 3 or state.weapon_upgrade_levels.has("fake_weapon") or state.weapon_upgrade_levels.has("rusted_sword"):
		failures.append("weapon temper save-data validation")

	var protected_state = GameStateScript.new()
	protected_state.save_blocked = true
	if protected_state.save_game():
		failures.append("unsupported save overwrite protection")
	protected_state.free()

	state.current_health = 124
	state.current_mp = 58
	state._normalize_loaded_resources()
	if state.current_health != 100 or state.current_mp != 40:
		failures.append("equipment resource maximum normalization")

	# Workshop doors require deliberate interaction and show a contextual prompt.
	var door_script_file := FileAccess.open("res://scripts/interior_door.gd", FileAccess.READ)
	if door_script_file == null:
		failures.append("interactive interior door script")
	else:
		var door_source := door_script_file.get_as_text()
		for door_feature in ["func _create_interaction_hint()", "E  •  ENTRAR", "Input.is_action_just_pressed(\"interact\")", "func _on_body_entered(body: Node2D)", "func _on_body_exited(body: Node2D)"]:
			if not door_source.contains(door_feature):
				failures.append("interactive door feature: " + door_feature)
		door_script_file.close()
	var village_architecture_file := FileAccess.open("res://scripts/region_architecture.gd", FileAccess.READ)
	if village_architecture_file == null:
		failures.append("workshop facade renderer")
	else:
		var village_architecture_source := village_architecture_file.get_as_text()
		for facade_feature in ["func _draw_workshop_entry()", "Vector2(900.0, 274.0)", '"HUSKAR"']:
			if not village_architecture_source.contains(facade_feature):
				failures.append("workshop facade feature: " + facade_feature)
		village_architecture_file.close()

	# Forge restoration must charge only when health is missing and cap healing at the effective maximum.
	var village_scene := load("res://scenes/world.tscn") as PackedScene
	if village_scene == null:
		failures.append("village secret cache scene")
	else:
		var village_root := village_scene.instantiate()
		if village_root.get_node_or_null("VillageRootCache") == null:
			failures.append("village root cache placement")
		village_root.free()
	var secret_cache_file := FileAccess.open("res://scripts/secret_cache.gd", FileAccess.READ)
	var cache_script_source := ""
	if secret_cache_file != null:
		cache_script_source = secret_cache_file.get_as_text()
		if not cache_script_source.contains("@export var required_ability") or not cache_script_source.contains("GameState.discover_secret(secret_id, coin_reward, experience_reward)"):
			failures.append("secret cache configurable persistent reward")
		secret_cache_file.close()
	secret_cache_file = FileAccess.open("res://scripts/secret_cache.gd", FileAccess.READ)
	if secret_cache_file == null:
		failures.append("village secret cache script")
	else:
		var secret_cache_source := secret_cache_file.get_as_text()
		for secret_feature in ["village_root_cache", "manor_mirror_cache", "A cold glass shard marks this cache", "GameState.has_ability", "GameState.discover_secret", "GameState.ability_unlocked.connect", "_refresh_hint()", "INVESTIGAR"]:
			if not secret_cache_source.contains(secret_feature):
				failures.append("village secret cache feature: " + secret_feature)
		secret_cache_file.close()
	var forge_service_file := FileAccess.open("res://scripts/forge_service.gd", FileAccess.READ)
	if forge_service_file == null:
		failures.append("forge service script resource")
	else:
		var forge_source := forge_service_file.get_as_text()
		for forge_feature in ["const SERVICE_COST := 30", "const HEAL_AMOUNT := 35", "GameState.spend_coins(SERVICE_COST)", "GameState.heal(restored)", "GameState.temper_equipped_weapon()", "get_weapon_upgrade_cost", "E  •  FORJA"]:
			if not forge_source.contains(forge_feature):
				failures.append("forge service feature: " + forge_feature)
		forge_service_file.close()

	# Workshop scene, functional blacksmith and safe return portal integration.
	var workshop_scene := load("res://scenes/blacksmith_interior.tscn") as PackedScene
	if workshop_scene == null:
		failures.append("blacksmith interior scene resource")
	else:
		var workshop_root := workshop_scene.instantiate()
		if workshop_root.find_child("Player", true, false) == null or workshop_root.find_child("HUD", true, false) == null:
			failures.append("blacksmith interior player/HUD integration")
		var return_door := workshop_root.get_node_or_null("ReturnDoor")
		if return_door == null or return_door.target_scene != "res://scenes/world.tscn":
			failures.append("blacksmith interior return portal target")
		var workshop_huskar := workshop_root.get_node_or_null("Huskar")
		if workshop_huskar == null or workshop_huskar.service_id != "blacksmith":
			failures.append("blacksmith interior has functional Huskar service")
		workshop_root.free()
	var interior_door_file := FileAccess.open("res://scripts/interior_door.gd", FileAccess.READ)
	if interior_door_file == null:
		failures.append("interior door script resource")
	else:
		if not interior_door_file.get_as_text().contains("set_transition_spawn(arrival_position)"):
			failures.append("interior portal preserves destination spawn")
		interior_door_file.close()

	# The manor's secret gallery uses the same regional platform skin without replacing collision.
	var manor_platform_scene := load("res://scenes/manor.tscn") as PackedScene
	if manor_platform_scene == null:
		failures.append("manor secret gallery scene resource")
	else:
		var manor_platform_root := manor_platform_scene.instantiate()
		var manor_cache := manor_platform_root.get_node_or_null("ManorMirrorCache") as Area2D
		if manor_cache == null or manor_cache.secret_id != "manor_mirror_cache" or manor_cache.required_ability != "double_jump" or manor_cache.coin_reward != 130 or manor_cache.experience_reward != 150:
			failures.append("manor mirror cache scene, ability gate and reward")
		if manor_cache != null and manor_cache.position != Vector2(1045, 190):
			failures.append("manor mirror cache placement beside gallery seal and cracked mirror")
		var manor_gallery_xp := manor_platform_root.get_node_or_null("GalleryExperience")
		if manor_cache != null and manor_gallery_xp != null and manor_cache.position.distance_to(manor_gallery_xp.position) < 48.0:
			failures.append("manor mirror cache must not overlap gallery experience pickup")
		var manor_cache_shape := manor_cache.get_node_or_null("CollisionShape2D") as CollisionShape2D if manor_cache != null else null
		if manor_cache_shape == null or not (manor_cache_shape.shape is CircleShape2D):
			failures.append("manor mirror cache interaction shape")
		var manor_ledge := manor_platform_root.get_node_or_null("SecretGalleryLedge") as StaticBody2D
		var manor_surface := manor_ledge.get_node_or_null("PlatformSurfaceArt") if manor_ledge != null else null
		var manor_collision := manor_ledge.get_node_or_null("CollisionShape2D") as CollisionShape2D if manor_ledge != null else null
		if manor_surface == null or manor_surface.region_kind != "manor" or manor_surface.surface_width != 360.0:
			failures.append("manor gallery regional platform surface")
		if manor_collision == null or not (manor_collision.shape is RectangleShape2D):
			failures.append("manor gallery collision preserved")
		var manor_stone := manor_ledge.get_node_or_null("LedgeStone") as Polygon2D if manor_ledge != null else null
		var manor_trim := manor_ledge.get_node_or_null("LedgeTrim") as Polygon2D if manor_ledge != null else null
		if manor_stone == null or manor_stone.visible or manor_trim == null or manor_trim.z_index <= 0:
			failures.append("manor gallery legacy art layering")
		manor_platform_root.free()

	var manor_archive_art_file := FileAccess.open("res://scripts/manor.gd", FileAccess.READ)
	if manor_archive_art_file == null:
		failures.append("manor sealed archive visual resource")
	else:
		var manor_archive_art_source := manor_archive_art_file.get_as_text()
		for archive_art_feature in ["func _draw_sealed_archive_entrance()", "_draw_sealed_archive_entrance()", "has_ability(\"manor_seal\")", "has_defeated_boss(\"commander_gamba\")", "Vector2(1395, 244)"]:
			if not manor_archive_art_source.contains(archive_art_feature):
				failures.append("manor sealed archive visual feature: " + archive_art_feature)
		manor_archive_art_file.close()
	# The sealed archive is a post-commander optional room with a persistent one-time reward.
	var archive_door_file := FileAccess.open("res://scripts/manor_archive_door.gd", FileAccess.READ)
	if archive_door_file == null:
		failures.append("manor archive door script resource")
	else:
		var archive_door_source := archive_door_file.get_as_text()
		for archive_door_feature in ["has_defeated_boss(\"commander_gamba\")", "has_ability(\"manor_seal\")", "Input.is_action_just_pressed(\"interact\")", "manor_archive.tscn"]:
			if not archive_door_source.contains(archive_door_feature):
				failures.append("manor archive door progression: " + archive_door_feature)
		archive_door_file.close()
	var archive_scene := load("res://scenes/manor_archive.tscn") as PackedScene
	if archive_scene == null:
		failures.append("manor archive scene resource")
	else:
		var archive_root := archive_scene.instantiate()
		var archive_player := archive_root.get_node_or_null("Player")
		var archive_return := archive_root.get_node_or_null("ReturnDoor")
		var archive_cache := archive_root.get_node_or_null("ArchiveCache") as Area2D
		if archive_player == null or archive_return == null or str(archive_return.get("target_scene")) != "res://scenes/manor.tscn":
			failures.append("manor archive player and return route")
		if archive_cache == null or str(archive_cache.get("secret_id")) != "manor_archive_cache" or str(archive_cache.get("required_ability")) != "manor_seal" or int(archive_cache.get("coin_reward")) != 180 or int(archive_cache.get("experience_reward")) != 220:
			failures.append("manor archive cache progression and reward")
		archive_root.free()
	var manor_archive_door_scene := load("res://scenes/manor.tscn") as PackedScene
	if manor_archive_door_scene == null:
		failures.append("manor archive entrance scene")
	else:
		var manor_archive_root := manor_archive_door_scene.instantiate()
		var sealed_archive_door := manor_archive_root.get_node_or_null("SealedArchiveDoor")
		if sealed_archive_door == null:
			failures.append("manor sealed archive entrance integration")
		manor_archive_root.free()

	# The mountain secret route now has a readable two-step ascent before the double-jump seal.
	var mountain_route_scene := load("res://scenes/mountains.tscn") as PackedScene
	if mountain_route_scene == null:
		failures.append("mountain vertical route scene resource")
	else:
		var mountain_route_root := mountain_route_scene.instantiate()
		for route_node in ["MountainAscentShelf", "MountainRidgeStep", "MountainSecretLedge", "DoubleJumpSeal", "MountainSkyShelf", "MountainSkyCache"]:
			if mountain_route_root.get_node_or_null(route_node) == null:
				failures.append("mountain vertical route node: " + route_node)
		var ascent_shelf := mountain_route_root.get_node_or_null("MountainAscentShelf") as StaticBody2D
		var ridge_step := mountain_route_root.get_node_or_null("MountainRidgeStep") as StaticBody2D
		var secret_ledge := mountain_route_root.get_node_or_null("MountainSecretLedge") as StaticBody2D
		var sky_shelf := mountain_route_root.get_node_or_null("MountainSkyShelf") as StaticBody2D
		if ascent_shelf != null and (ascent_shelf.position != Vector2(1000, 276) or ascent_shelf.get_node_or_null("CollisionShape2D") == null):
			failures.append("mountain ascent shelf placement/collision")
		if ridge_step != null and (ridge_step.position != Vector2(1140, 246) or ridge_step.get_node_or_null("CollisionShape2D") == null):
			failures.append("mountain ridge step placement/collision")
		if secret_ledge != null and secret_ledge.get_node_or_null("CollisionShape2D") == null:
			failures.append("mountain secret ledge collision")
		for art_node in ["ShelfMineralSeam", "RidgeQuartzSeam", "LedgeStrata", "SkyShelfSupportRock", "SkyShelfSupportFacet", "SkyShelfSupportSeam"]:
			if mountain_route_root.find_child(art_node, true, false) == null:
				failures.append("mountain ledge natural rock detailing: " + art_node)
		for platform in [ascent_shelf, ridge_step, secret_ledge, sky_shelf]:
			if platform == null:
				continue
			var platform_shape := platform.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if platform_shape == null or not platform_shape.one_way_collision or platform_shape.one_way_collision_margin < 5.0:
				failures.append("mountain platform one-way collision: " + platform.name)
		# Validate platform spacing against Tobi's actual body width and jump reach.
		var player_scene_for_route := load("res://scenes/player.tscn") as PackedScene
		var player_half_width := 9.0
		if player_scene_for_route != null:
			var player_route_root := player_scene_for_route.instantiate()
			var player_collision := player_route_root.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if player_collision != null and player_collision.shape is RectangleShape2D:
				player_half_width = (player_collision.shape as RectangleShape2D).size.x * 0.5
			player_route_root.free()
		var platform_chain: Array[StaticBody2D] = [ascent_shelf, ridge_step, secret_ledge, sky_shelf]
		var platform_chain_complete := true
		for platform_candidate in platform_chain:
			if platform_candidate == null:
				platform_chain_complete = false
		if platform_chain_complete:
			for chain_index in range(platform_chain.size() - 1):
				var current_platform := platform_chain[chain_index]
				var next_platform := platform_chain[chain_index + 1]
				var current_shape := current_platform.get_node_or_null("CollisionShape2D") as CollisionShape2D
				var next_shape := next_platform.get_node_or_null("CollisionShape2D") as CollisionShape2D
				if current_shape == null or next_shape == null or not (current_shape.shape is RectangleShape2D) or not (next_shape.shape is RectangleShape2D):
					failures.append("mountain platform chain requires rectangle collision shapes")
					continue
				var current_rect := current_shape.shape as RectangleShape2D
				var next_rect := next_shape.shape as RectangleShape2D
				var current_right := current_platform.position.x + current_rect.size.x * 0.5
				var next_left := next_platform.position.x - next_rect.size.x * 0.5
				if next_left - current_right > player_half_width:
					failures.append("mountain platform chain has an excessive horizontal gap")
				var current_top := current_platform.position.y - current_rect.size.y * 0.5
				var next_top := next_platform.position.y - next_rect.size.y * 0.5
				var rise := current_top - next_top
				var single_jump_height := 330.0 * 330.0 / (2.0 * 900.0)
				var double_jump_height := single_jump_height + (330.0 * 0.88) * (330.0 * 0.88) / (2.0 * 900.0)
				if rise > double_jump_height:
					failures.append("mountain platform rise exceeds double-jump envelope")
				if chain_index < 2 and rise > single_jump_height:
					failures.append("mountain early ascent requires double jump before relic")
		# Elevated platforms use the shared biome atlas while retaining separate collision shapes.
		var platform_atlas_path := "res://assets/tiles/region_platform_atlas.svg"
		var platform_renderer_path := "res://scripts/platform_surface_art.gd"
		if not FileAccess.file_exists(platform_atlas_path):
			failures.append("regional elevated platform atlas resource")
		var platform_renderer_file := FileAccess.open(platform_renderer_path, FileAccess.READ)
		if platform_renderer_file == null:
			failures.append("regional elevated platform renderer resource")
		else:
			var platform_renderer_source := platform_renderer_file.get_as_text()
			for renderer_feature in ["const ATLAS := preload(\"res://assets/tiles/region_platform_atlas.svg\")", "TEXTURE_FILTER_NEAREST", "draw_texture_rect_region", "surface_width", "_draw_edge_caps", "_draw_underside_shadow", "_edge_palette"]:
				if not platform_renderer_source.contains(renderer_feature):
					failures.append("regional elevated platform renderer feature: " + renderer_feature)
			platform_renderer_file.close()
		var expected_platform_widths := {"MountainAscentShelf": 180.0, "MountainRidgeStep": 112.0, "MountainSecretLedge": 300.0, "MountainSkyShelf": 104.0}
		for platform_name in expected_platform_widths:
			var platform_node := mountain_route_root.get_node_or_null(platform_name)
			var surface_art := platform_node.get_node_or_null("PlatformSurfaceArt") if platform_node != null else null
			if surface_art == null or surface_art.region_kind != "mountains" or surface_art.surface_width != expected_platform_widths[platform_name]:
				failures.append("mountain platform atlas integration: " + platform_name)
			var platform_collision := platform_node.get_node_or_null("CollisionShape2D") as CollisionShape2D if platform_node != null else null
			if platform_collision == null:
				failures.append("mountain platform collision preserved: " + platform_name)
		var platform_scene_file := FileAccess.open("res://scenes/mountains.tscn", FileAccess.READ)
		if platform_scene_file != null:
			var platform_scene_source := platform_scene_file.get_as_text()
			if not platform_scene_source.contains('ExtResource("16_platform_surface")'):
				failures.append("mountain scene elevated platform renderer resource")
			platform_scene_file.close()
		var double_jump_seal := mountain_route_root.get_node_or_null("DoubleJumpSeal")
		if double_jump_seal == null or double_jump_seal.required_ability != "double_jump":
			failures.append("mountain upper route double-jump lock")
		elif double_jump_seal.position != Vector2(1180, 220):
			failures.append("mountain double-jump seal rests on ledge surface")
		var sky_cache := mountain_route_root.get_node_or_null("MountainSkyCache")
		if sky_shelf == null or sky_shelf.position != Vector2(1535, 160) or sky_shelf.get_node_or_null("CollisionShape2D") == null:
			failures.append("mountain double-jump sky shelf geometry")
		if sky_shelf != null:
			var support_rock := sky_shelf.get_node_or_null("SkyShelfSupportRock") as Polygon2D
			if support_rock == null or support_rock.z_index >= 0 or support_rock.polygon.size() < 8:
				failures.append("mountain sky shelf integrated rock support")
			elif support_rock.polygon[0].x > -54.0 or support_rock.polygon[6].y < 80.0:
				failures.append("mountain sky shelf support reaches lower cliff edge")
		if sky_cache == null or sky_cache.secret_id != "mountain_sky_cache" or sky_cache.required_ability != "double_jump" or sky_cache.coin_reward != 95 or sky_cache.experience_reward != 110 or sky_cache.get_node_or_null("CollisionShape2D") == null:
			failures.append("mountain sky cache gated persistent reward")
		var gate_scene := load("res://scenes/ability_gate.tscn") as PackedScene
		if gate_scene == null:
			failures.append("ability gate scene resource")
		else:
			var gate_root := gate_scene.instantiate()
			var gate_shape := gate_root.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if gate_shape == null or gate_shape.position != Vector2(0, -18):
				failures.append("ability gate collision alignment")
			gate_root.free()
		mountain_route_root.free()

	# Manor stair silhouette is regional decoration only; it must not create invisible traversal geometry.
	var stair_script_file := FileAccess.open("res://scripts/architectural_stair_art.gd", FileAccess.READ)
	if stair_script_file == null:
		failures.append("architectural stair renderer resource")
	else:
		var stair_source := stair_script_file.get_as_text()
		for stair_feature in ["@export_enum(", "var stair_width", "var stair_rise", "var step_count", "func _draw()", "func _palette()", "TEXTURE_FILTER_NEAREST", "Decorative architectural stair silhouette"]:
			if not stair_source.contains(stair_feature):
				failures.append("architectural stair renderer feature: " + stair_feature)
		stair_script_file.close()
	var manor_scene := load("res://scenes/manor.tscn") as PackedScene
	if manor_scene == null:
		failures.append("manor scene load for stair integration")
	else:
		var manor_root := manor_scene.instantiate()
		var stair_node := manor_root.get_node_or_null("ArchitecturalStair")
		if stair_node == null or stair_node.region_kind != "manor" or stair_node.stair_width != 176.0 or stair_node.stair_rise != 88.0 or stair_node.step_count != 8:
			failures.append("manor regional stair silhouette integration")
		if stair_node != null and stair_node.get_child_count() > 0:
			failures.append("architectural stair renderer remains collision-free decoration")
		manor_root.free()


	var manor_lighting_file := FileAccess.open("res://scripts/region_lighting.gd", FileAccess.READ)
	if manor_lighting_file == null:
		failures.append("manor arch lighting resource")
	else:
		var manor_lighting_source := manor_lighting_file.get_as_text()
		for arch_light_anchor in ["Vector2(826.0, 174.0)", "Vector2(974.0, 174.0)"]:
			if not manor_lighting_source.contains(arch_light_anchor):
				failures.append("manor gallery arch light anchor: " + arch_light_anchor)
		manor_lighting_file.close()

	# Regional gothic arch frames the manor's secret gallery without adding collision.
	var arch_script_file := FileAccess.open("res://scripts/architectural_arch_art.gd", FileAccess.READ)
	if arch_script_file == null:
		failures.append("architectural arch renderer resource")
	else:
		var arch_source := arch_script_file.get_as_text()
		for arch_feature in ["@export_enum(", "var opening_width", "var opening_height", "func _draw()", "func _palette()", "draw_polyline", "TEXTURE_FILTER_NEAREST", "no collision is created"]:
			if not arch_source.contains(arch_feature):
				failures.append("architectural arch renderer feature: " + arch_feature)
		arch_script_file.close()
	if manor_scene != null:
		var arch_root := manor_scene.instantiate()
		var arch_node := arch_root.get_node_or_null("SecretGalleryArch")
		if arch_node == null or arch_node.region_kind != "manor" or arch_node.opening_width != 144.0 or arch_node.opening_height != 112.0:
			failures.append("manor secret gallery arch integration")
		if arch_node != null and arch_node.get_child_count() > 0:
			failures.append("architectural arch renderer remains collision-free decoration")
		arch_root.free()


	# Manor candle flames and local halos must animate with the room ambience.
	var manor_visual_file := FileAccess.open("res://scripts/manor.gd", FileAccess.READ)
	if manor_visual_file == null:
		failures.append("manor atmospheric lighting source")
	else:
		var manor_visual_source := manor_visual_file.get_as_text()
		for candle_feature in ["func _draw_chandelier(", "func _draw_wall_sconces(", "var flicker :=", "draw_circle(Vector2(x + dx, y + 47)", "draw_circle(Vector2(index, 57)"]:
			if not manor_visual_source.contains(candle_feature):
				failures.append("manor animated candlelight feature: " + candle_feature)
		manor_visual_file.close()

	# Environmental storytelling props in the manor must remain part of the room renderer.
	var manor_story_source_file := FileAccess.open("res://scripts/manor.gd", FileAccess.READ)
	if manor_story_source_file == null:
		failures.append("manor environmental storytelling source")
	else:
		var manor_story_source := manor_story_source_file.get_as_text()
		for story_feature in ["func _draw_abandoned_portraits()", "func _draw_scattered_tomes()", "func _draw_cracked_mirror()", "Vector2(560.0, 62.0)", "Vector2(1360.0, 70.0)", "Rect2(1080, 58, 34, 104)", "Vector2(1260.0, 286.0)", "_draw_abandoned_portraits()", "_draw_scattered_tomes()", "_draw_cracked_mirror()"]:
			if not manor_story_source.contains(story_feature):
				failures.append("manor environmental storytelling feature: " + story_feature)
		if manor_story_source.contains("draw_ellipse("):
			failures.append("manor uses unsupported ellipse drawing API")
		manor_story_source_file.close()

	# Manor mid-ground wall bays add depth while remaining decorative and collision-free.
	var depth_script_file := FileAccess.open("res://scripts/architectural_depth_art.gd", FileAccess.READ)
	if depth_script_file == null:
		failures.append("architectural depth renderer resource")
	else:
		var depth_source := depth_script_file.get_as_text()
		for depth_feature in ["var bay_count", "func _draw()", "func _draw_backing_masonry(", "Low-contrast stonework fills the gaps", "func _draw_pier_joints(", "broken cornice", "Projecting piers", "func _palette()", "z_index = -7", "window_width", "window_height", "TEXTURE_FILTER_NEAREST"]:
			if not depth_source.contains(depth_feature):
				failures.append("architectural depth renderer feature: " + depth_feature)
		depth_script_file.close()
	if manor_scene != null:
		var depth_root := manor_scene.instantiate()
		var depth_node := depth_root.get_node_or_null("ArchitecturalDepth")
		if depth_node == null or depth_node.region_kind != "manor" or depth_node.bay_count != 4 or depth_node.z_index != -7:
			failures.append("manor architectural depth layer integration")
		if depth_node != null and depth_node.get_child_count() > 0:
			failures.append("architectural depth renderer remains collision-free decoration")
		depth_root.free()

	if failures.size() > 0:
		for failure in failures:
			push_error("GameState validation failed: " + failure)
		quit(1)
		return

	print("GameState validation passed: saves, checkpoints, campaign scenes, transitions, abilities, quests and equipment.")
	quit(0)
