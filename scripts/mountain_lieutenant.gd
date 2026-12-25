extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

const GRAVITY := 1050.0
const MAX_HEALTH := 420
const BOSS_ID := "lieutenant_gamba"

var health := MAX_HEALTH
var player: CharacterBody2D
var state := "approach"
var timer := 0.0
var facing := -1
var hit_cooldown := 0.0
var defeated_once := false
var visual_clock := 0.0
var sprite: Sprite2D

func _ready() -> void:
	sprite = get_node_or_null("Sprite2D") as Sprite2D
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	queue_redraw()

func _physics_process(delta: float) -> void:
	if defeated_once:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player == null:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	timer -= delta
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 290.0 and state == "approach":
		velocity.x = move_toward(velocity.x, 0.0, 220.0 * delta)
		move_and_slide()
		return
	if absf(dx) > 1.0 and state in ["approach", "recover"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"approach":
			velocity.x = move_toward(velocity.x, facing * 52.0, 220.0 * delta)
			if absf(dx) < 145.0:
				state = "leap_windup"
				timer = 0.7
				velocity.x = 0.0
		"leap_windup":
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			if timer <= 0.0:
				state = "leap"
				velocity.y = -390.0
				velocity.x = facing * 105.0
				timer = 0.85
		"leap":
			velocity.x = move_toward(velocity.x, facing * 55.0, 90.0 * delta)
			if is_on_floor() and timer < 0.65:
				state = "impact"
				timer = 0.42
				velocity.x = 0.0
		"impact":
			velocity.x = 0.0
			if absf(dx) < 78.0 and absf(player.global_position.y - global_position.y) <= 54.0 and hit_cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(22)
				hit_cooldown = 1.1
			if timer <= 0.0:
				state = "recover"
				timer = 0.85
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			if timer <= 0.0:
				state = "approach"
	move_and_slide()
	_update_boss_visual(delta)
	queue_redraw()

func _update_boss_visual(delta: float) -> void:
	if sprite == null:
		return
	visual_clock += delta
	sprite.flip_h = facing > 0
	var target_scale := Vector2(1.25, 1.25)
	var target_position := Vector2(0.0, -7.0)
	match state:
		"approach":
			var gait := sin(visual_clock * 10.0)
			target_position.y += absf(gait) * -2.0
			target_scale.y += absf(gait) * 0.035
		"leap_windup":
			target_position.y += 4.0
			target_scale = Vector2(1.36, 1.08)
		"leap":
			target_position.y -= 3.0
			target_scale = Vector2(1.12, 1.42)
		"impact":
			target_position.y += 2.0
			target_scale = Vector2(1.48, 0.82)
		"recover":
			target_position.y -= 1.0
			target_scale = Vector2(1.08, 1.12)
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 12.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 10.0))

func get_boss_health_data() -> Dictionary:
	return {"id": BOSS_ID, "health": health, "max_health": MAX_HEALTH}

func take_damage(amount: int) -> void:
	if defeated_once:
		return
	var applied_damage := maxi(0, amount)
	health = maxi(0, health - applied_damage)
	DAMAGE_NUMBER.spawn(self, applied_damage)
	if health <= 0:
		defeated_once = true
		GameState.register_boss_defeat(BOSS_ID)
		GameState.add_experience(300)
		GameState.add_coins(145)
		GameState.add_item("Medalha do Tenente Gambá")
		GameState.unlock_ability("mountain_breaker")
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var width := 82.0
	draw_rect(Rect2(-width / 2.0, -61.0, width, 7.0), Color("#241d20"))
	draw_rect(Rect2(-width / 2.0, -61.0, width * float(health) / float(MAX_HEALTH), 7.0), Color("#c65355"))
	if state == "leap_windup":
		draw_arc(Vector2(0, 4), 38.0, PI, TAU, 24, Color("#f0c86d"), 2.5)
		draw_line(Vector2(-28, -65), Vector2(28, -65), Color("#e4b45f"), 2.0)
	if state == "leap":
		draw_line(Vector2(-22, 8), Vector2(22, 8), Color(0.76, 0.86, 0.94, 0.5), 2.0)
	if state == "impact":
		var pulse := 1.0 + sin(visual_clock * 22.0) * 0.12
		draw_arc(Vector2(0, 5), 29.0 * pulse, PI, TAU, 28, Color(0.86, 0.68, 0.35, 0.72), 3.0)
		draw_line(Vector2(-43, 9), Vector2(-25, 3), Color("#d9b56b"), 2.0)
		draw_line(Vector2(25, 3), Vector2(43, 9), Color("#d9b56b"), 2.0)
