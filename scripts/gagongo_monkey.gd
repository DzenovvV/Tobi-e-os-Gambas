extends CharacterBody2D

signal defeated(enemy: Node)

@export var monkey_name := "Rafa"
@export var body_color := Color("#a66a42")
@export var body_scale := Vector2.ONE
@export var speed := 58.0
@export var health := 42
@export var damage := 8
@export var special_style := "normal"

var player: Node2D
var attack_cooldown := 0.0
var hurt_flash := 0.0

func _ready() -> void:
	add_to_group("gagongo_monkeys")
	player = get_tree().get_first_node_in_group("player") as Node2D
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_flash = maxf(0.0, hurt_flash - delta)
	var direction := signf(player.global_position.x - global_position.x)
	velocity.x = direction * speed
	if absf(player.global_position.x - global_position.x) < 34.0 and absf(player.global_position.y - global_position.y) < 38.0 and attack_cooldown <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(damage)
		attack_cooldown = 1.05
	move_and_slide()
	queue_redraw()

func take_damage(amount: int) -> void:
	health -= amount
	hurt_flash = 0.12
	if health <= 0:
		defeated.emit(self)
		queue_free()

func _draw() -> void:
	var fur := Color("#fff0d9") if hurt_flash > 0.0 else body_color
	var s := body_scale
	draw_circle(Vector2(0, -17), 9.0 * s.x, fur)
	draw_circle(Vector2(-7 * s.x, -25 * s.y), 4.0 * s.x, fur)
	draw_circle(Vector2(7 * s.x, -25 * s.y), 4.0 * s.x, fur)
	draw_circle(Vector2(0, -16), 3.0, Color("#d99a78"))
	draw_circle(Vector2(-3, -19), 1.2, Color("#201b19"))
	draw_circle(Vector2(3, -19), 1.2, Color("#201b19"))
	if monkey_name == "Rafa":
		draw_circle(Vector2(0, -2), 10.0 * s.x, fur)
	elif monkey_name == "Andrey":
		draw_circle(Vector2(0, -2), 11.0 * s.x, fur)
		for spike in range(7):
			var angle := TAU * float(spike) / 7.0
			draw_line(Vector2(cos(angle) * 9.0, -2 + sin(angle) * 9.0), Vector2(cos(angle) * 14.0, -2 + sin(angle) * 14.0), fur, 3.0)
	else:
		draw_rect(Rect2(-7 * s.x, -10 * s.y, 14 * s.x, 17 * s.y), fur)
	draw_line(Vector2(-4, 5), Vector2(-6, 11), Color("#34251f"), 2.0)
	draw_line(Vector2(4, 5), Vector2(6, 11), Color("#34251f"), 2.0)
	if special_style == "cowboy":
		draw_rect(Rect2(-11, -31, 22, 3), Color("#6b4525"))
		draw_rect(Rect2(-6, -39, 12, 8), Color("#8b5b2c"))
	elif special_style == "military":
		draw_rect(Rect2(-10, -30, 20, 5), Color("#4d6545"))
	elif special_style == "bald":
		draw_arc(Vector2(0, -19), 8, PI, TAU, 12, Color("#76523c"), 2)
	elif special_style == "long_hair":
		draw_rect(Rect2(-11, -25, 4, 24), fur)
		draw_rect(Rect2(7, -25, 4, 24), fur)
	elif special_style == "gold":
		draw_circle(Vector2(0, -17), 10, Color("#e4bd42"))
	elif special_style == "trickster":
		draw_line(Vector2(-10, -12), Vector2(10, -12), Color("#b12e36"), 2)
	elif special_style == "goalie":
		draw_circle(Vector2(0, -17), 12, Color("#547b9e"), false, 2)
	if monkey_name == "KK":
		draw_circle(Vector2(-3, -19), 1.5, Color("#201b19"))
		draw_circle(Vector2(5, -17), 1.5, Color("#201b19"))
		draw_circle(Vector2(1, -10), 2.0, Color("#c65b68"))
