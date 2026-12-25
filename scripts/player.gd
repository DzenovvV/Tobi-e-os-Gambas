extends CharacterBody2D

signal health_changed(current: int, maximum: int)

const SPEED := 150.0
const JUMP_VELOCITY := -330.0
const GRAVITY := 900.0
const DODGE_SPEED := 360.0
const DODGE_TIME := 0.18
const DODGE_COOLDOWN := 0.52
const DASH_UNLOCK_SPEED_MULTIPLIER := 1.18
const DASH_UNLOCK_EXTRA_TIME := 0.08
const GROUND_ACCEL := 1150.0
const AIR_ACCEL := 650.0
const GROUND_FRICTION := 1450.0
const ATTACK_TIME := 0.19
const MAGIC_PROJECTILE := preload("res://scenes/magic_projectile.tscn")
const JUMP_BUFFER_TIME := 0.13
const COYOTE_TIME := 0.11
const ATTACK_BUFFER_TIME := 0.24

@export var max_health := 100
var health := 100
var facing := 1
var dodge_left := 0.0
var dodge_cooldown := 0.0
var dodge_direction := 1
var dodge_elapsed := 0.0
var dodge_trail_left := 0.0
var landing_squash := 0.0
var was_on_floor := false
var attack_left := 0.0
var attack_cooldown := 0.0
var invulnerable_left := 0.0
var visual_time := 0.0
var hurt_flash_left := 0.0
var jump_buffer_left := 0.0
var coyote_left := 0.0
var attack_buffer_left := 0.0
var combo_stage := 0
var combo_window_left := 0.0
var attack_hit_targets: Array[RID] = []
var base_sprite_scale := Vector2.ONE
var magic_cooldown := 0.0
var mp_regen_timer := 0.0
var air_jump_available := true
var camera_shake := 0.0
var camera_shake_left := 0.0
var camera_shake_duration := 0.0
var camera_base_offset := Vector2.ZERO
var visual_state := "idle"
var visual_state_time := 0.0
var visual_transition_from := "idle"
var visual_transition_pulse := 0.0
var parry_window_left := 0.0
var shield_stamina := 100.0
var shield_flash_left := 0.0
var parry_recovery_left := 0.0
var parry_success_count := 0

const ATTACK_ACTIVE_START := 0.22
const ATTACK_ACTIVE_END := 0.78

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	base_sprite_scale = sprite.scale
	camera_base_offset = camera.offset
	add_to_group("player")
	health = GameState.current_health
	max_health = GameState.get_effective_max_health()
	GameState.stats_changed.connect(_sync_equipment_stats)
	health_changed.emit(health, max_health)
	_register_key_action("move_left", KEY_A)
	_register_key_action("move_left", KEY_LEFT)
	_register_key_action("move_right", KEY_D)
	_register_key_action("move_right", KEY_RIGHT)
	_register_key_action("jump", KEY_SPACE)
	_register_key_action("dodge", KEY_SHIFT)
	_register_key_action("attack", KEY_J)
	_register_key_action("interact", KEY_E)
	_register_key_action("parry", KEY_L)
	_register_key_action("subweapon", KEY_K)
	_register_key_action("cycle_weapon", KEY_Q)
	_register_key_action("cycle_armor", KEY_R)
	_register_key_action("cycle_gloves", KEY_T)
	_register_key_action("cycle_boots", KEY_Y)
	_register_key_action("cycle_relic", KEY_F)
	_register_gamepad_actions()

func _register_gamepad_actions() -> void:
	var axis_left := InputEventJoypadMotion.new()
	axis_left.axis = JOY_AXIS_LEFT_X
	axis_left.axis_value = -1.0
	if not InputMap.action_has_event("move_left", axis_left):
		InputMap.action_add_event("move_left", axis_left)
	var axis_right := InputEventJoypadMotion.new()
	axis_right.axis = JOY_AXIS_LEFT_X
	axis_right.axis_value = 1.0
	if not InputMap.action_has_event("move_right", axis_right):
		InputMap.action_add_event("move_right", axis_right)
	var bindings := {
		"jump": JOY_BUTTON_A,
		"dodge": JOY_BUTTON_B,
		"attack": JOY_BUTTON_X,
		"interact": JOY_BUTTON_Y,
		"subweapon": JOY_BUTTON_RIGHT_SHOULDER,
		"cycle_weapon": JOY_BUTTON_LEFT_SHOULDER,
		"parry": JOY_BUTTON_LEFT_TRIGGER
	}
	for action_name in bindings:
		var event := InputEventJoypadButton.new()
		event.button_index = bindings[action_name]
		if not InputMap.action_has_event(action_name, event):
			InputMap.action_add_event(action_name, event)

func _register_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

