extends Area2D

@export var speed := 330.0
var direction := 1
var damage := 30
var lifetime := 0.0
var hit_ids: Array[RID] = []

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	lifetime += delta
	position.x += float(direction) * speed * delta
	if lifetime >= 1.8:
		queue_free()
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color("#5dd7ee", 0.22))
	draw_circle(Vector2.ZERO, 4.5, Color("#79eaff"))
	draw_circle(Vector2(-float(direction) * 4.0, 0), 2.0, Color("#f0ffff"))
	draw_line(Vector2(-float(direction) * 7.0, 0), Vector2(-float(direction) * 18.0, 0), Color("#6acfe9", 0.55), 2.0)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and not hit_ids.has(body.get_rid()):
		hit_ids.append(body.get_rid())
		body.take_damage(damage)
		queue_free()
