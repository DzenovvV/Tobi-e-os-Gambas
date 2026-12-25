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
var spore_lanes: Array[Vector2] = []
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
				_mark_spore_lanes()
				velocity.x = 0.0
		"spore_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "spore_burst"
				timer = 0.65
		"spore_burst":
			velocity.x = 0.0
			var player_local := to_local(player.global_position)
			if absf(player_local.y - 8.0) <= 72.0 and damage_cooldown <= 0.0:
				for lane in spore_lanes:
					if absf(player_local.x - lane.x) <= 34.0:
						if player.has_method("take_damage"):
							player.take_damage(19)
						damage_cooldown = 1.0
						break
			if timer <= 0.0:
				spore_lanes.clear()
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
	_update_boss_visual(delta)
	queue_redraw()

func _mark_spore_lanes() -> void:
	if player == null or not is_instance_valid(player):
		return
	var predicted_x := clampf(player.global_position.x - global_position.x, -230.0, 230.0)
	spore_lanes = [Vector2(predicted_x, 8.0), Vector2(predicted_x - 72.0, 8.0), Vector2(predicted_x + 72.0, 8.0)]

func _update_boss_visual(delta: float) -> void:
	if sprite == null:
		return
	visual_clock += delta
	sprite.flip_h = facing > 0
	var target_scale := Vector2(1.5, 1.5)
	var target_position := Vector2(0.0, -10.0)
	match state:
		"stalk":
			target_position.y += sin(visual_clock * 5.0) * 1.5
		"spore_windup":
			target_scale = Vector2(1.62, 1.32)
			target_position.y += 3.0
		"spore_burst":
			var pulse := sin(visual_clock * 18.0) * 0.04
			target_scale = Vector2(1.55 + pulse, 1.45 - pulse)
		"rush_windup":
			target_scale = Vector2(1.68, 1.22)
			target_position.x = -facing * 3.0
		"rush":
			target_scale = Vector2(1.72, 1.28)
		"recover":
			target_scale = Vector2(1.35, 1.58)
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 10.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 9.0))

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
		var pulse := 1.0 + sin(visual_clock * 12.0) * 0.15
		draw_circle(Vector2(0, -82), 25.0 * pulse, Color(0.55, 0.78, 0.43, 0.28))
		draw_arc(Vector2(0, -20), 38.0, PI, TAU, 24, Color("#b8c77c"), 2.5)
		for lane in spore_lanes:
			draw_arc(lane, 34.0, 0.0, TAU, 24, Color(0.72, 0.9, 0.48, 0.65), 2.0)
			draw_line(lane + Vector2(-24, 0), lane + Vector2(24, 0), Color(0.72, 0.9, 0.48, 0.45), 2.0)
	elif state == "spore_burst":
		for lane in spore_lanes:
			draw_circle(lane, 34.0, Color(0.57, 0.78, 0.39, 0.23))
			draw_arc(lane, 34.0, 0.0, TAU, 24, Color(0.72, 0.9, 0.48, 0.72), 3.0)
			draw_circle(lane + Vector2(0, -8), 8.0, Color(0.8, 0.92, 0.52, 0.5))
	elif state == "rush_windup":
		draw_rect(Rect2(-22, -82, 44, 5), Color("#e5c36d"))
		draw_line(Vector2(facing * 18, -30), Vector2(facing * 90, -30), Color("#d4b65e"), 3.0)
