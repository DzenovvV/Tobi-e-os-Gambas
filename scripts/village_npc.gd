extends Area2D

@export var npc_name := "Laika"
@export_multiline var greeting := "A trilha da floresta está perigosa. Os gambás estão impedindo a passagem."
@export var quest_id := "forest_patrol"
@export var idle_bob_height := 1.5
@export var idle_bob_speed := 2.2

var player_nearby := false
var message_time := 0.0
var idle_time := 0.0
var base_sprite_y := 0.0
var base_sprite_scale := Vector2.ONE
var interaction_hint: Label

@onready var dialogue: PanelContainer = $Dialogue
@onready var dialogue_label: Label = $Dialogue/DialogueLabel
@onready var character_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	dialogue.visible = false
	if character_sprite != null:
		base_sprite_y = character_sprite.position.y
		base_sprite_scale = character_sprite.scale
		idle_time = float(get_instance_id() % 100) * 0.13
	_create_interaction_hint()
	_apply_dialogue_style()
	if not quest_id.is_empty():
		GameState.quest_changed.connect(_on_quest_changed)

func _create_interaction_hint() -> void:
	interaction_hint = Label.new()
	interaction_hint.text = "E  •  CONVERSAR"
	interaction_hint.position = Vector2(-47.0, -69.0)
	interaction_hint.size = Vector2(110.0, 18.0)
	interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	interaction_hint.add_theme_color_override("font_color", Color("#ffe2a6"))
	interaction_hint.add_theme_color_override("font_shadow_color", Color("#171923"))
	interaction_hint.add_theme_constant_override("shadow_offset_x", 1)
	interaction_hint.add_theme_constant_override("shadow_offset_y", 1)
	interaction_hint.add_theme_font_size_override("font_size", 9)
	interaction_hint.visible = false
	add_child(interaction_hint)

func _process(delta: float) -> void:
	idle_time += delta
	if character_sprite != null:
		var bob := sin(idle_time * idle_bob_speed) * idle_bob_height
		character_sprite.position.y = base_sprite_y + bob
		var breath := 1.0 + sin(idle_time * idle_bob_speed * 0.5) * 0.012
		character_sprite.scale = base_sprite_scale * Vector2(1.0 / breath, breath)
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			dialogue.visible = false
	if player_nearby and Input.is_action_just_pressed("interact"):
		_interact()

func _apply_dialogue_style() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#171923")
	panel_style.border_color = Color("#c69b59")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 9.0
	panel_style.content_margin_right = 9.0
	panel_style.content_margin_top = 7.0
	panel_style.content_margin_bottom = 7.0
	dialogue.add_theme_stylebox_override("panel", panel_style)
	dialogue_label.add_theme_color_override("font_color", Color("#f4ead8"))
	dialogue_label.add_theme_font_size_override("font_size", 10)

func _interact() -> void:
	if quest_id.is_empty():
		_show_message(npc_name + ": " + greeting)
		return
	var state: String = GameState.get_quest_state(quest_id)
	if state == "not_started":
		GameState.start_quest(quest_id)
		_show_message(npc_name + ": " + greeting + "\nDerrote 3 gambás na Floresta Sombria e volte aqui.")
	elif state == "active":
		var progress: int = GameState.get_quest_progress(quest_id)
		_show_message(npc_name + ": Você já derrotou %d de 3 gambás. Continue protegendo a trilha." % progress)
	elif state == "ready":
		GameState.complete_quest(quest_id)
		_show_message(npc_name + ": Excelente trabalho, Tobi! A vila está em dívida com você.")
	else:
		_show_message(npc_name + ": Obrigada por ajudar a proteger nossa vila.")

func _show_message(message: String) -> void:
	dialogue_label.text = message
	dialogue.visible = true
	message_time = 5.5

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_hint.visible = false
		dialogue.visible = false

func _on_quest_changed(_quest_id: String) -> void:
	if _quest_id == quest_id and player_nearby:
		_show_message(npc_name + ": " + GameState.get_quest_status_text(quest_id))
