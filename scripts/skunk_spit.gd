extends Area2D

@export var speed := 185.0
@export var damage := 8
var direction := -1
var lifetime := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	lifetime += delta
	global_position.x += float(direction) * speed * delta
	if lifetime >= 2.2:
		queue_free()
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color("#8ebd58", 0.22))
	draw_circle(Vector2.ZERO, 4.5, Color("#b7d86a"))
	draw_circle(Vector2(-direction * 2.0, -2.0), 1.5, Color("#eff5b0"))
	draw_arc(Vector2.ZERO, 10.0, -1.2, 1.2, 10, Color("#c3df75", 0.75), 1.5)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
