extends Area2D

@export_enum("coin", "heart", "experience", "ability", "weapon", "mana", "armor", "relic") var pickup_type := "coin"
@export var amount := 10
@export var item_id := ""
@export var item_name := ""

var bob_time := 0.0
var base_y := 0.0

func _ready() -> void:
	base_y = position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	bob_time += delta
	position.y = base_y + sin(bob_time * 3.0) * 2.0
	queue_redraw()

func _draw() -> void:
	match pickup_type:
		"coin":
			draw_rect(Rect2(-4, -6, 8, 12), Color("#e9b84b"))
			draw_rect(Rect2(-2, -4, 3, 8), Color("#fff0a3"))
		"heart":
			draw_rect(Rect2(-6, -4, 5, 5), Color("#d94c58"))
			draw_rect(Rect2(1, -4, 5, 5), Color("#d94c58"))
			draw_rect(Rect2(-4, 0, 8, 5), Color("#d94c58"))
			draw_rect(Rect2(-2, 4, 4, 3), Color("#d94c58"))
		"experience":
			draw_rect(Rect2(-4, -6, 8, 12), Color("#66c6d4"))
			draw_rect(Rect2(-2, -3, 4, 6), Color("#d9ffff"))
		"mana":
			draw_circle(Vector2.ZERO, 7.0, Color("#347da8"))
			draw_circle(Vector2.ZERO, 3.0, Color("#b7f3ff"))
		"ability":
			draw_colored_polygon(PackedVector2Array([Vector2(0, -9), Vector2(8, 0), Vector2(0, 9), Vector2(-8, 0)]), Color("#7956ad"))
			draw_rect(Rect2(-2, -5, 4, 10), Color("#e5c47b"))
			draw_rect(Rect2(-5, -2, 10, 4), Color("#e5c47b"))
		"weapon":
			draw_colored_polygon(PackedVector2Array([Vector2(0, -10), Vector2(4, -3), Vector2(2, 5), Vector2(-2, 5), Vector2(-4, -3)]), Color("#b8d2df"))
			draw_rect(Rect2(-2, 4, 4, 7), Color("#805638"))
			draw_rect(Rect2(-5, 5, 10, 2), Color("#d8b36d"))
		"armor":
			draw_colored_polygon(PackedVector2Array([Vector2(-7, -6), Vector2(-3, -9), Vector2(0, -6), Vector2(3, -9), Vector2(7, -6), Vector2(6, 5), Vector2(0, 9), Vector2(-6, 5)]), Color("#658c9b"))
			draw_rect(Rect2(-2, -5, 4, 11), Color("#d0b57d"))
		"relic":
			draw_circle(Vector2.ZERO, 8.0, Color("#b98b45"))
			draw_circle(Vector2.ZERO, 5.0, Color("#2c2635"))
			draw_colored_polygon(PackedVector2Array([Vector2(0, -5), Vector2(4, 0), Vector2(0, 5), Vector2(-4, 0)]), Color("#f0d68b"))
		_:
			draw_rect(Rect2(-5, -5, 10, 10), Color("#a98ae6"))
			draw_rect(Rect2(-2, -2, 4, 4), Color("#f1e8ff"))

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	match pickup_type:
		"coin":
			GameState.add_coins(amount)
		"heart":
			GameState.heal(amount)
		"experience":
			GameState.add_experience(amount)
		"ability":
			GameState.unlock_ability(item_id)
			GameState.add_item(item_name if item_name != "" else item_id)
		"weapon":
			if item_id != "":
				GameState.add_weapon(item_id)
			else:
				GameState.add_item(item_name)
		"armor":
			GameState.add_armor(item_id)
		"relic":
			GameState.add_relic(item_id)
		"mana":
			GameState.restore_mp(amount)
	queue_free()
