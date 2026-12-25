extends Node2D

const BACKDROP: Texture2D = preload("res://assets/village_background.svg")
const WORLD_WIDTH := 1800.0

var ambience_time := 0.0

func _ready() -> void:
	# On a fresh launch, resume at the last shrine instead of always restarting
	# the campaign from the village.
	var has_arrival_spawn := GameState.pending_transition_spawn.x >= 0.0 and GameState.pending_transition_spawn.y >= 0.0
	if not has_arrival_spawn and GameState.checkpoint_scene_path != scene_file_path:
		GameState.set_transition_spawn(GameState.checkpoint_position)
		get_tree().call_deferred("change_scene_to_file", GameState.checkpoint_scene_path)
		return
	if not has_arrival_spawn:
		GameState.set_transition_spawn(GameState.checkpoint_position)
	GameState.visit_region("World")
	$Player.add_to_group("player")
	$Player.position = GameState.consume_transition_spawn($Player.position)
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	queue_redraw()

func _draw() -> void:
	# One continuous, hand-composed panorama: no visibly repeated 640px panels.
	draw_texture(BACKDROP, Vector2.ZERO)

	# Small drifting fireflies add life without obscuring the pixel-art silhouettes.
	for i in range(18):
		var x := fposmod(float(i) * 103.0 + ambience_time * (5.0 + float(i % 3) * 2.0), WORLD_WIDTH)
		var y := 205.0 + sin(ambience_time * 1.2 + float(i) * 1.7) * 17.0 + float(i % 4) * 9.0
		var pulse := 0.35 + 0.35 * (0.5 + 0.5 * sin(ambience_time * 2.4 + float(i)))
		draw_rect(Rect2(Vector2(roundf(x), roundf(y)), Vector2(2, 2)), Color(1.0, 0.78, 0.43, pulse))

	# A restrained ground-edge glint keeps the playable floor readable.
	draw_rect(Rect2(0, 298, WORLD_WIDTH, 2), Color("#d4b17d"))
	draw_rect(Rect2(0, 301, WORLD_WIDTH, 2), Color("#171b22"))
