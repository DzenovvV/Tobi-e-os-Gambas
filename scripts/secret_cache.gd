extends Area2D
## One-time cache tucked beneath the old roots at the edge of the village.
@export var secret_id := "village_root_cache"
@export var coin_reward := 45
@export var experience_reward := 55
@export var required_ability := "dash"
var player_nearby := false
var pulse_time := 0.0
var hint: Label

func _ready() -> void:
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	hint = Label.new()
	hint.text = "E  •  INVESTIGAR"
	hint.position = Vector2(-49, -39)
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color("#ffe3a0"))
	hint.add_theme_color_override("font_outline_color", Color("#211b27"))
	hint.add_theme_constant_override("outline_size", 3)
	hint.visible = false
	add_child(hint)
	GameState.ability_unlocked.connect(_on_ability_unlocked)
	if GameState.has_discovered_secret(secret_id):
		queue_free()

func _process(delta: float) -> void:
	pulse_time += delta
	queue_redraw()
	if player_nearby and GameState.has_ability(required_ability) and Input.is_action_just_pressed("interact"):
		_investigate()

func _draw() -> void:
	if GameState.has_discovered_secret(secret_id):
		return
	var glow := 0.35 + 0.18 * (0.5 + 0.5 * sin(pulse_time * 2.8))
	draw_circle(Vector2(0, -3), 17.0, Color(0.72, 0.52, 0.25, glow * 0.22))
	draw_rect(Rect2(-12, -8, 24, 15), Color("#49352d"))
	draw_rect(Rect2(-10, -11, 20, 5), Color("#9b7044"))
	draw_rect(Rect2(-12, -3, 24, 3), Color("#c29a58"))
	draw_rect(Rect2(-3, -7, 6, 9), Color("#e5c879"))
	draw_rect(Rect2(-1, -6, 2, 5), Color("#49352d"))
	draw_line(Vector2(-15, 7), Vector2(15, 7), Color("#211f29"), 2.0)

func _on_ability_unlocked(ability_id: String) -> void:
	if ability_id == required_ability:
		_refresh_hint()

func _refresh_hint() -> void:
	if is_instance_valid(hint):
		hint.visible = player_nearby and GameState.has_ability(required_ability) and not GameState.has_discovered_secret(secret_id)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_nearby = true
	_refresh_hint()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_nearby = false
	hint.visible = false

func _investigate() -> void:
	if not GameState.has_ability(required_ability):
		return
	if GameState.discover_secret(secret_id, coin_reward, experience_reward):
		hint.visible = false
		queue_free()