static func get_camera_lookahead(horizontal_velocity: float, vertical_velocity: float, facing_direction: int) -> Vector2:
	# Blend facing intent with real momentum: the camera previews where Tobi is
	# travelling, but remains bounded during reversals and high-speed dashes.
	var direction := -1.0 if facing_direction < 0 else 1.0
	var horizontal := clampf(direction * 12.0 + horizontal_velocity * 0.075, -28.0, 28.0)
	var vertical := clampf(-vertical_velocity * 0.032, -9.0, 9.0)
	return Vector2(horizontal, vertical)

func _process(delta: float) -> void:
	visual_time += delta
	# Gentle look-ahead gives the player more readable space in the direction
	# of travel, while vertical velocity previews jumps and drops.
	var camera_target := get_camera_lookahead(velocity.x, velocity.y, facing)
	camera_base_offset = camera_base_offset.lerp(camera_target, minf(1.0, delta * 3.2))
	var next_visual_state := _resolve_visual_state()
	if next_visual_state != visual_state:
		visual_transition_from = visual_state
		visual_state = next_visual_state
		visual_state_time = 0.0
		visual_transition_pulse = 1.0
	else:
		visual_state_time += delta
	visual_transition_pulse = maxf(0.0, visual_transition_pulse - delta * 5.5)
	if camera_shake_left > 0.0:
		camera_shake_left = maxf(0.0, camera_shake_left - delta)
		var envelope := camera_shake_left / maxf(camera_shake_duration, 0.001)
		var elapsed := camera_shake_duration - camera_shake_left
		var oscillation := sin(elapsed * 58.0)
		var secondary := sin(elapsed * 83.0 + 0.7)
		camera.offset = camera_base_offset + Vector2(oscillation * camera_shake * envelope, secondary * camera_shake * 0.38 * envelope)
	else:
		camera_shake = 0.0
		camera.offset = camera.offset.lerp(camera_base_offset, minf(1.0, delta * 14.0))
	hurt_flash_left = maxf(0.0, hurt_flash_left - delta)
	shield_flash_left = maxf(0.0, shield_flash_left - delta)
	parry_recovery_left = maxf(0.0, parry_recovery_left - delta)
	var shield_data: Dictionary = GameState.get_equipped_shield_data()
	shield_stamina = minf(float(shield_data.get("max_stamina", 100.0)), shield_stamina + delta * 18.0)
	var grounded := is_on_floor()
	var moving := visual_state == "run" or visual_state == "walk"
	var running := moving and absf(velocity.x) > SPEED * 0.78
	var bob := 0.0
	match visual_state:
		"run":
			bob = sin(visual_time * 17.0) * 1.5
		"walk":
			bob = sin(visual_time * 11.0) * 0.85
		"idle":
			bob = sin(visual_time * 2.8) * 0.8
		"hurt":
			bob = sin(visual_state_time * 28.0) * 1.2
	var target_scale := base_sprite_scale
	var target_rotation := 0.0
	var target_skew := get_visual_skew(visual_state, visual_time, facing)
	var target_x := 0.0
	# Action-specific silhouette poses preserve the approved Lionhead design.
	var target_y := -32.0 + bob
	landing_squash = maxf(0.0, landing_squash - delta * 3.8)
	if not grounded:
		if velocity.y < -35.0:
			# Rising: stretch slightly and let the mane trail the jump.
			target_scale = base_sprite_scale * Vector2(0.94, 1.09)
			target_y -= 2.0
			target_rotation = deg_to_rad(-3.0 * facing)
		else:
			# Falling: tuck the body before landing.
			target_scale = base_sprite_scale * Vector2(1.07, 0.94)
			target_y += 1.5
			target_rotation = deg_to_rad(2.0 * facing)
	if attack_left > 0.0:
		var attack_phase := clampf(attack_left / ATTACK_TIME, 0.0, 1.0)
		var recoil := sin((1.0 - attack_phase) * PI)
		target_scale = base_sprite_scale * Vector2(1.0 + recoil * 0.10, 1.0 - recoil * 0.07)
		target_rotation = deg_to_rad(-9.0 * facing * recoil)
	elif dodge_left > 0.0:
		target_scale = base_sprite_scale * Vector2(1.16, 0.84)
		target_rotation = deg_to_rad(11.0 * facing)
		target_y += 2.0
	elif landing_squash > 0.0:
		target_scale = base_sprite_scale * Vector2(1.0 + landing_squash * 0.16, 1.0 - landing_squash * 0.20)
	elif running:
		target_scale = base_sprite_scale * Vector2(0.96 + absf(sin(visual_time * 17.0)) * 0.08, 1.03)
		target_rotation = sin(visual_time * 17.0) * 0.025
	elif moving:
		target_scale = base_sprite_scale * Vector2(0.98 + absf(sin(visual_time * 12.0)) * 0.04, 1.015)
	# Add a small directional pose on top of squash/stretch, so airborne and
	# combat states remain visually distinct without changing the collision body.
	match visual_state:
		"run":
			target_rotation += sin(visual_time * 17.0) * 0.025
			target_x = -sin(visual_time * 17.0) * 1.1
		"walk":
			target_rotation += sin(visual_time * 11.0) * 0.012
			target_x = -sin(visual_time * 11.0) * 0.55
		"jump":
			target_rotation += -0.055 * facing
			target_x = -2.0 * facing
		"fall":
			target_rotation += 0.045 * facing
			target_x = 1.0 * facing
		"dodge":
			target_rotation += 0.16 * facing
			target_x = -3.0 * facing
		"attack":
			var attack_pose := clampf(1.0 - attack_left / ATTACK_TIME, 0.0, 1.0)
			target_rotation += lerpf(-0.10, 0.12, attack_pose) * facing
			target_x = sin(attack_pose * PI) * 2.5 * facing
		"hurt":
			target_rotation += -0.09 * facing
			target_x = -2.0 * facing
	if visual_transition_pulse > 0.0:
		target_scale *= get_transition_scale(visual_transition_from, visual_state, visual_transition_pulse)
	if hurt_flash_left > 0.0:
		target_rotation += deg_to_rad(-5.0 * facing)
	sprite.position = sprite.position.lerp(Vector2(target_x, target_y), minf(1.0, delta * 16.0))
	sprite.scale = sprite.scale.lerp(target_scale, minf(1.0, delta * 18.0))
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 16.0))
	sprite.skew = lerpf(sprite.skew, target_skew, minf(1.0, delta * 12.0))
	if hurt_flash_left > 0.0:
		sprite.modulate = Color(1.5, 1.15, 1.15, 1.0)
	elif dodge_left > 0.0 and int(visual_time * 34.0) % 2 == 0:
		sprite.modulate = Color(1.0, 1.0, 1.0, 0.48)
	else:
		sprite.modulate = Color.WHITE
	queue_redraw()

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	magic_cooldown = maxf(0.0, magic_cooldown - delta)
	mp_regen_timer += delta
	if mp_regen_timer >= 1.5 and GameState.current_mp < GameState.get_effective_max_mp():
		mp_regen_timer = 0.0
		GameState.restore_mp(1)
	invulnerable_left = maxf(0.0, invulnerable_left - delta)
	parry_window_left = maxf(0.0, parry_window_left - delta)
	attack_left = maxf(0.0, attack_left - delta)
	combo_window_left = maxf(0.0, combo_window_left - delta)
	jump_buffer_left = maxf(0.0, jump_buffer_left - delta)
	attack_buffer_left = maxf(0.0, attack_buffer_left - delta)
	if attack_left > 0.0:
		_perform_attack()

	if is_on_floor():
		if not was_on_floor and velocity.y > 90.0:
			landing_squash = 1.0
			_trigger_camera_shake(2.0, 0.09)
		was_on_floor = true
		coyote_left = COYOTE_TIME
		air_jump_available = true
	else:
		was_on_floor = false
		coyote_left = maxf(0.0, coyote_left - delta)
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer_left = JUMP_BUFFER_TIME
	if jump_buffer_left > 0.0 and coyote_left > 0.0:
		var boots: Dictionary = GameState.get_equipped_boots_data()
		velocity.y = JUMP_VELOCITY * clampf(float(boots.get("jump", 1.0)), 0.9, 1.12)
		jump_buffer_left = 0.0
		coyote_left = 0.0
	elif jump_buffer_left > 0.0 and air_jump_available and GameState.has_ability("double_jump"):
		var boots: Dictionary = GameState.get_equipped_boots_data()
		velocity.y = JUMP_VELOCITY * 0.88 * clampf(float(boots.get("jump", 1.0)), 0.9, 1.12)
		air_jump_available = false
		jump_buffer_left = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -100.0:
		velocity.y *= 0.48

	var direction := Input.get_axis("move_left", "move_right")
	# Commit to the attack direction until its recovery ends. This keeps
	# the weapon arc and hitbox on the same side for the entire swing.
	if direction != 0.0 and dodge_left <= 0.0 and attack_left <= 0.0:
		facing = 1 if direction > 0.0 else -1
		sprite.flip_h = facing < 0

	if Input.is_action_just_pressed("parry") and parry_recovery_left <= 0.0 and dodge_left <= 0.0 and is_on_floor():
		var equipped_shield: Dictionary = GameState.get_equipped_shield_data()
		parry_window_left = float(equipped_shield.get("parry_window", 0.18))
		attack_left = 0.0
		velocity.x *= 0.35
	if Input.is_action_just_pressed("dodge") and dodge_left <= 0.0 and dodge_cooldown <= 0.0:
		var has_dash_upgrade := GameState.has_ability("dash")
		dodge_left = DODGE_TIME + (DASH_UNLOCK_EXTRA_TIME if has_dash_upgrade else 0.0)
		dodge_elapsed = 0.0
		dodge_trail_left = 0.0
		dodge_direction = facing
		dodge_cooldown = DODGE_COOLDOWN
		attack_left = 0.0
		attack_buffer_left = 0.0
		invulnerable_left = dodge_left + 0.10

	if Input.is_action_just_pressed("subweapon"):
		_cast_magic()
	if Input.is_action_just_pressed("cycle_weapon"):
		GameState.cycle_weapon()
	if Input.is_action_just_pressed("cycle_armor"):
		GameState.cycle_armor()
	if Input.is_action_just_pressed("cycle_gloves"):
		GameState.cycle_gloves()
	if Input.is_action_just_pressed("cycle_boots"):
		GameState.cycle_boots()
	if Input.is_action_just_pressed("cycle_relic"):
		GameState.cycle_relic()
	if Input.is_action_just_pressed("attack"):
		attack_buffer_left = ATTACK_BUFFER_TIME
	if can_begin_attack(attack_buffer_left, attack_cooldown, dodge_left):
		attack_buffer_left = 0.0
		combo_stage = get_next_combo_stage(combo_stage, combo_window_left)
		combo_window_left = 0.62
		attack_left = ATTACK_TIME
		var weapon: Dictionary = GameState.get_equipped_weapon_data()
		var gloves: Dictionary = GameState.get_equipped_gloves_data()
		var attack_speed_bonus := clampf(float(gloves.get("attack_speed", 0.0)), -0.15, 0.12)
		attack_cooldown = float(weapon.get("speed", 0.19)) * (1.0 - attack_speed_bonus) * (1.35 if combo_stage == 3 else 1.0)
		attack_hit_targets.clear()
		_perform_attack()

	if dodge_left > 0.0:
		dodge_elapsed += delta
		dodge_left = maxf(0.0, dodge_left - delta)
		dodge_trail_left -= delta
		if dodge_trail_left <= 0.0:
			_spawn_dodge_afterimage()
			dodge_trail_left = 0.045
		var dodge_duration := DODGE_TIME + (DASH_UNLOCK_EXTRA_TIME if GameState.has_ability("dash") else 0.0)
		var dodge_phase := clampf(dodge_elapsed / dodge_duration, 0.0, 1.0)
		var dodge_ease := 0.65 + 0.35 * sin(dodge_phase * PI)
		var dash_speed := DODGE_SPEED * (DASH_UNLOCK_SPEED_MULTIPLIER if GameState.has_ability("dash") else 1.0)
		velocity.x = dodge_direction * dash_speed * dodge_ease
	else:
		dodge_trail_left = 0.0
		var acceleration := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		if absf(direction) > 0.01:
			var boots: Dictionary = GameState.get_equipped_boots_data()
			var movement_speed := SPEED * clampf(float(boots.get("speed", 1.0)), 0.85, 1.2)
			velocity.x = move_toward(velocity.x, direction * movement_speed, acceleration * delta)
		else:
			var friction := GROUND_FRICTION if is_on_floor() else AIR_ACCEL * 0.22
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	move_and_slide()

