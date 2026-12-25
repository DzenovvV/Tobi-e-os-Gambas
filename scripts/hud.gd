extends CanvasLayer

const VALDORA_MAP_SCRIPT = preload("res://scripts/valdora_map.gd")
const BOSS_CODEX = preload("res://scripts/boss_codex.gd")
const TOBI_PORTRAIT = preload("res://assets/tobi_approved_portrait.png")

@onready var level_label: Label = $Frame/Margin/VBox/TopRow/Level
@onready var coins_label: Label = $Frame/Margin/VBox/TopRow/Coins
@onready var weapon_label: Label = $Frame/Margin/VBox/Weapon
@onready var health_bar: ProgressBar = $Frame/Margin/VBox/Health
@onready var xp_bar: ProgressBar = $Frame/Margin/VBox/Experience
@onready var mp_bar: ProgressBar = $Frame/Margin/VBox/Magic
@onready var hint_label: Label = $Frame/Margin/VBox/Hint
@onready var quest_label: Label = $Frame/Margin/VBox/Quest

var map_panel: PanelContainer
var map_text: Label
var map_canvas: Control
var health_value_label: Label
var xp_value_label: Label
var mp_value_label: Label
var pause_panel: PanelContainer
var pause_details: Label
var pause_open := false
var boss_panel: PanelContainer
var boss_name_label: Label
var boss_health_bar: ProgressBar
var active_boss: Node
var tracked_boss_instance_id := 0
var boss_health_displayed := -1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.stats_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh_map)
	GameState.quest_changed.connect(_on_quest_changed)
	_apply_visual_theme()
	_create_resource_labels()
	_register_map_action()
	_register_pause_action()
	_build_map_panel()
	_build_pause_panel()
	_build_boss_panel()
	var current_scene := get_tree().current_scene
	if current_scene != null:
		GameState.visit_region(current_scene.name)
	refresh()
	hint_label.text = "A/D mover  •  Espaço pular  •  Shift esquivar  •  J atacar  •  K magia  •  L aparar"
	refresh_quest()
	refresh_map()

func _apply_visual_theme() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.065, 0.085, 0.94)
	panel_style.border_color = Color("#a98558")
	panel_style.set_border_width_all(2)
	panel_style.corner_radius_top_left = 5
	panel_style.corner_radius_top_right = 5
	panel_style.corner_radius_bottom_left = 5
	panel_style.corner_radius_bottom_right = 5
	$Frame.add_theme_stylebox_override("panel", panel_style)
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#17141d")
	bar_bg.border_color = Color("#79604c")
	bar_bg.set_border_width_all(1)
	var health_fill := StyleBoxFlat.new()
	health_fill.bg_color = Color("#b44850")
	health_fill.border_color = Color("#e0b978")
	health_fill.set_border_width_all(1)
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color("#c69a52")
	var mp_fill := StyleBoxFlat.new()
	mp_fill.bg_color = Color("#397fa6")
	for bar in [health_bar, xp_bar, mp_bar]:
		bar.add_theme_stylebox_override("background", bar_bg)
	health_bar.add_theme_stylebox_override("fill", health_fill)
	xp_bar.add_theme_stylebox_override("fill", xp_fill)
	mp_bar.add_theme_stylebox_override("fill", mp_fill)
	for label in [level_label, coins_label, weapon_label, quest_label, hint_label]:
		label.add_theme_color_override("font_shadow_color", Color("#08070d", 0.95))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)

func _create_resource_labels() -> void:
	health_value_label = _make_bar_label(health_bar)
	xp_value_label = _make_bar_label(xp_bar)
	mp_value_label = _make_bar_label(mp_bar)

func _make_bar_label(bar: ProgressBar) -> Label:
	var value_label := Label.new()
	value_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	value_label.add_theme_color_override("font_color", Color("#f4eee3"))
	value_label.add_theme_color_override("font_shadow_color", Color("#100d12", 1.0))
	value_label.add_theme_constant_override("shadow_offset_x", 1)
	value_label.add_theme_constant_override("shadow_offset_y", 1)
	value_label.add_theme_font_size_override("font_size", 9)
	bar.add_child(value_label)
	return value_label

func _register_pause_action() -> void:
	if not InputMap.has_action("pause_menu"):
		InputMap.add_action("pause_menu")
	var event := InputEventKey.new()
	event.physical_keycode = KEY_ESCAPE
	if not InputMap.action_has_event("pause_menu", event):
		InputMap.action_add_event("pause_menu", event)
	var gamepad_pause := InputEventJoypadButton.new()
	gamepad_pause.button_index = JOY_BUTTON_START
	if not InputMap.action_has_event("pause_menu", gamepad_pause):
		InputMap.action_add_event("pause_menu", gamepad_pause)

func _register_map_action() -> void:
	if not InputMap.has_action("world_map"):
		InputMap.add_action("world_map")
	var event := InputEventKey.new()
	event.physical_keycode = KEY_M
	if not InputMap.action_has_event("world_map", event):
		InputMap.action_add_event("world_map", event)

