extends Area2D

const SERVICE_COST := 30
const HEAL_AMOUNT := 35

var player_nearby := false
var interaction_hint: Label
var feedback_label: Label
var feedback_time := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_create_labels()

func _create_labels() -> void:
	interaction_hint = Label.new()
	interaction_hint.text = "E  •  REFORÇAR"
	interaction_hint.position = Vector2(-58.0, -84.0)
	interaction_hint.size = Vector2(116.0, 20.0)
	interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_hint.add_theme_color_override("font_color", Color("#ffe2a6"))
	interaction_hint.add_theme_color_override("font_shadow_color", Color("#171923"))
	interaction_hint.add_theme_constant_override("shadow_offset_x", 1)
	interaction_hint.add_theme_constant_override("shadow_offset_y", 1)
	interaction_hint.add_theme_font_size_override("font_size", 10)
	interaction_hint.visible = false
	add_child(interaction_hint)
	feedback_label = Label.new()
	feedback_label.position = Vector2(-100.0, -112.0)
	feedback_label.size = Vector2(200.0, 22.0)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.add_theme_color_override("font_color", Color("#f4dfb5"))
	feedback_label.add_theme_font_size_override("font_size", 10)
	feedback_label.visible = false
	add_child(feedback_label)

func _process(delta: float) -> void:
	if feedback_time > 0.0:
		feedback_time = maxf(0.0, feedback_time - delta)
		feedback_label.visible = feedback_time > 0.0
	if player_nearby and Input.is_action_just_pressed("interact"):
		_use_forge()

func _use_forge() -> void:
	var missing_health := GameState.get_effective_max_health() - GameState.current_health
	if missing_health > 0:
		if not GameState.spend_coins(SERVICE_COST):
			_show_feedback("São necessárias 30 moedas.")
			return
		var restored := mini(HEAL_AMOUNT, missing_health)
		GameState.heal(restored)
		_show_feedback("Forja restauradora: +%d VIDA" % restored)
		return
	var weapon_id := _get_equipped_weapon_id()
	var weapon_level := GameState.get_weapon_upgrade_level(weapon_id)
	if weapon_level >= 3:
		_show_feedback("Esta arma alcançou o tempero máximo.")
		return
	var upgrade_cost := GameState.get_weapon_upgrade_cost(weapon_id)
	if GameState.coins < upgrade_cost:
		_show_feedback("Temperar exige %d moedas." % upgrade_cost)
		return
	if GameState.temper_equipped_weapon():
		_show_feedback("Arma temperada: +3 DANO • NÍVEL %d/3" % (weapon_level + 1))
	else:
		_show_feedback("Não foi possível temperar esta arma.")

func _get_equipped_weapon_id() -> String:
	for weapon_id in GameState.owned_weapons:
		if str(GameState.weapon_data[weapon_id]["name"]) == GameState.equipped_weapon:
			return weapon_id
	return "rusted_sword"

func _show_feedback(message: String) -> void:
	feedback_label.text = message
	feedback_label.visible = true
	feedback_time = 2.8

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_hint.visible = false
		feedback_label.visible = false
		feedback_time = 0.0