func _resolve_visual_state() -> String:
	if hurt_flash_left > 0.0:
		return "hurt"
	if dodge_left > 0.0:
		return "dodge"
	if attack_left > 0.0:
		return "attack"
	if not is_on_floor():
		return "jump" if velocity.y < -35.0 else "fall"
	if absf(velocity.x) > SPEED * 0.72:
		return "run"
	if absf(velocity.x) > 18.0:
		return "walk"
	return "idle"

static func get_transition_scale(from_state: String, to_state: String, weight: float) -> Vector2:
	var pulse := clampf(weight, 0.0, 1.0)
	match to_state:
		"walk", "run":
			if from_state == "idle":
				return Vector2(1.0 + 0.035 * pulse, 1.0 - 0.025 * pulse)
		"jump":
			if from_state == "idle" or from_state == "walk" or from_state == "run":
				return Vector2(1.0 - 0.025 * pulse, 1.0 + 0.045 * pulse)
		"fall":
			if from_state == "jump":
				return Vector2(1.0 + 0.035 * pulse, 1.0 - 0.035 * pulse)
		"idle":
			if from_state == "run" or from_state == "walk":
				return Vector2(1.0 + 0.055 * pulse, 1.0 - 0.045 * pulse)
		"hurt":
			return Vector2(1.0 + 0.035 * pulse, 1.0 - 0.025 * pulse)
		"dodge":
			return Vector2(1.0 + 0.06 * pulse, 1.0 - 0.05 * pulse)
	return Vector2.ONE

