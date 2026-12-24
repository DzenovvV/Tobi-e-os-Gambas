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
var max_health := 42
var animation_time := 0.0
var name_tag: Label
var dying := false
var death_time := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("gagongo_monkeys")
	player = get_tree().get_first_node_in_group("player") as Node2D
	max_health = health
	name_tag = Label.new()
	name_tag.text = monkey_name
	name_tag.position = Vector2(-38, -72.0 * body_scale.y)
	name_tag.size = Vector2(76, 12)
	name_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_tag.add_theme_font_size_override("font_size", 8)
	name_tag.add_theme_color_override("font_color", Color("#fff0d9"))
	name_tag.add_theme_color_override("font_outline_color", Color("#1b1714"))
	name_tag.add_theme_constant_override("outline_size", 2)
	add_child(name_tag)
	sprite.modulate = body_color
	sprite.scale = body_scale
	var hitbox := RectangleShape2D.new()
	hitbox.size = Vector2(20.0 * body_scale.x, 28.0 * body_scale.y)
	collision.shape = hitbox
	collision.position.y = -14.0 * body_scale.y
	queue_redraw()

func _process(delta: float) -> void:
	animation_time += delta
	if dying:
		death_time += delta
		sprite.rotation = lerpf(sprite.rotation, 1.25, delta * 12.0)
		sprite.position.y -= delta * 38.0
		sprite.modulate.a = maxf(0.0, 1.0 - death_time / 0.22)
		if death_time >= 0.22:
			queue_free()
		return
	var moving := absf(velocity.x) > 8.0
	var bounce := absf(sin(animation_time * 10.0)) * (2.0 if moving else 0.7)
	sprite.position.y = -28.0 - bounce
	sprite.rotation = lerpf(sprite.rotation, signf(velocity.x) * 0.035 if moving else 0.0, delta * 10.0)
	if hurt_flash > 0.0:
		sprite.modulate = Color("#fff0d9")
	else:
		sprite.modulate = body_color

func _physics_process(delta: float) -> void:
	if dying:
		return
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

func take_damage(amount: int) -> void:
	if dying:
		return
	health -= amount
	hurt_flash = 0.12
	queue_redraw()
	if health <= 0:
		dying = true
		velocity = Vector2.ZERO
		collision.set_deferred("disabled", true)
		if is_instance_valid(name_tag):
			name_tag.hide()
		defeated.emit(self)

func _draw() -> void:
	var bar_width := 30.0 * body_scale.x
	draw_rect(Rect2(-bar_width * 0.5, -65.0 * body_scale.y, bar_width, 4), Color("#211b18"))
	draw_rect(Rect2(-bar_width * 0.5 + 1, -64.0 * body_scale.y, (bar_width - 2) * clampf(float(health) / float(max_health), 0.0, 1.0), 2), Color("#d96a55"))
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
