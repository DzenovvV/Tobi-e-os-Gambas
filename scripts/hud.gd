extends CanvasLayer

@onready var level_label: Label = $Margin/VBox/TopRow/Level
@onready var coins_label: Label = $Margin/VBox/TopRow/Coins
@onready var weapon_label: Label = $Margin/VBox/Weapon
@onready var health_bar: ProgressBar = $Margin/VBox/Health
@onready var xp_bar: ProgressBar = $Margin/VBox/Experience
@onready var hint_label: Label = $Margin/VBox/Hint
@onready var quest_label: Label = $Margin/VBox/Quest

var map_panel: PanelContainer
var map_text: Label

func _ready() -> void:
	GameState.stats_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh_map)
	GameState.quest_changed.connect(_on_quest_changed)
	_register_map_action()
	_build_map_panel()
	var current_scene := get_tree().current_scene
	if current_scene != null:
		GameState.visit_region(current_scene.name)
	refresh()
	hint_label.text = "A/D mover  •  Espaço saltar  •  Shift esquivar  •  J atacar  •  E interagir  •  M mapa"
	refresh_quest()
	refresh_map()

func _register_map_action() -> void:
	if not InputMap.has_action("world_map"):
		InputMap.add_action("world_map")
	var event := InputEventKey.new()
	event.physical_keycode = KEY_M
	if not InputMap.action_has_event("world_map", event):
		InputMap.action_add_event("world_map", event)

func _build_map_panel() -> void:
	map_panel = PanelContainer.new()
	map_panel.position = Vector2(390, 12)
	map_panel.custom_minimum_size = Vector2(235, 320)
	map_panel.size = Vector2(235, 320)
	map_panel.visible = false
	add_child(map_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	map_panel.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var heading := Label.new()
	heading.text = "MAPA DE VALDORA"
	heading.add_theme_color_override("font_color", Color("#e8c98b"))
	heading.add_theme_font_size_override("font_size", 15)
	column.add_child(heading)
	map_text = Label.new()
	map_text.add_theme_color_override("font_color", Color("#e6e0d6"))
	map_text.add_theme_font_size_override("font_size", 11)
	column.add_child(map_text)
	var footer := Label.new()
	footer.text = "M  •  fechar mapa"
	footer.add_theme_color_override("font_color", Color("#a9a39a"))
	footer.add_theme_font_size_override("font_size", 10)
	column.add_child(footer)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("world_map"):
		map_panel.visible = not map_panel.visible
		if map_panel.visible:
			refresh_map()

func refresh_map() -> void:
	if is_instance_valid(map_text):
		map_text.text = GameState.get_map_status_text()

func _on_quest_changed(_quest_id: String) -> void:
	refresh_quest()

func refresh_quest() -> void:
	if GameState.get_quest_state("forest_patrol") == "not_started":
		quest_label.text = ""
	else:
		quest_label.text = "MISSÃO  •  " + GameState.get_quest_status_text("forest_patrol")

func refresh() -> void:
	level_label.text = "NÍVEL %02d" % GameState.level
	coins_label.text = "◆ %d" % GameState.coins
	weapon_label.text = "ARMA  %s" % GameState.equipped_weapon
	health_bar.max_value = GameState.max_health
	health_bar.value = GameState.current_health
	xp_bar.max_value = GameState.experience_to_next
	xp_bar.value = GameState.experience
