extends CharacterBody2D

const DAMAGE_NUMBER := preload("res://scripts/damage_number.gd")
const PICKUP_SCENE := preload("res://scenes/pickup.tscn")

enum State { PATROL, CHASE, WINDUP, STRIKE, RECOVER, HURT }
enum Archetype { BRUISER, SCOUT, GUARD }

const SPIT_PROJECTILE := preload("res://scenes/skunk_spit.tscn")

const PATROL_SPEED := 27.0
const CHASE_SPEED := 53.0
const GRAVITY := 900.0
const DETECT_RANGE := 205.0
const STRIKE_RANGE := 34.0
const SCOUT_RANGE := 142.0
const SCOUT_MIN_RANGE := 82.0
const WINDUP_TIME := 0.42
const STRIKE_TIME := 0.16
const RECOVER_TIME := 0.72

@export var archetype: Archetype = Archetype.BRUISER
@export var max_health := 58
@export var contact_damage := 10
var health := 58
var direction := -1
var state: State = State.PATROL
var state_timer := 0.0
var attack_cooldown := 0.0
var knockback := Vector2.ZERO
var hurt_flash := 0.0
var hit_stop_left := 0.0
var patrol_origin := 0.0
var patrol_limit := 88.0
var attack_has_hit := false
var visual_time := 0.0
var base_sprite_position := Vector2.ZERO

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")

func _ready() -> void:
	health = max_health
	patrol_origin = global_position.x
	if is_instance_valid(sprite):
		base_sprite_position = sprite.position
		if archetype == Archetype.GUARD:
			sprite.texture = load("res://assets/skunk_guard.svg")
	if archetype == Archetype.GUARD:
		health = roundi(float(max_health) * 1.55)
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	state_timer = maxf(0.0, state_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_flash = maxf(0.0, hurt_flash - delta)
	hit_stop_left = maxf(0.0, hit_stop_left - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	var distance := INF
	var vertical_distance := INF
	if is_instance_valid(player):
		distance = player.global_position.x - global_position.x
		vertical_distance = absf(player.global_position.y - global_position.y)

	if hit_stop_left > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
		move_and_slide()
		_update_visual(delta)
		queue_redraw()
		return

	match state:
		State.PATROL:
			_patrol()
			if is_instance_valid(player) and absf(distance) <= DETECT_RANGE and vertical_distance <= 72.0:
				direction = 1 if distance > 0.0 else -1
				state = State.CHASE
		State.CHASE:
			if not is_instance_valid(player) or absf(distance) > DETECT_RANGE * 1.45 or vertical_distance > 96.0:
				state = State.PATROL
			elif _is_attack_range(absf(distance)) and attack_cooldown <= 0.0:
				direction = 1 if distance > 0.0 else -1
				state = State.WINDUP
				state_timer = 0.62 if archetype == Archetype.GUARD else WINDUP_TIME
				attack_has_hit = false
				velocity.x = 0.0
			else:
				direction = 1 if distance > 0.0 else -1
				var desired_speed := CHASE_SPEED * 0.62 if archetype == Archetype.GUARD else CHASE_SPEED
				if archetype == Archetype.SCOUT and absf(distance) < SCOUT_MIN_RANGE:
					desired_speed = -CHASE_SPEED * 0.72
				elif archetype == Archetype.SCOUT and absf(distance) <= SCOUT_RANGE:
					desired_speed = 0.0
				velocity.x = move_toward(velocity.x, direction * desired_speed, CHASE_SPEED * 3.2 * delta)
		State.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, CHASE_SPEED * 5.0 * delta)
			if state_timer <= 0.0:
				state = State.STRIKE
				state_timer = 0.22 if archetype == Archetype.GUARD else STRIKE_TIME
				_apply_strike(player)
		State.STRIKE:
			velocity.x = move_toward(velocity.x, direction * 16.0, 180.0 * delta)
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = RECOVER_TIME
				attack_cooldown = 0.82 if archetype == Archetype.GUARD else 0.55
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, CHASE_SPEED * 2.5 * delta)
			if state_timer <= 0.0:
				state = State.CHASE if is_instance_valid(player) and absf(distance) < DETECT_RANGE else State.PATROL
		State.HURT:
			velocity.x = move_toward(velocity.x, 0.0, 250.0 * delta)
			if state_timer <= 0.0:
				state = State.CHASE if is_instance_valid(player) and absf(distance) < DETECT_RANGE else State.PATROL

	if knockback.length() > 1.0:
		velocity.x += knockback.x
		velocity.y += knockback.y
		knockback = knockback.move_toward(Vector2.ZERO, 600.0 * delta)
	move_and_slide()
	_update_visual(delta)
	queue_redraw()

