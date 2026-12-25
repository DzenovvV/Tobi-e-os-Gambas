extends Area2D
## Hidden archive entrance: the manor seal reveals the passage after the commander falls.
@export_file("*.tscn") var target_scene := "res://scenes/manor_archive.tscn"
@export var arrival_position := Vector2(160.0, 260.0)

var player_nearby := false
var transition_started := false
var interaction_hint: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	interaction_hint = Label.new()
	interaction_hint.text = "E  •  ABRIR ARQUIVO"
	interaction_hint.position = Vector2(-66.0, -86.0)
	interaction_hint.size = Vector2(132.0, 20.0)
	interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_hint.add_theme_color_override("font_color", Color("#c8e8f1"))
	interaction_hint.add_theme_color_override("font_shadow_color", Color("#10131d"))
	interaction_hint.add_theme_constant_override("shadow_offset_x", 1)
	interaction_hint.add_theme_constant_override("shadow_offset_y", 1)
	interaction_hint.add_theme_font_size_override("font_size", 9)
	interaction_hint.visible = false
	add_child(interaction_hint)
	GameState.inventory_changed.connect(_refresh_hint)
	GameState.stats_changed.connect(_refresh_hint)
	_refresh_hint()

func _process(_delta: float) -> void:
	if player_nearby and _is_unlocked() and not transition_started and Input.is_action_just_pressed("interact"):
		_enter_archive()

func _is_unlocked() -> bool:
	return GameState.has_defeated_boss("commander_gamba") and GameState.has_ability("manor_seal")

func _refresh_hint() -> void:
	if is_instance_valid(interaction_hint):
		interaction_hint.visible = player_nearby and _is_unlocked()

func _enter_archive() -> void:
	if transition_started or not _is_unlocked():
		return
	transition_started = true
	GameState.set_transition_spawn(arrival_position)
	var result := get_tree().change_scene_to_file(target_scene)
	if result != OK:
		GameState.consume_transition_spawn(Vector2(160.0, 260.0))
		transition_started = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		_refresh_hint()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		_refresh_hint()
