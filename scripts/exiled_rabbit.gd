extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

signal defeated_boss

const GRAVITY := 1050.0
const MAX_HEALTH := 1800
const BOSS_ID := "exiled_rabbit"
const PHASE_THRESHOLD := MAX_HEALTH / 2
var health := MAX_HEALTH
var player: CharacterBody2D
var sprite: Sprite2D
var visual_clock := 0.0
var state := "intro"
var timer := 4.5
var cooldown := 0.0
var facing := -1
var phase := 1
var defeated := false
var hit_flash := 0.0

func _ready() -> void:
	add_to_group("boss")
	sprite = get_node_or_null("Sprite2D") as Sprite2D
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if sprite != null:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _physics_process(delta: float) -> void:
	if defeated:
		return
	visual_clock += delta
	hit_flash = maxf(0.0, hit_flash - delta)
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player == null:
		_update_boss_visual(delta)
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
	_update_boss_visual(delta)
	queue_redraw()

func _update_boss_visual(delta: float) -> void:
	if sprite == null:
		return
	var pulse := sin(visual_clock * (5.2 if phase == 2 else 3.4))
	var bob := sin(visual_clock * 3.1) * (1.5 if state == "stalk" else 0.65)
	var stretch := Vector2.ONE
	var offset := Vector2(0.0, bob)
	var tint := Color.WHITE
	match state:
		"intro":
			offset.y -= 3.0 + absf(pulse) * 2.0
			tint = Color(0.78, 0.7, 0.9, 1.0)
		"stalk":
			offset.x = sin(visual_clock * 5.0) * 1.2
			stretch = Vector2(1.0 + pulse * 0.018, 1.0 - pulse * 0.018)
		"sigil_windup":
			offset.y -= 3.0 + absf(pulse) * 3.5
			stretch = Vector2(0.94, 1.08 + absf(pulse) * 0.035)
			tint = Color(1.0, 0.82, 1.0, 1.0)
		"sigil_burst":
			stretch = Vector2(1.12, 0.9)
			tint = Color(1.0, 0.62, 0.9, 1.0)
		"shadow_dash":
			stretch = Vector2(1.18, 0.84)
			offset.x = -facing * 3.0
			tint = Color(0.78, 0.62, 1.0, 1.0)
		"recover":
			stretch = Vector2(0.96 + absf(pulse) * 0.025, 1.04)
			tint = Color(0.86, 0.82, 0.95, 1.0)
	if phase == 2:
		tint = tint.lerp(Color(1.0, 0.58, 0.76, 1.0), 0.24 + absf(pulse) * 0.12)
	if hit_flash > 0.0:
		tint = Color(1.0, 0.88, 0.9, 1.0)
	sprite.flip_h = facing > 0
	sprite.position = Vector2(0.0, -42.0) + offset
	sprite.scale = Vector2(1.65, 1.65) * stretch * (1.035 if phase == 2 else 1.0)
	sprite.modulate = tint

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
	hit_flash = 0.12
	DAMAGE_NUMBER.spawn(self, applied_damage, phase == 2)
	if health <= PHASE_THRESHOLD:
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
	if phase == 2:
		draw_rect(Rect2(-70, -91, 140, 2), Color(0.92, 0.47, 0.72, 0.85))
	if state == "sigil_windup":
		var pulse := 0.5 + 0.5 * sin(visual_clock * 9.0)
		draw_circle(Vector2(0, -24), 46.0 + float(phase * 8) + pulse * 7.0, Color(0.65, 0.25, 0.78, 0.22 + pulse * 0.12))
		draw_arc(Vector2(0, -24), 58.0 + pulse * 5.0, 0.0, TAU, 48, Color(0.92, 0.58, 0.9, 0.8), 2.0)
	elif state == "sigil_burst":
		draw_circle(Vector2(0, -24), 135.0 if phase == 1 else 175.0, Color(0.72, 0.22, 0.66, 0.22))
		draw_arc(Vector2(0, -24), 135.0 if phase == 1 else 175.0, 0.0, TAU, 56, Color(0.91, 0.48, 0.83, 0.75), 3.0)
	elif state == "shadow_dash":
		var trail_alpha := 0.35 + 0.15 * absf(sin(visual_clock * 16.0))
		for index in range(3):
			var trail_x := -float(facing) * (38.0 + index * 18.0)
			draw_line(Vector2(trail_x, -62.0 + index * 7.0), Vector2(trail_x - float(facing) * 28.0, -62.0 + index * 7.0), Color(0.72, 0.28, 0.75, trail_alpha), 5.0 - index)
