class_name AdventureJoystick
extends "res://framework/input/joystick.gd"


func _draw() -> void:
	var center: Vector2 = _center - global_position
	var knob: Vector2 = _knob if active else keyboard_vec.limit_length(1.0) * base_radius
	var opacity: float = alpha if active or not follow else alpha * 0.5

	var base_tex: Texture2D = UiKit.tex("ring_stick_down" if active else "ring_stick")
	var k: float = base_radius * 2.0 / base_tex.get_width()
	draw_circle(center, base_radius - 6.0 * k, Color(0.1, 0.07, 0.06, 0.45 * opacity), true, -1.0, true)
	draw_texture_rect(base_tex, Rect2(center - Vector2(base_radius, base_radius), Vector2(base_radius, base_radius) * 2.0), false, Color(1, 1, 1, 0.85 * opacity))
	var knob_tex: Texture2D = UiKit.tex("knob")
	var kr: float = knob_tex.get_width() * 0.5 * k
	draw_texture_rect(knob_tex, Rect2((center + knob - Vector2(kr, kr)).round(), Vector2(kr, kr) * 2.0), false, Color(1, 1, 1, 0.9 * opacity))
