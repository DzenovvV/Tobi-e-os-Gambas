extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

signal defeated_boss

const GRAVITY := 1050.0
const MAX_HEALTH := 1800
const BOSS_ID := "exiled_rabbit"
var health := MAX_HEALTH
var player: CharacterBody2D
var state := "intro"
var timer := 4.5
var cooldown := 0.0
var facing := -1
var phase := 1
var defeated := false

func _ready() -> void:
	add_to_group("boss")
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D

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
	cooldown = maxf(0.0, cooldown - delta)
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 1.0 and state in ["stalk", "recover"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"intro":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "stalk"
				timer = 0.8
		"stalk":
			velocity.x = move_toward(velocity.x, facing * (65.0 + phase * 18.0), 300.0 * delta)
			if absf(dx) < 220.0:
				state = "sigil_windup"
				timer = 0.85 if phase == 1 else 0.62
				velocity.x = 0.0
		"sigil_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "sigil_burst"
				timer = 0.42
		"sigil_burst":
			velocity.x = 0.0
			if absf(dx) < (185.0 if phase == 1 else 230.0) and absf(player.global_position.y - global_position.y) <= 78.0 and cooldown <= 0.0:
				_damage_player(22 if phase == 1 else 30)
				cooldown = 0.8
			if timer <= 0.0:
				state = "shadow_dash"
				timer = 0.55
		"shadow_dash":
			velocity.x = facing * (300.0 if phase == 1 else 390.0)
			if absf(dx) < 92.0 and absf(player.global_position.y - global_position.y) <= 44.0 and cooldown <= 0.0:
				_damage_player(25 if phase == 1 else 34)
				cooldown = 0.85
			if timer <= 0.0:
				state = "recover"
				timer = 0.9 if phase == 1 else 0.65
				velocity.x = 0.0
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 650.0 * delta)
			if timer <= 0.0:
				if phase == 2:
					state = "sigil_windup"
					timer = 0.55
				else:
					state = "stalk"
					timer = 0.8
	move_and_slide()
	queue_redraw()

func _damage_player(amount: int) -> void:
	if player != null and player.has_method("take_damage"):
		player.take_damage(amount)

func get_boss_health_data() -> Dictionary:
	return {"id": BOSS_ID, "health": health, "max_health": MAX_HEALTH}

func take_damage(amount: int) -> void:
	if defeated:
		return
	var applied_damage := maxi(1, amount - 6)
	health = maxi(0, health - applied_damage)
	DAMAGE_NUMBER.spawn(self, applied_damage, phase == 2)
	if health <= MAX_HEALTH / 2:
		phase = 2
	if health <= 0:
		defeated = true
		velocity = Vector2.ZERO
		GameState.register_boss_defeat(BOSS_ID)
		GameState.add_experience(1800)
		GameState.add_coins(900)
		GameState.add_item("Selo do Exílio")
		GameState.unlock_ability("shadow_step")
		GameState.complete_game()
		defeated_boss.emit()
		queue_redraw()
	else:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-70, -91, 140, 10), Color("#17131c"))
	draw_rect(Rect2(-70, -91, 140.0 * float(health) / MAX_HEALTH, 10), Color("#bd526b"))
	if state == "sigil_windup":
		draw_circle(Vector2(0, -24), 46.0 + float(phase * 8), Color(0.65, 0.25, 0.78, 0.3))
	elif state == "sigil_burst":
		draw_circle(Vector2(0, -24), 135.0 if phase == 1 else 175.0, Color(0.72, 0.22, 0.66, 0.22))
	elif state == "shadow_dash":
		draw_rect(Rect2(-82, -62, 164, 8), Color(0.72, 0.28, 0.55, 0.45))
