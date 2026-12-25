extends Area2D

@export_file("*.tscn") var target_scene := ""
@export var required_boss_id := ""
@export var locked_message := "O caminho ainda está bloqueado."
var transition_started := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if transition_started or not body.is_in_group("player") or target_scene.is_empty():
		return
	if not required_boss_id.is_empty() and not GameState.has_defeated_boss(required_boss_id):
		print(locked_message)
		return
	transition_started = true
	var arrival_x := 120.0 if global_position.x > 900.0 else 1640.0
	GameState.set_transition_spawn(Vector2(arrival_x, 260.0))
	var result := get_tree().change_scene_to_file(target_scene)
	if result != OK:
		GameState.consume_transition_spawn(Vector2(120.0, 260.0))
		transition_started = false
