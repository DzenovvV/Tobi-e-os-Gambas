extends Area2D

@export_file("*.tscn") var target_scene := ""
@export var destination_label := "próxima região"
var transition_started := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if transition_started or not body.is_in_group("player") or target_scene.is_empty():
		return
	transition_started = true
	get_tree().change_scene_to_file(target_scene)
