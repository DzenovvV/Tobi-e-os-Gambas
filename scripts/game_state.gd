extends Node

signal stats_changed
signal inventory_changed
signal ability_unlocked(ability_id: String)
signal quest_changed(quest_id: String)

var quests: Dictionary = {}
var defeated_bosses: Array[String] = []
var visited_regions: Dictionary = {}
var discovered_secrets: Dictionary = {}
var game_completed := false
var save_blocked := false
var best_gagongo_wave := 0
var pending_transition_spawn := Vector2(-1.0, -1.0)
var checkpoint_scene_path := "res://scenes/world.tscn"
var checkpoint_position := Vector2(120.0, 260.0)

var level := 1
var experience := 0
var experience_to_next := 100
var coins := 0
var max_health := 100
var current_health := 100
var strength := 10
var defense := 0
var equipped_weapon := "Espada enferrujada"
var inventory: Array[String] = ["Espada enferrujada"]
var owned_weapons: Array[String] = ["rusted_sword"]
var current_mp := 40
var max_mp := 40
var equipped_armor := "Túnica de viajante"
var owned_armor: Array[String] = ["traveler_tunic"]
var equipped_gloves := "Luvas de Aprendiz"
var owned_gloves: Array[String] = ["apprentice_gloves"]
var equipped_boots := "Botas de Caminhante"
var owned_boots: Array[String] = ["walker_boots"]
var equipped_shield := "Broquel da Vila"
var owned_shields: Array[String] = ["village_buckler"]
var gloves_data := {
	"apprentice_gloves": {"name": "Luvas de Aprendiz", "strength": 0, "attack_speed": 0.0},
	"ranger_gloves": {"name": "Luvas do Patrulheiro", "strength": 2, "attack_speed": 0.04},
	"duelist_gauntlets": {"name": "Manoplas do Duelista", "strength": 4, "attack_speed": 0.08},
	"stone_grips": {"name": "Punhos de Pedra", "strength": 6, "attack_speed": -0.05}
}
var boots_data := {
	"walker_boots": {"name": "Botas de Caminhante", "defense": 0, "speed": 1.0, "jump": 1.0},
	"ranger_boots": {"name": "Botas do Patrulheiro", "defense": 1, "speed": 1.08, "jump": 1.04},
	"swift_boots": {"name": "Botas Ligeiras", "defense": 0, "speed": 1.15, "jump": 1.0},
	"mountain_greaves": {"name": "Grevas Rochosas", "defense": 4, "speed": 0.94, "jump": 1.08}
}
var shield_data := {
	"village_buckler": {"name": "Broquel da Vila", "parry_window": 0.18, "block_reduction": 0.62, "stamina_cost": 24.0, "max_stamina": 100.0},
	"ranger_shield": {"name": "Escudo do Patrulheiro", "parry_window": 0.15, "block_reduction": 0.72, "stamina_cost": 20.0, "max_stamina": 115.0},
	"fortress_shield": {"name": "Escudo da Fortaleza", "parry_window": 0.12, "block_reduction": 0.84, "stamina_cost": 34.0, "max_stamina": 145.0}
}
var equipped_relic := "Broche simples"
var owned_relics: Array[String] = ["plain_brooch"]
var armor_data := {
	"traveler_tunic": {"name": "Túnica de viajante", "defense": 2, "health": 0},
	"ranger_vest": {"name": "Colete do Patrulheiro", "defense": 5, "health": 12},
	"stone_mail": {"name": "Malha Rochosa", "defense": 9, "health": 24},
	"night_cloak": {"name": "Manto Noturno", "defense": 4, "health": 8}
}
var relic_data := {
	"plain_brooch": {"name": "Broche simples", "strength": 0, "mp": 0},
	"laika_badge": {"name": "Broche de Laika", "strength": 2, "mp": 8},
	"moon_charm": {"name": "Amuleto Lunar", "strength": 1, "mp": 18},
	"gagongo_token": {"name": "Totem Gagongo", "strength": 3, "mp": 0}
}
var weapon_upgrade_levels: Dictionary = {}
var weapon_data := {
	"rusted_sword": {"name": "Espada enferrujada", "damage": 15, "reach": 30.0, "speed": 0.19, "kind": "sword"},
	"village_blade": {"name": "Lâmina da Vila", "damage": 22, "reach": 34.0, "speed": 0.18, "kind": "sword"},
	"forest_whip": {"name": "Chicote de Raízes", "damage": 18, "reach": 54.0, "speed": 0.24, "kind": "whip"},
	"mountain_axe": {"name": "Machado Rochoso", "damage": 34, "reach": 38.0, "speed": 0.31, "kind": "axe"},
	"shadow_daggers": {"name": "Adagas Sombrias", "damage": 13, "reach": 27.0, "speed": 0.11, "kind": "dagger"}
}
var abilities: Dictionary = {}

