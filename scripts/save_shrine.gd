extends Area2D

var player_inside := false
var message_time := 0.0
var status_label: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	status_label = Label.new()
	status_label.position = Vector2(-84, -66)
	status_label.size = Vector2(168, 22)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color("#f0d8a0"))
	status_label.add_theme_color_override("font_outline_color", Color("#17151b"))
	status_label.add_theme_constant_override("outline_size", 3)
	status_label.visible = false
	status_label.z_index = 20
	add_child(status_label)

func _process(delta: float) -> void:
	if message_time > 0.0:
		message_time = maxf(0.0, message_time - delta)
		if message_time <= 0.0:
			status_label.text = "E  •  SALVAR E RESTAURAR"
			status_label.visible = player_inside
	if player_inside and Input.is_action_just_pressed("interact"):
		GameState.current_health = GameState.get_effective_max_health()
		GameState.current_mp = GameState.get_effective_max_mp()
		var current_scene := get_tree().current_scene
		var player := get_tree().get_first_node_in_group("player") as Node2D
		var saved := false
		if current_scene != null and is_instance_valid(player):
			saved = GameState.set_checkpoint(current_scene.scene_file_path, player.global_position)
		GameState.stats_changed.emit()
		status_label.text = "PROGRESSO SALVO" if saved else "FALHA AO SALVAR"
		status_label.visible = true
		message_time = 2.0

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = true
		status_label.text = "E  •  SALVAR E RESTAURAR"
		status_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = false
		message_time = 0.0
		status_label.visible = false

func _draw() -> void:
	draw_rect(Rect2(-13, -28, 26, 28), Color("#252d32"))
	draw_rect(Rect2(-9, -24, 18, 22), Color("#64766c"))
	draw_rect(Rect2(-3, -20, 6, 13), Color("#d8bd78"))
	draw_rect(Rect2(-16, -31, 32, 4), Color("#a58c60"))
