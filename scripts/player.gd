extends CharacterBody2D

signal health_changed(current: int, maximum: int)

const SPEED := 150.0
const JUMP_VELOCITY := -330.0
const GRAVITY := 900.0
const DODGE_SPEED := 360.0
const DODGE_TIME := 0.20
const ATTACK_TIME := 0.16

@export var max_health := 100
var health := 100
var facing := 1
var dodge_left := 0.0
var attack_left := 0.0
var attack_cooldown := 0.0
var invulnerable_left := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	health = GameState.current_health
	max_health = GameState.max_health
	health_changed.emit(health, max_health)
	_register_key_action("move_left", KEY_A)
	_register_key_action("move_left", KEY_LEFT)
	_register_key_action("move_right", KEY_D)
	_register_key_action("move_right", KEY_RIGHT)
	_register_key_action("jump", KEY_SPACE)
	_register_key_action("dodge", KEY_SHIFT)
	_register_key_action("attack", KEY_J)
	_register_key_action("interact", KEY_E)

func _register_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerable_left = maxf(0.0, invulnerable_left - delta)
	attack_left = maxf(0.0, attack_left - delta)

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
		sprite.flip_h = facing < 0

	if Input.is_action_just_pressed("dodge") and dodge_left <= 0.0:
		dodge_left = DODGE_TIME
		invulnerable_left = DODGE_TIME + 0.08

	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		attack_left = ATTACK_TIME
		attack_cooldown = 0.38
		_perform_attack()

	if dodge_left > 0.0:
		dodge_left -= delta
		velocity.x = facing * DODGE_SPEED
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED * 9.0 * delta)

	move_and_slide()

func _perform_attack() -> void:
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(38, 30)
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + Vector2(facing * 25, -14))
	query.collision_mask = 2
	query.exclude = [get_rid()]
	for hit in space.intersect_shape(query, 8):
		var target = hit.collider
		if target.has_method("take_damage"):
			target.take_damage(GameState.strength + 15)

func take_damage(amount: int) -> void:
	if invulnerable_left > 0.0:
		return
	GameState.damage(maxi(1, amount - GameState.defense))
	health = GameState.current_health
	max_health = GameState.max_health
	invulnerable_left = 0.65
	health_changed.emit(health, max_health)
	if health == 0:
		GameState.current_health = GameState.max_health
		get_tree().reload_current_scene()