func _build_map_panel() -> void:
	map_panel = PanelContainer.new()
	map_panel.position = Vector2(390, 8)
	map_panel.custom_minimum_size = Vector2(235, 344)
	map_panel.size = Vector2(235, 344)
	map_panel.visible = false
	add_child(map_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	map_panel.add_child(margin)
	var column := VBoxContainer.new()
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(column)
	var heading := Label.new()
	heading.text = "MAPA DE VALDORA"
	heading.add_theme_color_override("font_color", Color("#e8c98b"))
	heading.add_theme_font_size_override("font_size", 15)
	column.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 270)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var map_content := VBoxContainer.new()
	map_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(map_content)
	map_canvas = VALDORA_MAP_SCRIPT.new()
	map_canvas.custom_minimum_size = Vector2(210, 122)
	map_content.add_child(map_canvas)
	map_text = Label.new()
	map_text.add_theme_color_override("font_color", Color("#e6e0d6"))
	map_text.add_theme_font_size_override("font_size", 10)
	map_content.add_child(map_text)
	var footer := Label.new()
	footer.text = "M  •  fechar mapa"
	footer.add_theme_color_override("font_color", Color("#a9a39a"))
	footer.add_theme_font_size_override("font_size", 10)
	column.add_child(footer)

func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-196, -150)
	pause_panel.custom_minimum_size = Vector2(392, 300)
	pause_panel.size = Vector2(392, 300)
	pause_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.98)
	style.border_color = Color("#c49a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	pause_panel.add_theme_stylebox_override("panel", style)
	add_child(pause_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	pause_panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)
	var title := Label.new()
	title.text = "CRÔNICAS DE VALDORA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#e8c98b"))
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 12)
	hero_row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(hero_row)
	var portrait := TextureRect.new()
	portrait.texture = TOBI_PORTRAIT
	portrait.custom_minimum_size = Vector2(90, 90)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_row.add_child(portrait)
	pause_details = Label.new()
	pause_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_details.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pause_details.add_theme_color_override("font_color", Color("#ddd5c8"))
	pause_details.add_theme_font_size_override("font_size", 9)
	pause_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_row.add_child(pause_details)
	var divider := HSeparator.new()
	column.add_child(divider)
	var controls := Label.new()
	controls.text = "A / D  mover     ESPAÇO  saltar\nSHIFT  esquiva     J  atacar     L  aparar\nK  magia     Q  arma     R  armadura\nT  luvas     Y  botas     F  relíquia\nM  mapa     E  interagir"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_color_override("font_color", Color("#b9b1a5"))
	controls.add_theme_font_size_override("font_size", 10)
	column.add_child(controls)
	var resume := Button.new()
	resume.text = "CONTINUAR"
	resume.custom_minimum_size.y = 30
	resume.pressed.connect(_close_pause_menu)
	column.add_child(resume)
	var shrine := Button.new()
	shrine.text = "RETORNAR AO ÚLTIMO SANTUÁRIO"
	shrine.custom_minimum_size.y = 28
	shrine.pressed.connect(_return_to_checkpoint)
	column.add_child(shrine)