static func get_visual_skew(state: String, phase: float, direction: int) -> float:
	# A restrained shear gives the mane and burgundy cape a sense of drag
	# without changing the Sprite2D texture, pivot, or physics silhouette.
	var facing_sign := -1.0 if direction < 0 else 1.0
	match state:
		"idle":
			return sin(phase * 2.8) * 0.008
		"walk":
			return sin(phase * 11.0) * 0.018 * facing_sign
		"run":
			return -0.035 * facing_sign + sin(phase * 17.0) * 0.025
		"jump":
			return -0.025 * facing_sign
		"fall":
			return 0.018 * facing_sign
		"dodge":
			return -0.055 * facing_sign
		"attack":
			return 0.032 * facing_sign
		"hurt":
			return -0.02 * facing_sign
	return 0.0

static func get_next_combo_stage(current_stage: int, combo_window_remaining: float) -> int:
	return (clampi(current_stage, 0, 3) % 3) + 1 if combo_window_remaining > 0.0 else 1

static func can_begin_attack(buffer_remaining: float, cooldown_remaining: float, dodge_remaining: float) -> bool:
	return buffer_remaining > 0.0 and cooldown_remaining <= 0.0 and dodge_remaining <= 0.0

static func calculate_attack_damage(base_strength: int, weapon_damage: int, stage: int, weapon_kind: String) -> int:
	var normalized_stage := clampi(stage, 1, 3)
	var combo_bonus := 0 if normalized_stage == 1 else (5 if normalized_stage == 2 else 12)
	var kind_bonus := 5 if weapon_kind == "axe" and normalized_stage == 3 else 0
	return maxi(1, base_strength + weapon_damage + combo_bonus + kind_bonus)

