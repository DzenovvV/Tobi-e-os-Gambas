extends RefCounted

static func spawn(source: Node2D, amount: int, critical: bool = false) -> void:
	if amount <= 0 or not is_instance_valid(source):
		return
	var scene_root := source.get_tree().current_scene
	if scene_root == null:
		return
	var number := Label.new()
	number.text = str(amount)
	number.size = Vector2(64.0, 24.0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 14 if critical else 12)
	number.add_theme_color_override("font_color", Color("#9fe7ff") if critical else Color("#fff0c4"))
	number.add_theme_color_override("font_shadow_color", Color("#17121b"))
	number.add_theme_constant_override("shadow_offset_x", 1)
	number.add_theme_constant_override("shadow_offset_y", 1)
	number.add_theme_constant_override("outline_size", 3)
	number.add_theme_color_override("font_outline_color", Color("#241b22"))
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene_root.add_child(number)
	number.global_position = source.global_position + Vector2(-32.0, -48.0)
	var drift := -20.0 - minf(float(amount), 80.0) * 0.06
	var tween := number.create_tween()
	tween.set_parallel(true)
	tween.tween_property(number, "position:y", number.position.y + drift, 0.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "modulate:a", 0.0, 0.46).set_delay(0.12)
	tween.finished.connect(number.queue_free)
