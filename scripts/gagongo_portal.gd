extends Area2D

@export var required_ability := "dash"
var hint: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	hint = Label.new()
	hint.position = Vector2(-105, -82)
	hint.size = Vector2(220, 36)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color("#f3dfaa"))
	hint.text = "Trilha secreta de Gagongo"
	add_child(hint)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if GameState.has_ability(required_ability):
		get_tree().change_scene_to_file("res://scenes/gagongo_forest.tscn")
	else:
		hint.text = "Selo antigo: obtenha a habilidade Investida."