static func get_attack_hitbox(weapon_reach: float, combo: int, weapon_kind: String) -> Dictionary:
	var stage := clampi(combo, 1, 3)
	var reach := weapon_reach + float(stage) * 3.0
	var hit_height := 38.0 if weapon_kind == "whip" else 25.0
	var hit_width := weapon_reach * (1.62 if weapon_kind == "whip" else 1.35)
	if weapon_kind == "dagger":
		hit_width *= 0.82
	return {
		"reach": reach,
		"width": hit_width + float(stage) * 4.0,
		"height": hit_height + float(stage) * 2.0
	}

static func is_attack_active(progress: float) -> bool:
	return progress >= ATTACK_ACTIVE_START and progress <= ATTACK_ACTIVE_END

func _perform_attack() -> void:
	# Damage is applied only during the readable middle of the swing,
	# not during anticipation or recovery.
	var attack_progress := 1.0 - clampf(attack_left / ATTACK_TIME, 0.0, 1.0)
	if not is_attack_active(attack_progress):
		return
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	var weapon: Dictionary = GameState.get_equipped_weapon_data()
	var weapon_reach := float(weapon.get("reach", 30.0))
	var weapon_kind := str(weapon.get("kind", "sword"))
	var hitbox := get_attack_hitbox(weapon_reach, combo_stage, weapon_kind)
	shape.size = Vector2(float(hitbox.width), float(hitbox.height))
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + Vector2(facing * float(hitbox.reach), -14))
	query.collision_mask = 2
	query.exclude = [get_rid()]
	var landed_hit := false
	for hit in space.intersect_shape(query, 12):
		var target = hit.collider
		if target.has_method("take_damage") and not attack_hit_targets.has(target.get_rid()):
			attack_hit_targets.append(target.get_rid())
			var weapon_damage := GameState.get_equipped_weapon_damage()
			var total_damage := calculate_attack_damage(GameState.get_total_strength(), weapon_damage, combo_stage, weapon_kind)
			target.take_damage(total_damage)
			_spawn_weapon_impact(target.global_position + Vector2(-facing * 4.0, -18.0), weapon_kind, combo_stage)
			if not landed_hit:
				_trigger_camera_shake(1.7 if combo_stage < 3 else 2.6, 0.075 if combo_stage < 3 else 0.11)
				landed_hit = true

static func get_weapon_impact_color(weapon_kind: String) -> Color:
	match weapon_kind:
		"whip":
			return Color("#a9e58b")
		"axe":
			return Color("#f2b86b")
		"dagger":
			return Color("#b7a0ff")
		_:
			return Color("#fff0c4")

