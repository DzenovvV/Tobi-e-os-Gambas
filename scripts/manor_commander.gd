extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

const GRAVITY := 1050.0
const MAX_HEALTH := 620
const BOSS_ID := "commander_gamba"
var health := MAX_HEALTH
var player: CharacterBody2D
var state := "guard"
var timer := 1.0
var facing := -1
var attack_cooldown := 0.0
var defeated := false
var visual_clock := 0.0
var sprite: Sprite2D

func _ready() -> void:
	sprite = get_node_or_null("Sprite2D") as Sprite2D
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	queue_redraw()

func _physics_process(delta: float) -> void:
	if defeated:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player == null:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	timer -= delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 1.0 and state in ["guard"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"guard":
			velocity.x = move_toward(velocity.x, 0.0, 350.0 * delta)
			if absf(dx) < 300.0 and timer <= 0.0:
				state = "signal"
				timer = 0.85
		"signal":
			velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
			if timer <= 0.0:
				state = "sweep"
				timer = 0.55
		"sweep":
			velocity.x = move_toward(velocity.x, facing * 260.0, 700.0 * delta)
			if absf(dx) < 92.0 and absf(player.global_position.y - global_position.y) <= 42.0 and attack_cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(26)
				attack_cooldown = 1.0
			if timer <= 0.0:
				state = "retreat"
				timer = 0.8
				velocity.x = -facing * 145.0
		"retreat":
			velocity.x = move_toward(velocity.x, 0.0, 450.0 * delta)
			if timer <= 0.0:
				state = "guard"
				timer = 0.65
	move_and_slide()
	_update_boss_visual(delta)
	queue_redraw()

func _update_boss_visual(delta: float) -> void:
	if sprite == null:
		return
	visual_clock += delta
	sprite.flip_h = facing > 0
	var target_scale := Vector2(1.45, 1.45)
	var target_position := Vector2(0.0, -9.0)
	var target_rotation := 0.0
	match state:
		"guard":
			target_position.y += sin(visual_clock * 3.0) * 1.2
		"signal":
			target_scale = Vector2(1.58, 1.28)
			target_position.y += 3.0
			target_rotation = -facing * 0.035
		"sweep":
			target_scale = Vector2(1.62, 1.32)
			target_rotation = facing * 0.10
		"retreat":
			target_scale = Vector2(1.28, 1.52)
			target_position.x = -facing * 3.0
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 11.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 9.0))
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 10.0))

func get_boss_health_data() -> Dictionary:
	return {"id": BOSS_ID, "health": health, "max_health": MAX_HEALTH}

func calculate_guarded_damage(amount: int, attacker_is_front: bool) -> int:
	if attacker_is_front:
		return maxi(1, roundi(float(amount) * 0.42))
	return maxi(1, amount - 2)

func take_damage(amount: int) -> void:
	if defeated:
		return
	var attacker_is_front := false
	if player != null and is_instance_valid(player):
		attacker_is_front = (player.global_position.x - global_position.x) * float(facing) >= 0.0
	var reduced := calculate_guarded_damage(amount, attacker_is_front)
	health = maxi(0, health - reduced)
	DAMAGE_NUMBER.spawn(self, reduced)
	if health <= 0:
		defeated = true
		GameState.register_boss_defeat(BOSS_ID)
		GameState.add_experience(460)
		GameState.add_coins(220)
		GameState.add_item("Medalha do Comandante Gambá")
		GameState.unlock_ability("manor_seal")
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-48, -66, 96, 7), Color("#201923"))
	draw_rect(Rect2(-48, -66, 96.0 * float(health) / MAX_HEALTH, 7), Color("#c45b61"))
	if state == "guard":
		draw_arc(Vector2(facing * 15.0, -27.0), 34.0, -0.9 if facing > 0 else PI - 0.9, 0.9 if facing > 0 else PI + 0.9, 18, Color(0.72, 0.79, 0.88, 0.62), 3.0)
		draw_line(Vector2(facing * 13.0, -25.0), Vector2(facing * 39.0, -25.0), Color("#d5c18c"), 2.0)
	if state == "signal":
		var pulse := 1.0 + sin(visual_clock * 16.0) * 0.12
		draw_arc(Vector2(0, -43), 31.0 * pulse, PI, TAU, 24, Color("#e9bd73"), 2.5)
		draw_circle(Vector2(0, -82), 17, Color(0.83, 0.57, 0.38, 0.3))
	if state == "sweep":
		var telegraph_color := Color("#f2c477", 0.92)
		draw_line(Vector2(facing * 12.0, -31.0), Vector2(facing * 82.0, -31.0), telegraph_color, 3.0)
		draw_line(Vector2(facing * 82.0, -31.0), Vector2(facing * 70.0, -38.0), telegraph_color, 2.0)
		draw_line(Vector2(facing * 82.0, -31.0), Vector2(facing * 70.0, -24.0), telegraph_color, 2.0)
