extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")

signal defeated

const GRAVITY := 950.0
const WALK_SPEED := 48.0
const CHARGE_SPEED := 190.0
const MAX_HEALTH := 320
const BOSS_ID := "captain_gamba"
const BOSS_RANK := "Capitão"

var health := MAX_HEALTH
var player: CharacterBody2D
var state := "approach"
var state_time := 0.0
var attack_cooldown := 1.4
var facing := -1
var defeated_once := false
var attack_has_hit := false
var charge_start_x := 0.0
var charge_lane_length := 115.0
var visual_time := 0.0
@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")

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
	state_time -= delta
	attack_cooldown -= delta
	var distance := player.global_position.x - global_position.x
	if absf(distance) > 250.0:
		velocity.x = 0.0
		move_and_slide()
		return
	if distance != 0.0 and state == "approach":
		facing = 1 if distance > 0.0 else -1
	match state:
		"approach":
			velocity.x = move_toward(velocity.x, facing * WALK_SPEED, 220.0 * delta)
			if absf(distance) < 115.0 and attack_cooldown <= 0.0:
				state = "windup"
				state_time = 0.55
				attack_has_hit = false
				charge_start_x = global_position.x
				charge_lane_length = clampf(absf(distance) + 42.0, 78.0, 190.0)
				velocity.x = 0.0
		"windup":
			velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
			if state_time <= 0.0:
				state = "charge"
				state_time = 0.65
		"charge":
			velocity.x = facing * CHARGE_SPEED
			var charge_travelled := absf(global_position.x - charge_start_x)
			if state_time <= 0.0 or charge_travelled >= charge_lane_length:
				state = "recover"
				state_time = 0.8
				attack_cooldown = 1.6
		"recover":
			velocity.x = move_toward(velocity.x, 0.0, 260.0 * delta)
			if state_time <= 0.0:
				state = "approach"
	move_and_slide()
	if state == "charge" and not attack_has_hit:
		var charge_distance := player.global_position.x - global_position.x
		var in_front := charge_distance * float(facing) >= -6.0
		var in_reach := absf(charge_distance) <= 30.0
		var same_level := absf(player.global_position.y - global_position.y) <= 34.0
		if in_front and in_reach and same_level:
			if player.has_method("take_damage"):
				player.take_damage(18)
			attack_has_hit = true
	_update_boss_visual(delta)
	queue_redraw()

func _update_boss_visual(delta: float) -> void:
	if not is_instance_valid(sprite):
		return
	visual_time += delta
	sprite.flip_h = facing > 0
	var target_scale := Vector2.ONE
	var target_position := Vector2(0.0, -5.0)
	var target_rotation := 0.0
	match state:
		"approach":
			var gait := sin(visual_time * 11.0) * clampf(absf(velocity.x) / WALK_SPEED, 0.0, 1.0)
			target_position.y -= absf(gait) * 2.0
			target_scale = Vector2(1.0 - absf(gait) * 0.025, 1.0 + absf(gait) * 0.025)
		"windup":
			var brace := 0.5 + sin(visual_time * 20.0) * 0.05
			target_scale = Vector2(1.14 + brace * 0.05, 0.86 - brace * 0.04)
			target_position.x = -facing * 3.0
			target_rotation = deg_to_rad(-5.0 * facing)
		"charge":
			target_scale = Vector2(1.25, 0.78)
			target_position = Vector2(facing * 5.0, -7.0)
			target_rotation = deg_to_rad(4.0 * facing)
		"recover":
			target_scale = Vector2(0.9, 1.1)
			target_position.y = -3.0
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 16.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 16.0))
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 16.0))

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
		GameState.add_experience(220)
		GameState.add_coins(100)
		GameState.add_item("Insígnia do Capitão Gambá")
		GameState.unlock_ability("forest_crest")
		defeated.emit()
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var bar_width := 72.0
	draw_rect(Rect2(-bar_width / 2.0, -57, bar_width, 7), Color("#241d20"))
	draw_rect(Rect2(-bar_width / 2.0, -57, bar_width * float(health) / float(MAX_HEALTH), 7), Color("#c65355"))
	if state == "windup":
		var pulse := 0.72 + sin(Time.get_ticks_msec() * 0.018) * 0.18
		draw_arc(Vector2(facing * 14.0, -25.0), 26.0, -0.78, 0.78, 16, Color(0.95, 0.72, 0.34, pulse), 2.5, true)
		draw_circle(Vector2(facing * 15.0, -24.0), 11.0, Color(0.95, 0.66, 0.30, pulse * 0.24))
		draw_line(Vector2(facing * 10.0, -22.0), Vector2(facing * (10.0 + charge_lane_length), -22.0), Color(1.0, 0.70, 0.34, pulse), 2.0)
		draw_line(Vector2(facing * (10.0 + charge_lane_length), -29.0), Vector2(facing * (10.0 + charge_lane_length), -15.0), Color(1.0, 0.82, 0.48, pulse), 2.0)
	elif state == "charge":
		draw_line(Vector2(-facing * 18.0, -18.0), Vector2(facing * 48.0, -18.0), Color(0.95, 0.55, 0.32, 0.78), 3.0)
		draw_line(Vector2(-facing * 14.0, -25.0), Vector2(facing * 36.0, -25.0), Color(0.95, 0.82, 0.56, 0.48), 1.5)