const REGION_NAMES := {
	"World": "Vila dos Animais",
	"DarkForest": "Floresta Sombria",
	"RockyMountains": "Montanhas Rochosas",
	"AbandonedManor": "Mansão Abandonada",
	"SkunkSwamp": "Pântano dos Gambás",
	"BlackFortress": "Fortaleza Negra",
	"RabbitSanctum": "Santuário do Exílio",
	"GagongoForest": "Floresta Gagongo"
}
const SAVE_VERSION := 7
const DEFAULT_CHECKPOINT_SCENE := "res://scenes/world.tscn"
const CHECKPOINT_SCENES: Array[String] = [
	"res://scenes/world.tscn", "res://scenes/forest.tscn",
	"res://scenes/mountains.tscn", "res://scenes/manor.tscn",
	"res://scenes/swamp.tscn", "res://scenes/fortress.tscn",
	"res://scenes/rabbit_sanctum.tscn", "res://scenes/gagongo_forest.tscn"
]
const ABILITY_IDS: Array[String] = [
	"double_jump", "dash", "shadow_step",
	"sergeant_badge", "forest_crest", "mountain_breaker",
	"manor_seal", "swamp_ward", "warlord_crest"
]
const BOSS_NAMES := {
	"sergeant_gamba": "Sargento Gambá",
	"captain_gamba": "Capitão Gambá",
	"lieutenant_gamba": "Tenente Gambá",
	"commander_gamba": "Comandante Gambá",
	"general_gamba": "General Gambá",
	"warlord_gamba": "Lorde dos Gambás",
	"exiled_rabbit": "Coelho Exilado"
}

func _ready() -> void:
	load_game()

func is_valid_checkpoint_scene(scene_path: String) -> bool:
	return CHECKPOINT_SCENES.has(scene_path)

func set_checkpoint(scene_path: String, spawn_position: Vector2) -> bool:
	if not is_valid_checkpoint_scene(scene_path):
		return false
	checkpoint_scene_path = scene_path
	checkpoint_position = Vector2(clampf(spawn_position.x, 0.0, 1800.0), clampf(spawn_position.y, 0.0, 320.0))
	return save_game()

func set_transition_spawn(spawn_position: Vector2) -> void:
	pending_transition_spawn = spawn_position

func consume_transition_spawn(default_position: Vector2) -> Vector2:
	if pending_transition_spawn.x < 0.0 or pending_transition_spawn.y < 0.0:
		return default_position
	var spawn_position := pending_transition_spawn
	pending_transition_spawn = Vector2(-1.0, -1.0)
	return spawn_position

func has_discovered_secret(secret_id: String) -> bool:
	return discovered_secrets.get(secret_id, false)

func discover_secret(secret_id: String, coin_reward: int, experience_reward: int) -> bool:
	if save_blocked or not ["village_root_cache", "mountain_sky_cache", "manor_mirror_cache", "manor_archive_cache"].has(secret_id) or has_discovered_secret(secret_id):
		return false

	# Keep the reward and its one-time flag atomic: never grant loot that cannot be saved.
	var previous := {
		"coins": coins,
		"experience": experience,
		"experience_to_next": experience_to_next,
		"level": level,
		"max_health": max_health,
		"current_health": current_health,
		"current_mp": current_mp
	}
	discovered_secrets[secret_id] = true
	add_coins(maxi(0, coin_reward))
	add_experience(maxi(0, experience_reward))
	if not save_game():
		discovered_secrets.erase(secret_id)
		coins = int(previous["coins"])
		experience = int(previous["experience"])
		experience_to_next = int(previous["experience_to_next"])
		level = int(previous["level"])
		max_health = int(previous["max_health"])
		current_health = int(previous["current_health"])
		current_mp = int(previous["current_mp"])
		stats_changed.emit()
		inventory_changed.emit()
		return false
	inventory_changed.emit()
	return true

