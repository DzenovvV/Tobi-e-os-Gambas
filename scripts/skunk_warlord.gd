extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

const GRAVITY := 1050.0
const MAX_HEALTH := 1250
const BOSS_ID := "warlord_gamba"
var health := MAX_HEALTH
var player: CharacterBody2D
var state := "advance"
var timer := 0.0
var facing := -1
var cooldown := 0.0
var defeated := false
var phase := 1
var feint_has_hit := false
var feint_cycle_complete := false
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
	cooldown = maxf(0.0, cooldown - delta)
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 1.0 and state in ["advance", "recover"]:
		facing = 1 if dx > 0.0 else -1
	match state:
		"advance":
			velocity.x = move_toward(velocity.x, facing * 78.0, 260.0 * delta)
			if absf(dx) < 165.0:
				state = "combo_windup"
				timer = 0.9
				velocity.x = 0.0
		"combo_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "combo"
				timer = 0.75
		"combo":
			velocity.x = move_toward(velocity.x, facing * 190.0, 500.0 * delta)
			if absf(dx) < (112.0 if phase == 1 else 128.0) and absf(player.global_position.y - global_position.y) <= 48.0 and cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(30 if phase == 1 else 36)
				cooldown = 0.8
			if timer <= 0.0:
				state = "slam_windup"
				timer = 1.0
				velocity.x = 0.0
		"slam_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "slam"
				timer = 0.6
		"slam":
			velocity.x = 0.0
			if absf(dx) < (205.0 if phase == 1 else 245.0) and absf(player.global_position.y - global_position.y) <= 78.0 and cooldown <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(34 if phase == 1 else 42)
				cooldown = 1.2 if phase == 1 else 1.0
			if timer <= 0.0:
				state = "recover"
				timer = 1.15
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if timer <= 0.0:
				if phase == 2 and feint_cycle_complete:
					feint_cycle_complete = false
					state = "combo_windup"
					timer = 0.72
				elif phase == 2:
					state = "feint_windup"
					timer = 0.62
					feint_has_hit = false
				else:
					state = "advance"
		"feint_windup":
			velocity.x = 0.0
			if timer <= 0.0:
				state = "feint_dash"
				timer = 0.42
		"feint_dash":
			velocity.x = facing * 360.0
			if not feint_has_hit and absf(dx) <= 38.0 and absf(player.global_position.y - global_position.y) <= 48.0:
				if player.has_method("take_damage"):
					player.take_damage(28)
				feint_has_hit = true
			if timer <= 0.0:
				state = "recover"
				timer = 0.7
				feint_cycle_complete = true
				velocity.x = 0.0
	move_and_slide()
	_update_boss_visual(delta)
	queue_redraw()

func _update_boss_visual(delta: float) -> void:
	if sprite == null:
		return
	visual_clock += delta
	sprite.flip_h = facing > 0
	var size_factor := 1.0 if phase == 1 else 1.07
	var target_scale := Vector2(1.58, 1.58) * size_factor
	var target_position := Vector2(0.0, -12.0)
	match state:
		"advance":
			var gait := absf(sin(visual_clock * 8.0))
			target_position.y -= gait * 2.0
		"combo_windup":
			target_scale = Vector2(1.72, 1.38) * size_factor
			target_position.x = -facing * 3.0
		"combo":
			target_scale = Vector2(1.78, 1.42) * size_factor
		"slam_windup":
			target_scale = Vector2(1.82, 1.25) * size_factor
			target_position.y += 4.0
		"slam":
			target_scale = Vector2(1.9, 1.18) * size_factor
		"recover":
			target_scale = Vector2(1.4, 1.68) * size_factor
		"feint_windup":
			target_scale = Vector2(1.88, 1.18) * size_factor
			target_position.x = -facing * 5.0
		"feint_dash":
			target_scale = Vector2(1.95, 1.12) * size_factor
			target_position.x = facing * 4.0
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 10.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 9.0))

func get_boss_health_data() -> Dictionary:
	return {"id": BOSS_ID, "health": health, "max_health": MAX_HEALTH}

func take_damage(amount: int) -> void:
	if defeated:
		return
	var applied_damage := maxi(1, amount - 4)
	health = maxi(0, health - applied_damage)
	if health <= MAX_HEALTH / 2 and phase == 1:
		phase = 2
		state = "slam_windup"
		timer = 0.85
		velocity.x = 0.0
	DAMAGE_NUMBER.spawn(self, applied_damage)
	if health <= 0:
		defeated = true
		GameState.register_boss_defeat(BOSS_ID)
		GameState.add_experience(1000)
		GameState.add_coins(500)
		GameState.add_item("Coroa do Lorde dos Gambás")
		GameState.unlock_ability("warlord_crest")
		# O conselheiro revela a traição antes do confronto final.
		await get_tree().create_timer(2.8).timeout
		get_tree().change_scene_to_file("res://scenes/rabbit_sanctum.tscn")
	else:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-62, -78, 124, 9), Color("#17131c"))
	draw_rect(Rect2(-62, -78, 124.0 * float(health) / MAX_HEALTH, 9), Color("#b13c4b"))
	if phase == 2:
		draw_rect(Rect2(-62, -78, 124.0 * float(health) / MAX_HEALTH, 2), Color("#f0bd73", 0.9))
	if state == "combo_windup":
		var pulse := 1.0 + sin(visual_clock * 14.0) * 0.12
		draw_arc(Vector2(0, -35), 34.0 * pulse, PI, TAU, 24, Color("#f4d27a"), 3.0)
		draw_line(Vector2(facing * 12, -40), Vector2(facing * 86, -40), Color("#d6b76a"), 3.0)
	elif state == "feint_windup":
		var feint_pulse := 0.7 + sin(visual_clock * 18.0) * 0.2
		draw_arc(Vector2(0, -35), 43.0, PI, TAU, 28, Color(1.0, 0.78, 0.42, feint_pulse), 3.0)
		draw_line(Vector2(facing * 15, -38), Vector2(facing * 105, -38), Color(1.0, 0.62, 0.32, feint_pulse), 3.0)
	elif state == "feint_dash":
		draw_line(Vector2(-facing * 35, -18), Vector2(facing * 68, -18), Color("#f4c77b"), 4.0)
		draw_line(Vector2(-facing * 25, -28), Vector2(facing * 55, -28), Color(0.95, 0.55, 0.35, 0.72), 2.0)
	elif state == "slam_windup":
		draw_circle(Vector2(0, -92), 25, Color(0.88, 0.55, 0.28, 0.32))
		draw_arc(Vector2(0, 10), 92.0, PI, TAU, 28, Color("#d6b76a"), 3.0)
	elif state == "slam":
		draw_circle(Vector2(0, 10), 105, Color(0.77, 0.35, 0.35, 0.22))
		draw_arc(Vector2(0, 10), 104.0, 0.0, TAU, 36, Color(0.92, 0.55, 0.45, 0.65), 4.0)