static func get_hit_stop_duration(enemy_archetype: int) -> float:
	return 0.055 if enemy_archetype == Archetype.GUARD else 0.04

static func _is_attack_range(distance: float, enemy_archetype: int = Archetype.BRUISER) -> bool:
	if enemy_archetype == Archetype.SCOUT:
		return distance >= SCOUT_MIN_RANGE and distance <= SCOUT_RANGE
	if enemy_archetype == Archetype.GUARD:
		return distance <= STRIKE_RANGE + 5.0
	return distance <= STRIKE_RANGE

static func calculate_received_damage(amount: int, enemy_archetype: int, enemy_facing: int, attacker_delta_x: float) -> int:
	var safe_amount := maxi(1, amount)
	if enemy_archetype == Archetype.GUARD and attacker_delta_x * float(enemy_facing) > 0.0:
		return maxi(1, int(ceil(float(safe_amount) * 0.55)))
	return safe_amount

func _patrol() -> void:
	if global_position.x < patrol_origin - patrol_limit:
		direction = 1
	elif global_position.x > patrol_origin + patrol_limit:
		direction = -1
	velocity.x = move_toward(velocity.x, direction * PATROL_SPEED, PATROL_SPEED * 2.0 * get_physics_process_delta_time())

static func is_strike_connected(delta_to_player: Vector2, attack_direction: int) -> bool:
	var horizontal_distance := absf(delta_to_player.x)
	var vertical_distance := absf(delta_to_player.y)
	var is_in_front := delta_to_player.x * float(attack_direction) >= -4.0
	return is_in_front and horizontal_distance <= STRIKE_RANGE + 12.0 and vertical_distance <= 30.0

func _apply_strike(player: CharacterBody2D) -> void:
	if not is_instance_valid(player) or attack_has_hit:
		return
	if archetype == Archetype.SCOUT:
		var spit = SPIT_PROJECTILE.instantiate()
		spit.direction = direction
		get_tree().current_scene.add_child(spit)
		spit.global_position = global_position + Vector2(direction * 15.0, -14.0)
		attack_has_hit = true
		return
	var delta_to_player := player.global_position - global_position
	# The attack only connects inside the announced forward arc.
	# A player who dodges through the enemy during the windup can escape behind it.
	if is_strike_connected(delta_to_player, direction):
		if player.has_method("receive_enemy_attack"):
			player.receive_enemy_attack(contact_damage, 2 if archetype == Archetype.GUARD else 1, global_position, self)
		elif player.has_method("take_damage"):
			player.take_damage(contact_damage)
	attack_has_hit = true

func _update_visual(delta: float) -> void:
	if not is_instance_valid(sprite):
		return
	visual_time += delta
	var speed_ratio := clampf(absf(velocity.x) / CHASE_SPEED, 0.0, 1.0)
	var target_scale := Vector2.ONE
	var target_rotation := 0.0
	var target_position := base_sprite_position
	match state:
		State.PATROL, State.CHASE:
			var gait_speed := 8.0 + speed_ratio * 8.0
			var gait_amount := 0.55 + speed_ratio * 1.0
			target_position.y -= absf(sin(visual_time * gait_speed)) * gait_amount
			target_scale = Vector2(1.0 - speed_ratio * 0.035, 1.0 + speed_ratio * 0.035)
			target_rotation = sin(visual_time * gait_speed * 0.5) * 0.025 * speed_ratio
		State.WINDUP:
			var anticipation := 0.5 + sin(visual_time * 22.0) * 0.08
			target_scale = Vector2(1.18 + anticipation * 0.04, 0.84 - anticipation * 0.025)
			target_position.y += 2.0
			target_rotation = deg_to_rad(-7.0 * direction)
		State.STRIKE:
			target_scale = Vector2(1.22, 0.82)
			target_position.x += direction * 4.0
			target_rotation = deg_to_rad(5.0 * direction)
		State.RECOVER:
			var settle := sin((RECOVER_TIME - state_timer) * 12.0)
			target_scale = Vector2(0.94 + absf(settle) * 0.04, 1.06 - absf(settle) * 0.04)
			target_position.y -= maxf(0.0, settle) * 1.2
		State.HURT:
			target_scale = Vector2(1.12, 0.90)
			target_rotation = deg_to_rad(sin(visual_time * 65.0) * 3.0 - 5.0 * direction)
	sprite.flip_h = direction > 0
	var base_tint := Color("#b7d5a1") if archetype == Archetype.SCOUT else (Color("#d6c6a4") if archetype == Archetype.GUARD else Color("#e8e0d8"))
	sprite.modulate = base_tint if hurt_flash <= 0.0 else Color(1.5, 1.2, 1.2)
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 18.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 18.0))
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 18.0))
	

