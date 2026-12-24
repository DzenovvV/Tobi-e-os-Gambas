extends Node

signal stats_changed
signal inventory_changed
signal ability_unlocked(ability_id: String)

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
var abilities: Dictionary = {}

func _ready() -> void:
	load_game()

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
		strength += 2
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

func has_ability(ability_id: String) -> bool:
	return abilities.get(ability_id, false)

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

func save_game() -> void:
	var data := {
		"level": level, "experience": experience, "experience_to_next": experience_to_next,
		"coins": coins, "max_health": max_health, "current_health": current_health,
		"strength": strength, "defense": defense, "equipped_weapon": equipped_weapon,
		"inventory": inventory, "abilities": abilities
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
	current_health = int(data.get("current_health", max_health))
	strength = int(data.get("strength", 10))
	defense = int(data.get("defense", 0))
	equipped_weapon = str(data.get("equipped_weapon", "Espada enferrujada"))
	inventory.assign(data.get("inventory", ["Espada enferrujada"]))
	abilities = data.get("abilities", {})
	stats_changed.emit()
	inventory_changed.emit()
	return true
