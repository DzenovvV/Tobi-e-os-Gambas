extends Area2D

var player_near := false
var dialogue_open := false
var idle_time := 0.0
var base_sprite_position := Vector2.ZERO
var base_sprite_scale := Vector2.ONE
var interaction_hint: Label

@onready var dialogue: PanelContainer = $Dialogue
@onready var label: Label = $Dialogue/DialogueLabel
@onready var character_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	dialogue.visible = false
	if character_sprite != null:
		base_sprite_position = character_sprite.position
		base_sprite_scale = character_sprite.scale
		idle_time = float(get_instance_id() % 100) * 0.11
	_create_interaction_hint()
	_apply_dialogue_style()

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
	label.add_theme_color_override("font_color", Color("#f4ead8"))
	label.add_theme_font_size_override("font_size", 10)

func _process(delta: float) -> void:
	idle_time += delta
	if character_sprite != null:
		character_sprite.position.y = base_sprite_position.y + sin(idle_time * 2.0) * 1.25
		var breath := 1.0 + sin(idle_time) * 0.01
		character_sprite.scale = base_sprite_scale * Vector2(1.0 / breath, breath)
	if player_near and Input.is_action_just_pressed("interact"):
		_toggle_dialogue()
	if not player_near and dialogue_open:
		dialogue_open = false
		dialogue.visible = false

func _toggle_dialogue() -> void:
	dialogue_open = not dialogue_open
	dialogue.visible = dialogue_open
	if not dialogue_open:
		return
	if GameState.has_defeated_boss("commander_gamba"):
		label.text = "A mansão está quieta... mas encontrei cartas sobre um coelho expulso. Ele pode estar por trás de tudo."
	elif GameState.has_defeated_boss("captain_gamba"):
		label.text = "A trilha até a mansão está livre por enquanto. Procure sinais de quem está dando ordens aos gambás."
	else:
		label.text = "Tobi, cuidado com o Comandante. Espere o golpe avançar e aproveite a pausa antes que ele se recomponha."

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		interaction_hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		dialogue_open = false
		dialogue.visible = false
		interaction_hint.visible = false