func apply_parry_stagger(duration: float) -> void:
	if health <= 0:
		return
	state = State.HURT
	state_timer = maxf(0.18, duration)
	hit_stop_left = 0.055
	velocity.x = -direction * 76.0
	knockback = Vector2(-direction * 38.0, -22.0)
	hurt_flash = maxf(hurt_flash, 0.20)

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	var attacker_delta_x := 0.0
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if is_instance_valid(player):
		attacker_delta_x = player.global_position.x - global_position.x
	var applied_damage := calculate_received_damage(amount, archetype, direction, attacker_delta_x)
	health -= applied_damage
	DAMAGE_NUMBER.spawn(self, applied_damage)
	hurt_flash = 0.14
	hit_stop_left = get_hit_stop_duration(archetype)
	state = State.HURT
	state_timer = 0.16
	knockback = Vector2(-direction * 92.0, -35.0)
	if health <= 0:
		if is_in_group("forest_quest_enemy"):
			GameState.register_enemy_defeat()
		GameState.add_experience(35)
		GameState.add_coins(8)
		_drop_loot()
		queue_free()


func _drop_loot() -> void:
	var roll := randf()
	var drop_type := ""
	var drop_amount := 0
	if roll < 0.10:
		drop_type = "heart"
		drop_amount = randi_range(6, 10)
	elif roll < 0.22:
		drop_type = "mana"
		drop_amount = randi_range(5, 8)
	elif roll < 0.52:
		drop_type = "coin"
		drop_amount = randi_range(5, 12)
	if drop_type.is_empty():
		return
	var drop = PICKUP_SCENE.instantiate()
	drop.pickup_type = drop_type
	drop.amount = drop_amount
	get_tree().current_scene.add_child(drop)
	drop.global_position = global_position + Vector2(0.0, -12.0)

func _draw() -> void:
	if state == State.WINDUP:
		var pulse := 0.65 + sin(Time.get_ticks_msec() * 0.025) * 0.25
		var origin := Vector2(direction * 10.0, -19.0)
		if archetype == Archetype.SCOUT:
			# Poison shooters announce the projectile lane in green before firing.
			var aim_end := origin + Vector2(direction * 112.0, 0.0)
			draw_line(origin, aim_end, Color(0.58, 0.82, 0.35, pulse * 0.72), 1.5)
			draw_circle(aim_end, 3.0 + pulse * 1.5, Color(0.68, 0.9, 0.38, pulse))
			draw_arc(origin, 8.0, -0.8, 0.8, 10, Color(0.72, 0.92, 0.42, pulse), 2.0, true)
		elif archetype == Archetype.GUARD:
			draw_arc(origin, 16.0, -1.0, 1.0, 14, Color(0.78, 0.72, 0.52, pulse), 3.0, true)
			draw_line(origin, origin + Vector2(direction * 28.0, 0), Color(0.9, 0.72, 0.36, pulse), 2.5)
		else:
			draw_arc(origin, 13.0, -0.85, 0.85, 12, Color(1.0, 0.72, 0.32, pulse), 2.0, true)
			draw_line(origin, origin + Vector2(direction * 23.0, 0), Color(1.0, 0.42, 0.28, pulse), 2.0)
