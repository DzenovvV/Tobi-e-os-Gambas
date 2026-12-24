extends Area2D

@export var required_ability := "dash"
var hint: Label
var player_nearby := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	hint = Label.new()
	hint.position = Vector2(-112, -92)
	hint.size = Vector2(224, 40)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color("#f3dfaa"))
	hint.text = "Trilha oculta • E para investigar"
	hint.visible = false
	add_child(hint)

func _process(_delta: float) -> void:
	if not player_nearby or not Input.is_action_just_pressed("interact"):
		return
	if GameState.has_ability(required_ability):
		get_tree().change_scene_to_file("res://scenes/gagongo_forest.tscn")
	else:
		hint.text = "O selo exige a habilidade Investida."

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		hint.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		hint.visible = false

func _draw() -> void:
	# Marco de pedra coberto por raízes, quase escondido na vegetação.
	draw_rect(Rect2(-22, -70, 44, 70), Color("#282d26"))
	draw_rect(Rect2(-17, -65, 34, 65), Color("#65513a"))
	draw_rect(Rect2(-12, -59, 24, 59), Color("#1c2922"))
	draw_rect(Rect2(-25, -75, 50, 8), Color("#8a7048"))
	draw_rect(Rect2(-20, -68, 5, 58), Color("#b09258"))
	draw_rect(Rect2(15, -68, 5, 58), Color("#b09258"))
	draw_rect(Rect2(-7, -48, 14, 4), Color("#d6bd73"))
	draw_rect(Rect2(-3, -44, 6, 22), Color("#9b824a"))
	draw_line(Vector2(-20, -8), Vector2(-31, -28), Color("#3c7042"), 4.0)
	draw_line(Vector2(19, -12), Vector2(29, -34), Color("#3c7042"), 4.0)
	draw_rect(Rect2(-28, -32, 7, 4), Color("#6e8a48"))
	draw_rect(Rect2(22, -38, 8, 4), Color("#6e8a48"))
