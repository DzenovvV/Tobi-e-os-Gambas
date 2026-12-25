extends Area2D

@export_file("*.tscn") var target_scene := ""
@export var arrival_position := Vector2(120.0, 260.0)
@export var prompt_text := "E  •  ENTRAR"

var player_nearby := false
var transition_started := false
var interaction_hint: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_create_interaction_hint()

func _create_interaction_hint() -> void:
	interaction_hint = Label.new()
	interaction_hint.text = prompt_text
	interaction_hint.position = Vector2(-52.0, -88.0)
	interaction_hint.size = Vector2(104.0, 20.0)
	interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	interaction_hint.add_theme_color_override("font_color", Color("#ffe2a6"))
	interaction_hint.add_theme_color_override("font_shadow_color", Color("#171923"))
	interaction_hint.add_theme_constant_override("shadow_offset_x", 1)
	interaction_hint.add_theme_constant_override("shadow_offset_y", 1)
	interaction_hint.add_theme_font_size_override("font_size", 10)
	interaction_hint.visible = false
	add_child(interaction_hint)

func _process(_delta: float) -> void:
	if player_nearby and not transition_started and Input.is_action_just_pressed("interact"):
		_enter_destination()

func _enter_destination() -> void:
	if transition_started or target_scene.is_empty():
		return
	transition_started = true
	GameState.set_transition_spawn(arrival_position)
	var result := get_tree().change_scene_to_file(target_scene)
	if result != OK:
		GameState.consume_transition_spawn(Vector2(120.0, 260.0))
		transition_started = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_hint.visible = false