static func get_weapon_impact_scale(weapon_kind: String, combo: int) -> float:
	var base_scale := 0.82
	match weapon_kind:
		"whip":
			base_scale = 0.72
		"axe":
			base_scale = 1.28
		"dagger":
			base_scale = 0.62
	return base_scale * (1.0 + float(clampi(combo, 1, 3) - 1) * 0.16)

func _spawn_weapon_impact(world_position: Vector2, weapon_kind: String, combo: int) -> void:
	var impact := Node2D.new()
	impact.name = "WeaponImpact"
	impact.z_index = 12
	get_tree().current_scene.add_child(impact)
	impact.global_position = world_position
	var color := get_weapon_impact_color(weapon_kind)
	var points := PackedVector2Array([
		Vector2(0, -13), Vector2(3, -4), Vector2(12, -8), Vector2(6, 0),
		Vector2(13, 7), Vector2(3, 5), Vector2(0, 14), Vector2(-3, 5),
		Vector2(-12, 8), Vector2(-6, 0), Vector2(-13, -7), Vector2(-3, -4)
	])
	var flash := Polygon2D.new()
	flash.polygon = points
	flash.color = color
	impact.add_child(flash)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0, -5), Vector2(4, 0), Vector2(0, 5), Vector2(-4, 0)])
	core.color = Color("#fff8df")
	impact.add_child(core)
	var scale_factor := get_weapon_impact_scale(weapon_kind, combo)
	impact.scale = Vector2.ONE * scale_factor * 0.45
	var tween := impact.create_tween()
	tween.set_parallel(true)
	tween.tween_property(impact, "scale", Vector2.ONE * scale_factor, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(impact, "rotation", deg_to_rad(28.0 if weapon_kind == "axe" else 12.0), 0.18)
	tween.tween_property(impact, "modulate:a", 0.0, 0.18).set_delay(0.035)
	tween.finished.connect(impact.queue_free)

func _cast_magic() -> void:
	if magic_cooldown > 0.0 or not GameState.spend_mp(12):
		return
	magic_cooldown = 0.48
	var projectile = MAGIC_PROJECTILE.instantiate()
	projectile.direction = facing
	projectile.damage = GameState.get_total_strength() + 24
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position + Vector2(facing * 18.0, -17.0)

static func get_attack_classification(attack_tier: int) -> Dictionary:
	match attack_tier:
		1:
			return {"name": "aparavel", "parryable": true, "blockable": true, "stamina_multiplier": 1.0}
		2:
			return {"name": "pesado", "parryable": true, "blockable": true, "stamina_multiplier": 1.65}
		3:
			return {"name": "devastador", "parryable": false, "blockable": false, "stamina_multiplier": 0.0}
		_:
			return {"name": "especial", "parryable": false, "blockable": false, "stamina_multiplier": 0.0}

func receive_enemy_attack(amount: int, attack_tier: int, source_position: Vector2, attacker: Node2D = null) -> void:
	var classification := get_attack_classification(attack_tier)
	var shield: Dictionary = GameState.get_equipped_shield_data()
	var from_direction := signf(source_position.x - global_position.x)
	var facing_source := from_direction == 0.0 or int(from_direction) == facing
	if bool(classification.parryable) and parry_window_left > 0.0 and facing_source:
		parry_window_left = 0.0
		var stamina_cost := float(shield.get("stamina_cost", 24.0)) * float(classification.stamina_multiplier) * 0.45
		if shield_stamina >= stamina_cost:
			shield_stamina = minf(float(shield.get("max_stamina", 100.0)), shield_stamina + 18.0)
			parry_success_count += 1
			shield_flash_left = 0.24
			parry_recovery_left = 0.16
			velocity.x = -facing * 38.0
			_trigger_camera_shake(3.2 if attack_tier == 1 else 4.2, 0.12)
			_spawn_parry_impact(source_position + Vector2(0.0, -18.0), attack_tier)
			if is_instance_valid(attacker) and attacker.has_method("apply_parry_stagger"):
				attacker.apply_parry_stagger(0.62 if attack_tier == 1 else 0.42)
			return
	if bool(classification.blockable) and facing_source and shield_stamina > 0.0:
		var cost := float(shield.get("stamina_cost", 24.0)) * float(classification.stamina_multiplier)
		var available_ratio := clampf(shield_stamina / maxf(cost, 1.0), 0.0, 1.0)
		shield_stamina = maxf(0.0, shield_stamina - cost)
		shield_flash_left = 0.10
		var reduction := float(shield.get("block_reduction", 0.62)) * available_ratio
		take_damage(maxi(1, roundi(float(amount) * (1.0 - reduction))))
		return
	take_damage(amount)

func _spawn_parry_impact(world_position: Vector2, attack_tier: int) -> void:
	var impact := Node2D.new()
	impact.name = "PerfectParryImpact"
	impact.z_index = 18
	get_tree().current_scene.add_child(impact)
	impact.global_position = world_position
	var gold := Color("#ffe08a") if attack_tier == 1 else Color("#ffb45f")
	var burst := Polygon2D.new()
	burst.polygon = PackedVector2Array([Vector2(0,-22),Vector2(5,-7),Vector2(20,-12),Vector2(9,0),Vector2(20,12),Vector2(5,7),Vector2(0,22),Vector2(-5,7),Vector2(-20,12),Vector2(-9,0),Vector2(-20,-12),Vector2(-5,-7)])
	burst.color = gold
	impact.add_child(burst)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0,-8),Vector2(8,0),Vector2(0,8),Vector2(-8,0)])
	core.color = Color("#fff9df")
	impact.add_child(core)
	impact.scale = Vector2(0.25, 0.25)
	var tween := impact.create_tween()
	tween.set_parallel(true)
	tween.tween_property(impact, "scale", Vector2(1.35, 1.35), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(impact, "rotation", 0.65, 0.24)
	tween.tween_property(impact, "modulate:a", 0.0, 0.24).set_delay(0.04)
	tween.finished.connect(impact.queue_free)

func take_damage(amount: int) -> void:
	if invulnerable_left > 0.0:
		return
	GameState.damage(maxi(1, amount - GameState.get_total_defense()))
	health = GameState.current_health
	max_health = GameState.get_effective_max_health()
	invulnerable_left = 0.65
	hurt_flash_left = 0.18
	_trigger_camera_shake(4.5, 0.17)
	health_changed.emit(health, max_health)
	if health == 0:
		GameState.current_health = GameState.get_effective_max_health()
		GameState.save_game()
		GameState.set_transition_spawn(GameState.checkpoint_position)
		var current_scene := get_tree().current_scene
		if current_scene != null and current_scene.scene_file_path == GameState.checkpoint_scene_path:
			get_tree().reload_current_scene()
		else:
			var scene_change := get_tree().change_scene_to_file(GameState.checkpoint_scene_path)
			if scene_change != OK:
				GameState.consume_transition_spawn(GameState.checkpoint_position)
				get_tree().reload_current_scene()

static func get_attack_visual_profile(weapon_kind: String) -> Dictionary:
	match weapon_kind:
		"whip":
			return {"reach": 1.48, "span": 1.42, "width": 1.35, "trails": 2}
		"axe":
			return {"reach": 0.94, "span": 0.92, "width": 2.15, "trails": 1}
		"dagger":
			return {"reach": 0.72, "span": 0.76, "width": 0.82, "trails": 2}
		_:
			return {"reach": 1.0, "span": 1.0, "width": 1.0, "trails": 1}

func _draw() -> void:
	# Small ground particles make acceleration, landing and dodge feel physical.
	if is_on_floor() and absf(velocity.x) > 65.0:
		var dust_phase := fposmod(visual_time * 9.0, 1.0)
		var dust_alpha := 0.42 * (1.0 - dust_phase)
		var dust_x := -facing * (10.0 + dust_phase * 12.0)
		draw_circle(Vector2(dust_x, -2.0), 1.5 + dust_phase * 1.4, Color(0.72, 0.68, 0.60, dust_alpha))
		draw_circle(Vector2(dust_x - facing * 5.0, -1.0), 1.0 + dust_phase, Color(0.82, 0.77, 0.68, dust_alpha * 0.7))
	if landing_squash > 0.35:
		var impact_alpha := minf(0.5, landing_squash * 0.5)
		draw_arc(Vector2(0, -1), 13.0 + (1.0 - landing_squash) * 12.0, PI, TAU, 14, Color(0.86, 0.80, 0.68, impact_alpha), 1.5, false)
	if parry_window_left > 0.0 or shield_flash_left > 0.0:
		var shield_alpha := 0.92 if shield_flash_left > 0.0 else 0.56
		var shield_center := Vector2(facing * 13.0, -31.0)
		var shield_points := PackedVector2Array([shield_center + Vector2(-5,-13), shield_center + Vector2(6,-11), shield_center + Vector2(11,-1), shield_center + Vector2(5,13), shield_center + Vector2(-5,10), shield_center + Vector2(-10,0)])
		draw_colored_polygon(shield_points, Color(1.0, 0.78, 0.32, shield_alpha))
		draw_arc(shield_center, 16.0, -1.15, 1.15, 12, Color(1.0, 0.94, 0.70, shield_alpha), 2.0, true)
	if attack_left <= 0.0:
		return
	var weapon: Dictionary = GameState.get_equipped_weapon_data()
	var weapon_kind := str(weapon.get("kind", "sword"))
	var profile := get_attack_visual_profile(weapon_kind)
	var attack_progress := 1.0 - clampf(attack_left / ATTACK_TIME, 0.0, 1.0)
	var active := is_attack_active(attack_progress)
	# Anticipation is restrained; the brightest trail coincides with the
	# exact central interval in which the hitbox can connect.
	var intensity := 0.22
	if active:
		intensity = 0.88 + sin((attack_progress - ATTACK_ACTIVE_START) / (ATTACK_ACTIVE_END - ATTACK_ACTIVE_START) * PI) * 0.12
	elif attack_progress > ATTACK_ACTIVE_END:
		intensity = maxf(0.12, 0.72 * (1.0 - attack_progress) / (1.0 - ATTACK_ACTIVE_END))
	var center := Vector2(facing * 18.0, -15.0)
	var span := 1.15 * float(profile.span)
	var start_angle := -span if facing > 0 else PI + span
	var end_angle := span if facing > 0 else PI - span
	var reach := (29.0 + float(combo_stage) * 5.0) * float(profile.reach)
	var slash_color: Color = get_weapon_impact_color(weapon_kind)
	if combo_stage == 3:
		slash_color = Color("#9fe7ff")
	slash_color.a = intensity
	var slash_width := (2.0 + sin(attack_progress * PI) * 2.0) * float(profile.width)
	draw_arc(center, reach, start_angle, end_angle, 18, slash_color, slash_width + float(combo_stage) * 0.35, false)
	if int(profile.trails) > 1:
		var secondary_color := slash_color
		secondary_color.a = intensity * 0.48
		var secondary_reach := reach * (0.82 if weapon_kind == "dagger" else 0.91)
		var secondary_center := center + Vector2(0.0, 4.0 if weapon_kind == "whip" else -4.0)
		draw_arc(secondary_center, secondary_reach, start_angle + 0.10, end_angle - 0.10, 14, secondary_color, maxf(1.0, slash_width * 0.58), false)
	var blade_start := center + Vector2(facing * 10.0, -18.0)
	var blade_end := center + Vector2(facing * reach, 0.0)
	draw_line(blade_start, blade_end, Color(0.88, 0.94, 0.96, intensity), maxf(1.0, slash_width * 0.72))
	if weapon_kind == "whip":
		var lash := center + Vector2(facing * reach * 1.12, 7.0)
		draw_line(center + Vector2(facing * reach * 0.52, -4.0), lash, Color(0.72, 0.92, 0.55, intensity * 0.85), 1.5)
	elif weapon_kind == "axe":
		draw_line(center + Vector2(facing * reach * 0.72, -15.0), center + Vector2(facing * reach * 0.92, 5.0), Color(1.0, 0.83, 0.55, intensity), 3.0 + float(combo_stage))
	elif weapon_kind == "dagger":
		draw_arc(center + Vector2(0.0, -5.0), reach * 0.76, start_angle, end_angle, 12, Color(0.76, 0.68, 1.0, intensity * 0.72), 1.2, false)
	if combo_stage == 3:
		draw_arc(center, reach + 7.0, start_angle + 0.15, end_angle - 0.15, 16, Color(0.55, 0.79, 0.92, intensity * 0.78), 2.0, false)

func _spawn_dodge_afterimage() -> void:
	var trail := Sprite2D.new()
	trail.texture = sprite.texture
	trail.texture_filter = sprite.texture_filter
	trail.hframes = sprite.hframes
	trail.vframes = sprite.vframes
	trail.frame = sprite.frame
	trail.flip_h = sprite.flip_h
	trail.centered = sprite.centered
	trail.offset = sprite.offset
	get_tree().current_scene.add_child(trail)
	trail.global_position = sprite.global_position
	trail.global_rotation = sprite.global_rotation
	trail.global_scale = sprite.global_scale
	trail.z_index = sprite.z_index - 1
	trail.modulate = Color(0.68, 0.80, 1.0, 0.32)
	var fade := trail.create_tween()
	fade.set_parallel()
	fade.tween_property(trail, "modulate:a", 0.0, 0.16)
	fade.tween_property(trail, "scale", trail.scale * 1.035, 0.16)
	fade.finished.connect(trail.queue_free)

func _trigger_camera_shake(strength: float, duration: float) -> void:
	if strength >= camera_shake or camera_shake_left <= 0.0:
		camera_shake = strength
		camera_shake_duration = duration
		camera_shake_left = duration
	else:
		camera_shake_left = maxf(camera_shake_left, duration)

func _sync_equipment_stats() -> void:
	max_health = GameState.get_effective_max_health()
	GameState.current_health = mini(GameState.current_health, max_health)
	GameState.current_mp = mini(GameState.current_mp, GameState.get_effective_max_mp())
	health = GameState.current_health
	health_changed.emit(health, max_health)
