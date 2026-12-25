extends Node

signal stats_changed
signal inventory_changed
signal ability_unlocked(ability_id: String)
signal quest_changed(quest_id: String)

var quests: Dictionary = {}
var defeated_bosses: Array[String] = []
var visited_regions: Dictionary = {}
var game_completed := false
var best_gagongo_wave := 0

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

func visit_region(scene_name: String) -> void:
	if not REGION_NAMES.has(scene_name) or visited_regions.get(scene_name, false):
		return
	visited_regions[scene_name] = true
	save_game()
	inventory_changed.emit()

func get_map_status_text() -> String:
	var lines: Array[String] = ["REGIÕES DE VALDORA"]
	for scene_name in REGION_NAMES:
		var marker := "●" if visited_regions.get(scene_name, false) else "○"
		lines.append("%s %s" % [marker, REGION_NAMES[scene_name]])
	lines.append("")
	lines.append("CHEFES")
	for boss_id in BOSS_NAMES:
		var status := "✓" if has_defeated_boss(boss_id) else "—"
		lines.append("%s %s" % [status, BOSS_NAMES[boss_id]])
	lines.append("")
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
		current_health = max_health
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
	if abilities.get(ability_id, false):
		return
	abilities[ability_id] = true
	ability_unlocked.emit(ability_id)
	inventory_changed.emit()
	save_game()

func has_ability(ability_id: String) -> bool:
	return abilities.get(ability_id, false)

func get_equipped_weapon_data() -> Dictionary:
	for weapon_id in owned_weapons:
		if str(weapon_data[weapon_id]["name"]) == equipped_weapon:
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

func spend_mp(amount: int) -> bool:
	if amount < 0 or current_mp < amount:
		return false
	current_mp -= amount
	stats_changed.emit()
	return true

func restore_mp(amount: int) -> void:
	current_mp = mini(max_mp, current_mp + maxi(0, amount))
	stats_changed.emit()

func add_item(item_name: String) -> void:
	if item_name != "" and not inventory.has(item_name):
		inventory.append(item_name)
		inventory_changed.emit()

func heal(amount: int) -> void:
	current_health = mini(max_health, current_health + amount)
	stats_changed.emit()

func damage(amount: int) -> void:
	current_health = maxi(0, current_health - maxi(0, amount))
	stats_changed.emit()

func register_boss_defeat(boss_id: String) -> void:
	if boss_id == "" or defeated_bosses.has(boss_id):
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
	add_item("Broche de Laika")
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

func save_game() -> void:
	var data := {
		"level": level, "experience": experience, "experience_to_next": experience_to_next,
		"coins": coins, "max_health": max_health, "current_health": current_health,\n\t\t"max_mp": max_mp, "current_mp": current_mp, "owned_weapons": owned_weapons,
		"strength": strength, "defense": defense, "equipped_weapon": equipped_weapon,
		"inventory": inventory, "abilities": abilities, "quests": quests,
		"defeated_bosses": defeated_bosses, "visited_regions": visited_regions,
		"best_gagongo_wave": best_gagongo_wave, "game_completed": game_completed
	}
	var config := ConfigFile.new()
	config.set_value("save", "data", data)
	config.save("user://tobi_save.cfg")

func load_game() -> bool:
	var config := ConfigFile.new()
	if config.load("user://tobi_save.cfg") != OK:
		return false
	var data: Dictionary = config.get_value("save", "data", {})
	level = int(data.get("level", 1))
	experience = int(data.get("experience", 0))
	experience_to_next = int(data.get("experience_to_next", 100))
	coins = int(data.get("coins", 0))
	max_health = int(data.get("max_health", 100))
	current_health = int(data.get("current_health", max_health))\n\tmax_mp = int(data.get("max_mp", 40))\n\tcurrent_mp = int(data.get("current_mp", max_mp))\n\towned_weapons.assign(data.get("owned_weapons", ["rusted_sword"]))
	strength = int(data.get("strength", 10))
	defense = int(data.get("defense", 0))
	equipped_weapon = str(data.get("equipped_weapon", "Espada enferrujada"))
	inventory.assign(data.get("inventory", ["Espada enferrujada"]))
	abilities = data.get("abilities", {})
	quests = data.get("quests", {})
	defeated_bosses.assign(data.get("defeated_bosses", []))
	visited_regions = data.get("visited_regions", {})
	best_gagongo_wave = int(data.get("best_gagongo_wave", 0))
	game_completed = bool(data.get("game_completed", false))
	stats_changed.emit()
	inventory_changed.emit()
	return true