func _validated_secrets(raw_secrets: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not (raw_secrets is Dictionary):
		return result
	for secret_id in ["village_root_cache", "mountain_sky_cache", "manor_mirror_cache", "manor_archive_cache"]:
		if _safe_bool(raw_secrets.get(secret_id, false)):
			result[secret_id] = true
	return result

func visit_region(scene_name: String) -> void:
	if not REGION_NAMES.has(scene_name) or visited_regions.get(scene_name, false):
		return
	visited_regions[scene_name] = true
	save_game()
	inventory_changed.emit()

func get_discovered_secret_count() -> int:
	var total := 0
	for secret_id in discovered_secrets:
		if _safe_bool(discovered_secrets[secret_id]):
			total += 1
	return total

func get_visited_region_count() -> int:
	var total := 0
	for scene_name in REGION_NAMES:
		if visited_regions.get(scene_name, false):
			total += 1
	return total

func get_map_status_text() -> String:
	var lines: Array[String] = ["REGIÕES DE VALDORA"]
	for scene_name in REGION_NAMES:
		# Keep the Gagongo branch secret until the player discovers it.
		if scene_name == "GagongoForest" and not visited_regions.get(scene_name, false):
			continue
		var marker := "●" if visited_regions.get(scene_name, false) else "○"
		lines.append("%s %s" % [marker, REGION_NAMES[scene_name]])
	lines.append("")
	lines.append("CHEFES")
	for boss_id in BOSS_NAMES:
		var status := "✓" if has_defeated_boss(boss_id) else "—"
		lines.append("%s %s" % [status, BOSS_NAMES[boss_id]])
	lines.append("")
	lines.append("PROGRESSO DA EXPLORAÇÃO")
	lines.append("Regiões: %d/%d" % [get_visited_region_count(), REGION_NAMES.size()])
	lines.append("Chefes: %d/%d" % [defeated_bosses.size(), BOSS_NAMES.size()])
	var secret_count := get_discovered_secret_count()
	if secret_count > 0:
		lines.append("Segredos descobertos: %d" % secret_count)
	lines.append("")
	lines.append("MISSÃO DA LAIKA")
	lines.append(get_quest_status_text("forest_patrol"))
	lines.append("")
	if visited_regions.get("GagongoForest", false):
		lines.append("GAGONGO • recorde: onda %d" % best_gagongo_wave)
	if game_completed:
		lines.append("")
		lines.append("CAMPANHA CONCLUÍDA")
	return "\n".join(lines)

func record_gagongo_wave(value: int) -> void:
	if value > best_gagongo_wave:
		best_gagongo_wave = value
		save_game()
		inventory_changed.emit()

func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	experience += amount
	while experience >= experience_to_next:
		experience -= experience_to_next
		level += 1
		experience_to_next = int(round(experience_to_next * 1.22))
		max_health += 8
		current_health = get_effective_max_health()
		current_mp = mini(get_effective_max_mp(), current_mp + 4)
	stats_changed.emit()

func add_coins(amount: int) -> void:
	coins = maxi(0, coins + amount)
	stats_changed.emit()

func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	stats_changed.emit()
	return true

func unlock_ability(ability_id: String) -> void:
	if not ABILITY_IDS.has(ability_id) or abilities.get(ability_id, false):
		return
	abilities[ability_id] = true
	ability_unlocked.emit(ability_id)
	inventory_changed.emit()
	save_game()

func has_ability(ability_id: String) -> bool:
	return abilities.get(ability_id, false)

func get_equipped_armor_data() -> Dictionary:
	for armor_id in owned_armor:
		if armor_data.has(armor_id) and str(armor_data[armor_id]["name"]) == equipped_armor:
			return armor_data[armor_id]
	return armor_data["traveler_tunic"]

func get_equipped_gloves_data() -> Dictionary:\n\tfor item_id in owned_gloves:\n\t\tif gloves_data.has(item_id) and str(gloves_data[item_id]["name"]) == equipped_gloves:\n\t\t\treturn gloves_data[item_id]\n\treturn gloves_data["apprentice_gloves"]\n\nfunc get_equipped_boots_data() -> Dictionary:\n\tfor item_id in owned_boots:\n\t\tif boots_data.has(item_id) and str(boots_data[item_id]["name"]) == equipped_boots:\n\t\t\treturn boots_data[item_id]\n\treturn boots_data["walker_boots"]\n\nfunc get_equipped_shield_data() -> Dictionary:
	for shield_id in owned_shields:
		if shield_data.has(shield_id) and str(shield_data[shield_id]["name"]) == equipped_shield:
			return shield_data[shield_id]
	return shield_data["village_buckler"]

func add_shield(shield_id: String) -> void:
	if shield_data.has(shield_id) and not owned_shields.has(shield_id):
		owned_shields.append(shield_id)
		add_item(str(shield_data[shield_id]["name"]))
		inventory_changed.emit()
		save_game()

func equip_shield(shield_id: String) -> bool:
	if not owned_shields.has(shield_id) or not shield_data.has(shield_id):
		return false
	equipped_shield = str(shield_data[shield_id]["name"])
	stats_changed.emit()
	inventory_changed.emit()
	save_game()
	return true

func cycle_shield() -> void:
	if owned_shields.size() < 2:
		return
	var current := owned_shields.find(_get_equipped_id(owned_shields, shield_data, equipped_shield))
	equip_shield(owned_shields[(current + 1) % owned_shields.size()])

func add_gloves(item_id: String) -> void:
	if gloves_data.has(item_id) and not owned_gloves.has(item_id):
		owned_gloves.append(item_id)
		add_item(str(gloves_data[item_id]["name"]))
		inventory_changed.emit()
		save_game()

func equip_gloves(item_id: String) -> bool:
	if not owned_gloves.has(item_id) or not gloves_data.has(item_id):
		return false
	equipped_gloves = str(gloves_data[item_id]["name"])
	stats_changed.emit()
	inventory_changed.emit()
	save_game()
	return true

func cycle_gloves() -> void:
	if owned_gloves.size() > 1:
		var current := owned_gloves.find(_get_equipped_id(owned_gloves, gloves_data, equipped_gloves))
		equip_gloves(owned_gloves[(current + 1) % owned_gloves.size()])

func add_boots(item_id: String) -> void:
	if boots_data.has(item_id) and not owned_boots.has(item_id):
		owned_boots.append(item_id)
		add_item(str(boots_data[item_id]["name"]))
		inventory_changed.emit()
		save_game()

func equip_boots(item_id: String) -> bool:
	if not owned_boots.has(item_id) or not boots_data.has(item_id):
		return false
	equipped_boots = str(boots_data[item_id]["name"])
	stats_changed.emit()
	 inventory_changed.emit()
	save_game()
	return true

func cycle_boots() -> void:
	if owned_boots.size() > 1:
		var current := owned_boots.find(_get_equipped_id(owned_boots, boots_data, equipped_boots))
		equip_boots(owned_boots[(current + 1) % owned_boots.size()])

func get_equipped_relic_data() -> Dictionary:
	for relic_id in owned_relics:
		if relic_data.has(relic_id) and str(relic_data[relic_id]["name"]) == equipped_relic:
			return relic_data[relic_id]
	return relic_data["plain_brooch"]

func add_armor(armor_id: String) -> void:
	if armor_data.has(armor_id) and not owned_armor.has(armor_id):
		owned_armor.append(armor_id)
		add_item(str(armor_data[armor_id]["name"]))
		inventory_changed.emit()
		save_game()

func cycle_armor() -> void:
	if owned_armor.size() < 2:
		return
	var current := owned_armor.find(_get_equipped_id(owned_armor, armor_data, equipped_armor))
	equip_armor(owned_armor[(current + 1) % owned_armor.size()])

func cycle_relic() -> void:
	if owned_relics.size() < 2:
		return
	var current := owned_relics.find(_get_equipped_id(owned_relics, relic_data, equipped_relic))
	equip_relic(owned_relics[(current + 1) % owned_relics.size()])

func _get_equipped_id(owned: Array[String], catalog: Dictionary, equipped_name: String) -> String:
	for item_id in owned:
		if str(catalog[item_id]["name"]) == equipped_name:
			return item_id
	return owned[0] if not owned.is_empty() else ""

func equip_armor(armor_id: String) -> bool:
	if not owned_armor.has(armor_id) or not armor_data.has(armor_id):
		return false
	equipped_armor = str(armor_data[armor_id]["name"])
	current_health = mini(current_health, get_effective_max_health())
	current_mp = mini(current_mp, get_effective_max_mp())
	stats_changed.emit()
	inventory_changed.emit()
	save_game()
	return true

func add_relic(relic_id: String) -> void:
	if relic_data.has(relic_id) and not owned_relics.has(relic_id):
		owned_relics.append(relic_id)
		add_item(str(relic_data[relic_id]["name"]))
		inventory_changed.emit()
		save_game()

func equip_relic(relic_id: String) -> bool:
	if not owned_relics.has(relic_id) or not relic_data.has(relic_id):
		return false
	equipped_relic = str(relic_data[relic_id]["name"])
	current_mp = mini(current_mp, get_effective_max_mp())
	stats_changed.emit()
	inventory_changed.emit()
	save_game()
	return true

func _normalize_loaded_resources() -> void:
	current_health = mini(current_health, get_effective_max_health())
	current_mp = mini(current_mp, get_effective_max_mp())

func get_effective_max_health() -> int:
	return max_health + int(get_equipped_armor_data().get("health", 0))

func get_total_defense() -> int:
	return defense + int(get_equipped_armor_data().get("defense", 0)) + int(get_equipped_boots_data().get("defense", 0))

func get_total_strength() -> int:
	return strength + int(get_equipped_relic_data().get("strength", 0)) + int(get_equipped_gloves_data().get("strength", 0))


func get_weapon_upgrade_level(weapon_id: String) -> int:
	return clampi(_safe_int(weapon_upgrade_levels.get(weapon_id, 0)), 0, 3)

func get_weapon_upgrade_cost(weapon_id: String) -> int:
	return 60 + get_weapon_upgrade_level(weapon_id) * 45

func get_equipped_weapon_damage() -> int:
	var weapon_id := _get_equipped_id(owned_weapons, weapon_data, equipped_weapon)
	if weapon_id.is_empty():
		weapon_id = "rusted_sword"
	return int(weapon_data[weapon_id].get("damage", 15)) + get_weapon_upgrade_level(weapon_id) * 3

func temper_equipped_weapon() -> bool:
	if save_blocked:
		return false
	var weapon_id := _get_equipped_id(owned_weapons, weapon_data, equipped_weapon)
	if weapon_id.is_empty():
		return false
	var level_now := get_weapon_upgrade_level(weapon_id)
	var cost := get_weapon_upgrade_cost(weapon_id)
	if level_now >= 3 or coins < cost:
		return false
	coins -= cost
	weapon_upgrade_levels[weapon_id] = level_now + 1
	save_game()
	stats_changed.emit()
	inventory_changed.emit()
	return true

func get_equipped_weapon_data() -> Dictionary:
	for weapon_id in owned_weapons:
		if weapon_data.has(weapon_id) and str(weapon_data[weapon_id]["name"]) == equipped_weapon:
			return weapon_data[weapon_id]
	return weapon_data["rusted_sword"]

func add_weapon(weapon_id: String) -> void:
	if not weapon_data.has(weapon_id):
		return
	if not owned_weapons.has(weapon_id):
		owned_weapons.append(weapon_id)
		add_item(str(weapon_data[weapon_id]["name"]))
		inventory_changed.emit()
		save_game()

func cycle_weapon() -> void:
	if owned_weapons.size() < 2:
		return
	var current_id := "rusted_sword"
	for weapon_id in owned_weapons:
		if str(weapon_data[weapon_id]["name"]) == equipped_weapon:
			current_id = weapon_id
			break
	var index := owned_weapons.find(current_id)
	var next_id := owned_weapons[(index + 1) % owned_weapons.size()]
	equip_weapon(next_id)

func equip_weapon(weapon_id: String) -> bool:
	if not owned_weapons.has(weapon_id) or not weapon_data.has(weapon_id):
		return false
	equipped_weapon = str(weapon_data[weapon_id]["name"])
	inventory_changed.emit()
	stats_changed.emit()
	save_game()
	return true

func get_effective_max_mp() -> int:
	return max_mp + int(get_equipped_relic_data().get("mp", 0))

func spend_mp(amount: int) -> bool:
	if amount < 0 or current_mp < amount:
		return false
	current_mp -= amount
	stats_changed.emit()
	return true

func restore_mp(amount: int) -> void:
	current_mp = mini(get_effective_max_mp(), current_mp + maxi(0, amount))
	stats_changed.emit()

func add_item(item_name: String) -> void:
	if item_name != "" and not inventory.has(item_name):
		inventory.append(item_name)
		inventory_changed.emit()

func heal(amount: int) -> void:
	if amount <= 0:
		return
	current_health = mini(get_effective_max_health(), current_health + amount)
	stats_changed.emit()

func damage(amount: int) -> void:
	current_health = maxi(0, current_health - maxi(0, amount))
	stats_changed.emit()

func register_boss_defeat(boss_id: String) -> void:
	if not BOSS_NAMES.has(boss_id) or defeated_bosses.has(boss_id):
		return
	defeated_bosses.append(boss_id)
	inventory_changed.emit()
	save_game()

func has_defeated_boss(boss_id: String) -> bool:
	return defeated_bosses.has(boss_id)

func get_boss_rank_progress() -> int:
	return defeated_bosses.size()

func complete_game() -> void:
	if game_completed:
		return
	game_completed = true
	save_game()
	inventory_changed.emit()

func get_quest_state(quest_id: String) -> String:
	return str(quests.get(quest_id, {}).get("state", "not_started"))

func get_quest_progress(quest_id: String) -> int:
	return int(quests.get(quest_id, {}).get("progress", 0))

func start_quest(quest_id: String) -> void:
	if get_quest_state(quest_id) != "not_started":
		return
	quests[quest_id] = {"state": "active", "progress": 0}
	quest_changed.emit(quest_id)
	save_game()

func register_enemy_defeat() -> void:
	for quest_id in quests.keys():
		if get_quest_state(str(quest_id)) != "active":
			continue
		var quest: Dictionary = quests[quest_id]
		quest["progress"] = mini(3, int(quest.get("progress", 0)) + 1)
		if int(quest["progress"]) >= 3:
			quest["state"] = "ready"
		quests[quest_id] = quest
		quest_changed.emit(str(quest_id))
	save_game()

func complete_quest(quest_id: String) -> void:
	if get_quest_state(quest_id) != "ready":
		return
	quests[quest_id] = {"state": "completed", "progress": 3}
	add_experience(120)
	add_coins(60)
	add_relic("laika_badge")
	quest_changed.emit(quest_id)
	save_game()

func get_quest_status_text(quest_id: String) -> String:
	var state := get_quest_state(quest_id)
	if state == "active":
		return "Gambás derrotados: %d/3." % get_quest_progress(quest_id)
	if state == "ready":
		return "Missão concluída! Volte para receber sua recompensa."
	if state == "completed":
		return "Missão concluída. Obrigada, Tobi!"
	return "Nenhuma missão ativa."

func save_game() -> bool:
	if save_blocked:
		push_warning("Salvamento bloqueado para proteger um arquivo de progresso não compatível ou danificado.")
		return false
	var data := {
		"save_version": SAVE_VERSION,
		"equipped_armor": equipped_armor, "owned_armor": owned_armor,
		"equipped_gloves": equipped_gloves, "owned_gloves": owned_gloves,
		"equipped_boots": equipped_boots, "owned_boots": owned_boots,
		"equipped_shield": equipped_shield, "owned_shields": owned_shields,
		"equipped_relic": equipped_relic, "owned_relics": owned_relics,
		"level": level, "experience": experience, "experience_to_next": experience_to_next,
		"coins": coins, "max_health": max_health, "current_health": current_health,
		"max_mp": max_mp, "current_mp": current_mp, "owned_weapons": owned_weapons,
		"strength": strength, "defense": defense, "equipped_weapon": equipped_weapon,
		"weapon_upgrade_levels": weapon_upgrade_levels,
		"inventory": inventory, "abilities": abilities, "quests": quests,
		"defeated_bosses": defeated_bosses, "visited_regions": visited_regions,
		"discovered_secrets": discovered_secrets,
		"best_gagongo_wave": best_gagongo_wave, "game_completed": game_completed,
		"checkpoint_scene_path": checkpoint_scene_path,
		"checkpoint_x": checkpoint_position.x, "checkpoint_y": checkpoint_position.y
	}
	var config := ConfigFile.new()
	config.set_value("save", "data", data)
	var save_path := "user://tobi_save.cfg"
	var backup_path := "user://tobi_save.bak"
	if FileAccess.file_exists(save_path):
		var backup_error := DirAccess.copy_absolute(
			ProjectSettings.globalize_path(save_path),
			ProjectSettings.globalize_path(backup_path)
		)
		if backup_error != OK:
			push_warning("Não foi possível atualizar o backup do salvamento: %s" % error_string(backup_error))
	var save_error := config.save(save_path)
	if save_error != OK:
		push_error("Falha ao salvar o progresso de Tobi: %s" % error_string(save_error))
		return false
	return true

func _has_equipped_name(owned_ids: Array[String], catalog: Dictionary, equipped_name: String) -> bool:
	for item_id in owned_ids:
		if catalog.has(item_id) and str(catalog[item_id]["name"]) == equipped_name:
			return true
	return false

func _validated_ids(raw_ids: Variant, catalog: Dictionary, starter_id: String) -> Array[String]:
	var result: Array[String] = []
	if raw_ids is Array:
		for raw_id in raw_ids:
			var item_id := str(raw_id)
			if catalog.has(item_id) and not result.has(item_id):
				result.append(item_id)
	if not result.has(starter_id):
		result.push_front(starter_id)
	return result

func _safe_float(value: Variant, fallback: float = 0.0) -> float:
	if value is int or value is float:
		return float(value)
	if value is String and str(value).is_valid_float():
		return float(value)
	return fallback

func _safe_int(value: Variant, fallback: int = 0) -> int:
	match typeof(value):
		TYPE_INT:
			return value
		TYPE_FLOAT:
			return int(value) if is_finite(value) else fallback
		TYPE_BOOL:
			return 1 if value else 0
		TYPE_STRING:
			var text_value: String = value.strip_edges()
			return text_value.to_int() if text_value.is_valid_int() else fallback
	return fallback

func _is_supported_save_version(value: Variant) -> bool:
	var version := _safe_int(value, 1)
	return version >= 1 and version <= SAVE_VERSION

func _safe_bool(value: Variant, fallback: bool = false) -> bool:
	match typeof(value):
		TYPE_BOOL:
			return value
		TYPE_INT:
			return value != 0
		TYPE_STRING:
			var text_value: String = value.strip_edges().to_lower()
			if text_value == "true":
				return true
			if text_value == "false":
				return false
	return fallback

func _validated_string_list(raw_values: Variant, max_items: int = 256) -> Array[String]:
	var result: Array[String] = []
	if raw_values is Array:
		for raw_value in raw_values:
			if not (raw_value is String):
				continue
			var value := str(raw_value).strip_edges()
			if value.is_empty() or value.length() > 128 or result.has(value):
				continue
			result.append(value)
			if result.size() >= max_items:
				break
	return result

func _validated_flags(raw_flags: Variant, allowed_ids: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	if not (raw_flags is Dictionary):
		return result
	for ability_id in allowed_ids:
		if _safe_bool(raw_flags.get(ability_id, false)):
			result[ability_id] = true
	return result

func _validated_quests(raw_quests: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not (raw_quests is Dictionary):
		return result
	for raw_id in raw_quests:
		var quest_id := str(raw_id).strip_edges()
		var raw_quest: Variant = raw_quests[raw_id]
		if quest_id.is_empty() or quest_id.length() > 80 or not (raw_quest is Dictionary):
			continue
		var state := str(raw_quest.get("state", "not_started"))
		if not ["active", "ready", "completed"].has(state):
			continue
		var progress := clampi(_safe_int(raw_quest.get("progress", 0)), 0, 3)
		if state == "ready" or state == "completed":
			progress = 3
		elif progress >= 3:
			state = "ready"
		result[quest_id] = {"state": state, "progress": progress}
	return result

func _validated_weapon_upgrades(raw_levels: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not (raw_levels is Dictionary):
		return result
	for weapon_id in weapon_data:
		if not owned_weapons.has(weapon_id):
			continue
		var level_now := clampi(_safe_int(raw_levels.get(weapon_id, 0)), 0, 3)
		if level_now > 0:
			result[weapon_id] = level_now
	return result

func _validated_region_flags(raw_flags: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not (raw_flags is Dictionary):
		return result
	for region_id in REGION_NAMES:
		if _safe_bool(raw_flags.get(region_id, false)):
			result[region_id] = true
	return result

func load_game() -> bool:
	save_blocked = false
	var config := ConfigFile.new()
	var load_error := config.load("user://tobi_save.cfg")
	if load_error != OK:
		var backup_config := ConfigFile.new()
		if backup_config.load("user://tobi_save.bak") != OK:
			save_blocked = FileAccess.file_exists("user://tobi_save.cfg") or FileAccess.file_exists("user://tobi_save.bak")
			return false
		config = backup_config
		var restore_error := DirAccess.copy_absolute(
			ProjectSettings.globalize_path("user://tobi_save.bak"),
			ProjectSettings.globalize_path("user://tobi_save.cfg")
		)
		if restore_error != OK:
			push_warning("O backup foi carregado, mas não pôde restaurar o arquivo principal: %s" % error_string(restore_error))
	var raw_data: Variant = config.get_value("save", "data", {})
	if not (raw_data is Dictionary):
		save_blocked = true
		push_error("Estrutura do salvamento inválida; gravação bloqueada para proteger os dados existentes.")
		return false
	var data: Dictionary = raw_data
	if not _is_supported_save_version(data.get("save_version", 1)):
		save_blocked = true
		push_warning("Versão de salvamento não suportada; gravação bloqueada para evitar sobrescrever dados de outra versão.")
		return false
	level = clampi(_safe_int(data.get("level", 1), 1), 1, 999)
	experience = clampi(_safe_int(data.get("experience", 0)), 0, 999999999)
	experience_to_next = clampi(_safe_int(data.get("experience_to_next", 100), 100), 1, 999999999)
	experience = mini(experience, experience_to_next - 1)
	coins = clampi(_safe_int(data.get("coins", 0)), 0, 999999999)
	max_health = clampi(_safe_int(data.get("max_health", 100), 100), 1, 999999)
	current_health = clampi(_safe_int(data.get("current_health", max_health), max_health), 0, max_health + 24)
	max_mp = clampi(_safe_int(data.get("max_mp", 40), 40), 0, 999999)
	current_mp = clampi(_safe_int(data.get("current_mp", max_mp), max_mp), 0, max_mp + 18)
	owned_weapons.assign(_validated_ids(data.get("owned_weapons", ["rusted_sword"]), weapon_data, "rusted_sword"))
	weapon_upgrade_levels = _validated_weapon_upgrades(data.get("weapon_upgrade_levels", {}))
	equipped_armor = str(data.get("equipped_armor", "Túnica de viajante"))
	owned_armor.assign(_validated_ids(data.get("owned_armor", ["traveler_tunic"]), armor_data, "traveler_tunic"))
	equipped_gloves = str(data.get("equipped_gloves", "Luvas de Aprendiz"))
	owned_gloves.assign(_validated_ids(data.get("owned_gloves", ["apprentice_gloves"]), gloves_data, "apprentice_gloves"))
	equipped_boots = str(data.get("equipped_boots", "Botas de Caminhante"))
	owned_boots.assign(_validated_ids(data.get("owned_boots", ["walker_boots"]), boots_data, "walker_boots"))
	equipped_shield = str(data.get("equipped_shield", "Broquel da Vila"))
	owned_shields.assign(_validated_ids(data.get("owned_shields", ["village_buckler"]), shield_data, "village_buckler"))
	equipped_relic = str(data.get("equipped_relic", "Broche simples"))
	owned_relics.assign(_validated_ids(data.get("owned_relics", ["plain_brooch"]), relic_data, "plain_brooch"))
	equipped_weapon = str(data.get("equipped_weapon", "Espada enferrujada"))
	if not _has_equipped_name(owned_weapons, weapon_data, equipped_weapon):
		equipped_weapon = str(weapon_data["rusted_sword"]["name"])
	if not _has_equipped_name(owned_gloves, gloves_data, equipped_gloves):\n\t\tequipped_gloves = str(gloves_data["apprentice_gloves"]["name"])\n\tif not _has_equipped_name(owned_boots, boots_data, equipped_boots):\n\t\tequipped_boots = str(boots_data["walker_boots"]["name"])\n\tif not _has_equipped_name(owned_gloves, gloves_data, equipped_gloves):
		equipped_gloves = str(gloves_data["apprentice_gloves"]["name"])
	if not _has_equipped_name(owned_boots, boots_data, equipped_boots):
		equipped_boots = str(boots_data["walker_boots"]["name"])
	if not _has_equipped_name(owned_shields, shield_data, equipped_shield):
		equipped_shield = str(shield_data["village_buckler"]["name"])
	if not _has_equipped_name(owned_armor, armor_data, equipped_armor):
		equipped_armor = str(armor_data["traveler_tunic"]["name"])
	if not _has_equipped_name(owned_relics, relic_data, equipped_relic):
		equipped_relic = str(relic_data["plain_brooch"]["name"])
	_normalize_loaded_resources()
	strength = clampi(_safe_int(data.get("strength", 10), 10), 0, 999999)
	defense = clampi(_safe_int(data.get("defense", 0)), 0, 999999)
	inventory.assign(_validated_string_list(data.get("inventory", ["Espada enferrujada"])))
	if inventory.is_empty():
		inventory.append("Espada enferrujada")
	abilities = _validated_flags(data.get("abilities", {}), ABILITY_IDS)
	quests = _validated_quests(data.get("quests", {}))
	defeated_bosses.clear()
	for boss_id in _validated_string_list(data.get("defeated_bosses", []), BOSS_NAMES.size()):
		if BOSS_NAMES.has(boss_id):
			defeated_bosses.append(boss_id)
	visited_regions = _validated_region_flags(data.get("visited_regions", {}))
	discovered_secrets = _validated_secrets(data.get("discovered_secrets", {}))
	var saved_checkpoint_scene := str(data.get("checkpoint_scene_path", DEFAULT_CHECKPOINT_SCENE))
	checkpoint_scene_path = saved_checkpoint_scene if is_valid_checkpoint_scene(saved_checkpoint_scene) else DEFAULT_CHECKPOINT_SCENE
	checkpoint_position = Vector2(
		clampf(_safe_float(data.get("checkpoint_x", 120.0), 120.0), 0.0, 1800.0),
		clampf(_safe_float(data.get("checkpoint_y", 260.0), 260.0), 0.0, 320.0)
	)
	best_gagongo_wave = clampi(_safe_int(data.get("best_gagongo_wave", 0)), 0, 999999)
	game_completed = _safe_bool(data.get("game_completed", false))

	stats_changed.emit()
	inventory_changed.emit()
	return true
