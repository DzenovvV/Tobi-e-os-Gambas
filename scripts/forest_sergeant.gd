extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

const GRAVITY := 950.0
const MAX_HEALTH := 190
const BOSS_ID := "sergeant_gamba"

var health := MAX_HEALTH
var player: CharacterBody2D
var state := "patrol"
var timer := 0.0
var facing := -1
var hit_cooldown := 0.0
var defeated_once := false

func _ready() -> void:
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
	if absf(dx) > 210.0:
		velocity.x = move_toward(velocity.x, 0.0, 180.0 * delta)
		move_and_slide()
		return
	if absf(dx) > 1.0 and state in ["patrol", "recover"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"patrol":
			velocity.x = move_toward(velocity.x, facing * 32.0, 180.0 * delta)
			if absf(dx) < 78.0:
				state = "brace"
				timer = 0.65
				velocity.x = 0.0
		"brace":
			velocity.x = move_toward(velocity.x, 0.0, 260.0 * delta)
			if timer <= 0.0:
				state = "bash"
				timer = 0.28
		"bash":
			velocity.x = facing * 145.0
			if absf(dx) < 34.0 and absf(player.global_position.y - global_position.y) <= 36.0 and hit_cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(13)
				hit_cooldown = 0.85
			if timer <= 0.0:
				state = "recover"
				timer = 0.9
				velocity.x = 0.0
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			if timer <= 0.0:
				state = "patrol"
	move_and_slide()
	queue_redraw()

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
		GameState.add_experience(130)
		GameState.add_coins(55)
		GameState.add_item("Distintivo do Sargento Gambá")
		GameState.unlock_ability("sergeant_badge")
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var width := 64.0
	draw_rect(Rect2(-width / 2.0, -54.0, width, 6.0), Color("#241d20"))
	draw_rect(Rect2(-width / 2.0, -54.0, width * float(health) / float(MAX_HEALTH), 6.0), Color("#c65355"))
	if state == "brace":
		draw_rect(Rect2(-17.0, -62.0, 34.0, 3.0), Color("#e4b45f"))