func _build_boss_panel() -> void:
	boss_panel = PanelContainer.new()
	boss_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	boss_panel.position = Vector2(-190.0, -52.0)
	boss_panel.custom_minimum_size = Vector2(380.0, 38.0)
	boss_panel.size = Vector2(380.0, 38.0)
	boss_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.025, 0.04, 0.94)
	panel_style.border_color = Color("#a98558")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	boss_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(boss_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	boss_panel.add_child(column)
	boss_name_label = Label.new()
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_color_override("font_color", Color("#ead2a4"))
	boss_name_label.add_theme_font_size_override("font_size", 10)
	column.add_child(boss_name_label)
	boss_health_bar = ProgressBar.new()
	boss_health_bar.custom_minimum_size = Vector2(350.0, 10.0)
	boss_health_bar.show_percentage = false
	boss_health_bar.max_value = 100.0
	boss_health_bar.value = 100.0
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#17121a")
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#b63f52")
	boss_health_bar.add_theme_stylebox_override("background", bar_bg)
	boss_health_bar.add_theme_stylebox_override("fill", bar_fill)
	column.add_child(boss_health_bar)

func _boss_title(boss_id: String) -> String:
	var titles := {
		"sergeant_gamba": "SARGENTO GAMBÁ",
		"captain_gamba": "CAPITÃO GAMBÁ",
		"lieutenant_gamba": "TENENTE GAMBÁ",
		"commander_gamba": "COMANDANTE GAMBÁ",
		"general_gamba": "GENERAL GAMBÁ",
		"warlord_gamba": "LORDE DOS GAMBÁS",
		"exiled_rabbit": "COELHO EXILADO"
	}
	return str(titles.get(boss_id, "CHEFE"))

func _update_boss_panel(delta: float) -> void:
	if not is_instance_valid(boss_panel):
		return
	if not is_instance_valid(active_boss) or not active_boss.is_inside_tree():
		active_boss = null
		for candidate in get_tree().get_nodes_in_group("boss"):
			if is_instance_valid(candidate) and not candidate.is_queued_for_deletion():
				active_boss = candidate
				break
	if not is_instance_valid(active_boss):
		boss_panel.visible = false
		return
	if not active_boss.has_method("get_boss_health_data"):
		boss_panel.visible = false
		return
	var boss_data: Dictionary = active_boss.get_boss_health_data()
	var boss_id := str(boss_data.get("id", ""))
	var current_health := float(boss_data.get("health", 0.0))
	var maximum_health := float(boss_data.get("max_health", 1.0))
	boss_name_label.text = _boss_title(boss_id)
	boss_health_bar.max_value = maxf(1.0, maximum_health)
	var boss_instance_id := active_boss.get_instance_id()
	if tracked_boss_instance_id != boss_instance_id or boss_health_displayed < 0.0:
		tracked_boss_instance_id = boss_instance_id
		boss_health_displayed = maximum_health
	boss_health_displayed = move_toward(boss_health_displayed, current_health, maxf(48.0, maximum_health * 1.8) * delta)
	boss_health_bar.value = clampf(boss_health_displayed, 0.0, maximum_health)
	boss_panel.visible = current_health > 0.0

func _open_pause_menu() -> void:
	pause_open = true
	get_tree().paused = true
	pause_panel.visible = true
	var ability_names: Array[String] = []
	var known_abilities := {
		"double_jump": "Salto duplo",
		"dash": "Investida",
		"shadow_step": "Passo sombrio"
	}
	for ability_id in known_abilities:
		if GameState.has_ability(ability_id):
			ability_names.append(known_abilities[ability_id])
	var ability_summary := ", ".join(ability_names) if not ability_names.is_empty() else "Nenhuma habilidade especial"
	var next_boss: Dictionary = BOSS_CODEX.get_next_rank(GameState.defeated_bosses)
	var next_boss_text := "VALDORA LIBERTA" if next_boss.is_empty() else "PRÓXIMO ALVO: %s  •  %s" % [str(next_boss.get("title", "CHEFE")), str(next_boss.get("region", ""))]
	pause_details.text = "NÍVEL %d   •   %d MOEDAS   •   %d/%d VIDA\\n%s\\n%s\\n%s\\nCHEFES: %d/%d   •   %s\\n%s" % [
		GameState.level,
		GameState.coins,
		GameState.current_health,
		GameState.get_effective_max_health(),
		GameState.equipped_weapon,
		GameState.equipped_armor + "  •  " + GameState.equipped_relic,
		ability_summary,
		GameState.get_boss_rank_progress(),
		GameState.BOSS_NAMES.size(),
		GameState.get_quest_status_text("forest_patrol") if GameState.get_quest_state("forest_patrol") != "not_started" else "Sem missão ativa",
		next_boss_text
	]

func _close_pause_menu() -> void:
	pause_open = false
	pause_panel.visible = false
	get_tree().paused = false

func _return_to_checkpoint() -> void:
	get_tree().paused = false
	GameState.set_transition_spawn(GameState.checkpoint_position)
	var result := get_tree().change_scene_to_file(GameState.checkpoint_scene_path)
	if result != OK:
		push_warning("Não foi possível retornar ao último santuário: %s" % error_string(result))
		get_tree().paused = true

func _process(delta: float) -> void:
	_update_boss_panel(delta)
	if Input.is_action_just_pressed("pause_menu"):
		if pause_open:
			_close_pause_menu()
		else:
			_open_pause_menu()
		return
	if pause_open:
		return
	if Input.is_action_just_pressed("world_map"):
		map_panel.visible = not map_panel.visible
		if map_panel.visible:
			refresh_map()

func refresh_map() -> void:
	if is_instance_valid(map_text):
		map_text.text = GameState.get_map_status_text()
	if is_instance_valid(map_canvas):
		map_canvas.queue_redraw()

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
	weapon_label.text = "ARMA  %s   •   ARMADURA  %s   •   RELÍQUIA  %s" % [GameState.equipped_weapon, GameState.equipped_armor, GameState.equipped_relic]
	health_bar.max_value = GameState.get_effective_max_health()
	health_bar.value = GameState.current_health
	xp_bar.max_value = GameState.experience_to_next
	xp_bar.value = GameState.experience
	mp_bar.max_value = GameState.get_effective_max_mp()
	mp_bar.value = GameState.current_mp
	health_value_label.text = "VIDA  %d / %d" % [GameState.current_health, GameState.get_effective_max_health()]
	xp_value_label.text = "EXP  %d / %d" % [GameState.experience, GameState.experience_to_next]
	mp_value_label.text = "MAGIA  %d / %d" % [GameState.current_mp, GameState.get_effective_max_mp()]
