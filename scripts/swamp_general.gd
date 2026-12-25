extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

const GRAVITY := 1050.0
const MAX_HEALTH := 780
const BOSS_ID := "general_gamba"
var health := MAX_HEALTH
var player: CharacterBody2D
var state := "stalk"
var timer := 0.8
var facing := -1
var damage_cooldown := 0.0
var defeated := false

func _ready() -> void:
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
	damage_cooldown = maxf(0.0, damage_cooldown - delta)
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 1.0 and state in ["stalk", "recover"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"stalk":
			velocity.x = move_toward(velocity.x, facing * 38.0, 120.0 * delta)
			if absf(dx) < 260.0:
				state = "spore_windup"
				timer = 1.0
				velocity.x = 0.0
		"spore_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "spore_burst"
				timer = 0.65
		"spore_burst":
			velocity.x = 0.0
			if absf(dx) < 175.0 and absf(player.global_position.y - global_position.y) <= 72.0 and damage_cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(19)
				damage_cooldown = 1.0
			if timer <= 0.0:
				state = "rush_windup"
				timer = 0.7
		"rush_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "rush"
				timer = 0.8
		"rush":
			velocity.x = move_toward(velocity.x, facing * 310.0, 650.0 * delta)
			if absf(dx) < 90.0 and absf(player.global_position.y - global_position.y) <= 42.0 and damage_cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(25)
				damage_cooldown = 1.0
			if timer <= 0.0:
				state = "recover"
				timer = 1.1
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if timer <= 0.0:
				state = "stalk"
	move_and_slide()
	queue_redraw()

func get_boss_health_data() -> Dictionary:
	return {"id": BOSS_ID, "health": health, "max_health": MAX_HEALTH}

func take_damage(amount: int) -> void:
	if defeated:
		return
	var applied_damage := maxi(1, amount - 3)
	health = maxi(0, health - applied_damage)
	DAMAGE_NUMBER.spawn(self, applied_damage)
	if health <= 0:
		defeated = true
		GameState.register_boss_defeat(BOSS_ID)
		GameState.add_experience(620)
		GameState.add_coins(300)
		GameState.add_item("Insígnia do General Gambá")
		GameState.unlock_ability("swamp_ward")
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-53, -70, 106, 8), Color("#18201d"))
	draw_rect(Rect2(-53, -70, 106.0 * float(health) / MAX_HEALTH, 8), Color("#a8b45e"))
	if state == "spore_windup":
		draw_circle(Vector2(0, -82), 25, Color(0.55, 0.78, 0.43, 0.28))
	elif state == "spore_burst":
		draw_circle(Vector2(0, 8), 80, Color(0.57, 0.78, 0.39, 0.23))
	elif state == "rush_windup":
		draw_rect(Rect2(-22, -82, 44, 5), Color("#e5c36d"))
