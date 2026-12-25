extends Area2D

var player_inside := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact"):
		GameState.current_health = GameState.get_effective_max_health()
		GameState.save_game()
		GameState.stats_changed.emit()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = false

func _draw() -> void:
	draw_rect(Rect2(-13, -28, 26, 28), Color("#252d32"))
	draw_rect(Rect2(-9, -24, 18, 22), Color("#64766c"))
	draw_rect(Rect2(-3, -20, 6, 13), Color("#d8bd78"))
	draw_rect(Rect2(-16, -31, 32, 4), Color("#a58c60"))
