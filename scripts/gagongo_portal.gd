extends Area2D

@export var required_ability := "dash"
var hint: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if GameState.has_ability(required_ability):
		get_tree().change_scene_to_file("res://scenes/gagongo_forest.tscn")
	else:
		if hint:
			hint.text = "Um selo antigo bloqueia a trilha. Desbloqueie a habilidade Investida."
