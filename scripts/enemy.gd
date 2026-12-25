extends CharacterBody2D

enum State { PATROL, CHASE, WINDUP, STRIKE, RECOVER, HURT }

const PATROL_SPEED := 27.0
const CHASE_SPEED := 53.0
const GRAVITY := 900.0
const DETECT_RANGE := 205.0
const STRIKE_RANGE := 34.0
const WINDUP_TIME := 0.42
const STRIKE_TIME := 0.16
const RECOVER_TIME := 0.72

@export var max_health := 58
@export var contact_damage := 10
var health := 58
var direction := -1
var state: State = State.PATROL
var state_timer := 0.0
var attack_cooldown := 0.0
var knockback := Vector2.ZERO
var hurt_flash := 0.0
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
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	state_timer = maxf(0.0, state_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_flash = maxf(0.0, hurt_flash - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	var distance := INF
	var vertical_distance := INF
	if is_instance_valid(player):
		distance = player.global_position.x - global_position.x
		vertical_distance = absf(player.global_position.y - global_position.y)

	match state:
		State.PATROL:
			_patrol()
			if is_instance_valid(player) and absf(distance) <= DETECT_RANGE and vertical_distance <= 72.0:
				direction = 1 if distance > 0.0 else -1
				state = State.CHASE
		State.CHASE:
			if not is_instance_valid(player) or absf(distance) > DETECT_RANGE * 1.45 or vertical_distance > 96.0:
				state = State.PATROL
			elif absf(distance) <= STRIKE_RANGE and attack_cooldown <= 0.0:
				direction = 1 if distance > 0.0 else -1
				state = State.WINDUP
				state_timer = WINDUP_TIME
				attack_has_hit = false
				velocity.x = 0.0
			else:
				direction = 1 if distance > 0.0 else -1
				velocity.x = move_toward(velocity.x, direction * CHASE_SPEED, CHASE_SPEED * 3.2 * delta)
		State.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, CHASE_SPEED * 5.0 * delta)
			if state_timer <= 0.0:
				state = State.STRIKE
				state_timer = STRIKE_TIME
				_apply_strike(player)
		State.STRIKE:
			velocity.x = move_toward(velocity.x, direction * 16.0, 180.0 * delta)
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = RECOVER_TIME
				attack_cooldown = 0.55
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

func _patrol() -> void:
	if global_position.x < patrol_origin - patrol_limit:
		direction = 1
	elif global_position.x > patrol_origin + patrol_limit:
		direction = -1
	velocity.x = move_toward(velocity.x, direction * PATROL_SPEED, PATROL_SPEED * 2.0 * get_physics_process_delta_time())

func _apply_strike(player: CharacterBody2D) -> void:
	if not is_instance_valid(player) or attack_has_hit:
		return
	var delta_to_player := player.global_position - global_position
	var horizontal_distance := absf(delta_to_player.x)
	var vertical_distance := absf(delta_to_player.y)
	# The attack only connects inside the announced forward arc.
	# A player who dodges through the enemy during the windup can escape behind it.
	var is_in_front := delta_to_player.x * float(direction) >= -4.0
	var is_in_reach := horizontal_distance <= STRIKE_RANGE + 12.0
	var is_on_same_level := vertical_distance <= 30.0
	if is_in_front and is_in_reach and is_on_same_level:
		if player.has_method("take_damage"):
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
	sprite.position = sprite.position.lerp(target_position, minf(1.0, delta * 18.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 18.0))
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 18.0))
	sprite.modulate = Color(1.5, 1.2, 1.2) if hurt_flash > 0.0 else Color.WHITE

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	var applied_damage := maxi(1, amount)
	health -= applied_damage
	_spawn_damage_number(applied_damage)
	hurt_flash = 0.12
	state = State.HURT
	state_timer = 0.16
	knockback = Vector2(-direction * 92.0, -35.0)
	if health <= 0:
		if is_in_group("forest_quest_enemy"):
			GameState.register_enemy_defeat()
		GameState.add_experience(35)
		GameState.add_coins(8)
		queue_free()

func _spawn_damage_number(amount: int) -> void:
	# A compact floating number makes every confirmed hit readable without
	# covering the enemy or turning combat into a wall of UI.
	var number := Label.new()
	number.text = str(amount)
	number.size = Vector2(56.0, 22.0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 12 if amount < 40 else 14)
	number.add_theme_color_override("font_color", Color("#fff0c4") if amount < 40 else Color("#9fe7ff"))
	number.add_theme_color_override("font_shadow_color", Color("#17121b"))
	number.add_theme_constant_override("shadow_offset_x", 1)
	number.add_theme_constant_override("shadow_offset_y", 1)
	number.add_theme_constant_override("outline_size", 3)
	number.add_theme_color_override("font_outline_color", Color("#241b22"))
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().current_scene.add_child(number)
	number.global_position = global_position + Vector2(-28.0, -42.0)
	var drift := -18.0 - minf(float(amount), 60.0) * 0.08
	var tween := number.create_tween()
	tween.set_parallel(true)
	tween.tween_property(number, "position:y", number.position.y + drift, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "modulate:a", 0.0, 0.42).set_delay(0.12)
	tween.finished.connect(number.queue_free)

func _draw() -> void:
	if state == State.WINDUP:
		var pulse := 0.65 + sin(Time.get_ticks_msec() * 0.025) * 0.25
		var origin := Vector2(direction * 10.0, -19.0)
		draw_arc(origin, 13.0, -0.85, 0.85, 12, Color(1.0, 0.72, 0.32, pulse), 2.0, true)
		draw_line(origin, origin + Vector2(direction * 23.0, 0), Color(1.0, 0.42, 0.28, pulse), 2.0)
