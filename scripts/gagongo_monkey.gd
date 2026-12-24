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

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("gagongo_monkeys")
	player = get_tree().get_first_node_in_group("player") as Node2D
	sprite.modulate = body_color
	sprite.scale = body_scale
	var hitbox := RectangleShape2D.new()
	hitbox.size = Vector2(20.0 * body_scale.x, 28.0 * body_scale.y)
	collision.shape = hitbox
	collision.position.y = -14.0 * body_scale.y
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_flash = maxf(0.0, hurt_flash - delta)
	sprite.modulate = Color("#fff0d9") if hurt_flash > 0.0 else body_color
	var direction := signf(player.global_position.x - global_position.x)
	velocity.x = direction * speed
	if absf(player.global_position.x - global_position.x) < 34.0 and absf(player.global_position.y - global_position.y) < 38.0 and attack_cooldown <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(damage)
		attack_cooldown = 1.05
	move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	hurt_flash = 0.12
	if health <= 0:
		defeated.emit(self)
		queue_free()

func _draw() -> void:
	# Acessórios em blocos para diferenciar cada rival sem perder a leitura pixel art.
	if monkey_name == "Rafa":
		draw_rect(Rect2(-8, -20, 16, 7), Color("#e0b28a"))
	elif monkey_name == "Andrey":
		draw_rect(Rect2(-18, -22, 7, 11), Color("#3b281f"))
		draw_rect(Rect2(11, -22, 7, 11), Color("#3b281f"))
	elif special_style == "goalie":
		draw_rect(Rect2(-19, -26, 7, 10), Color("#4b83b3"))
		draw_rect(Rect2(12, -26, 7, 10), Color("#4b83b3"))
	elif special_style == "cowboy":
		draw_rect(Rect2(-14, -51, 28, 4), Color("#59391f"))
		draw_rect(Rect2(-8, -59, 16, 9), Color("#96602e"))
		draw_rect(Rect2(-5, -56, 10, 2), Color("#d5b05c"))
	elif special_style == "military":
		draw_rect(Rect2(-13, -51, 26, 6), Color("#3e563b"))
		draw_rect(Rect2(-4, -49, 8, 3), Color("#d3b45d"))
	elif special_style == "bald":
		draw_rect(Rect2(-8, -52, 16, 4), Color("#d6b18c"))
	elif special_style == "long_hair":
		draw_rect(Rect2(-17, -42, 5, 35), Color("#241b18"))
		draw_rect(Rect2(12, -42, 5, 35), Color("#241b18"))
	elif special_style == "trickster":
		draw_rect(Rect2(-12, -28, 24, 4), Color("#b62f3c"))
		draw_rect(Rect2(8, -32, 5, 9), Color("#e0bd52"))
	elif special_style == "gold":
		draw_rect(Rect2(-7, -47, 14, 4), Color("#f5d76b"))
	if monkey_name == "KK":
		draw_rect(Rect2(-8, -34, 5, 4), Color("#211916"))
		draw_rect(Rect2(4, -31, 5, 4), Color("#211916"))
		draw_rect(Rect2(-2, -23, 5, 3), Color("#c65b68"))
