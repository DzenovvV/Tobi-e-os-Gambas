extends CharacterBody2D

const SPEED := 42.0
const GRAVITY := 900.0
var health := 50
var direction := -1
var attack_timer := 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player:
		var distance := player.global_position.x - global_position.x
		if absf(distance) < 150.0:
			direction = 1 if distance > 0.0 else -1
			velocity.x = direction * SPEED
			attack_timer -= delta
			if absf(distance) < 25.0 and attack_timer <= 0.0:
				if player.has_method("take_damage"):
					player.take_damage(10)
				attack_timer = 1.0
		else:
			velocity.x = move_toward(velocity.x, 0.0, SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta)

	move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		if is_in_group("forest_quest_enemy"):
			GameState.register_enemy_defeat()
		GameState.add_experience(35)
		GameState.add_coins(8)
		queue_free()
