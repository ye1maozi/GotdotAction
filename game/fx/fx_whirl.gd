class_name FxWhirl
extends Fx


var radius := 30.0
var main := Color(0.96, 0.88, 0.6)
var core := Color(1, 1, 0.94)
var fade := Color(0.6, 0.45, 0.25)
var disc := Color(1.0, 0.85, 0.55, 0.1)
var _stopping := false
var _stop_t := 0.0


func _init() -> void:
	loop = true
	frames = 8
	fps = 24.0


func stop() -> void:
	_stopping = true


func _tick(delta: float) -> void:
	if _stopping:
		_stop_t += delta
		if _stop_t > 0.1:
			queue_free()


func _draw() -> void:
	var base := float(frame % frames) * TAU / frames
	draw_set_transform(Vector2(0, -9), 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, radius, disc)
	for k in 2:
		var a0 := base + k * PI
		draw_arc(Vector2.ZERO, radius, a0 - 2.2, a0 - 1.5, 8, Color(fade, 0.5), 1.0)
		draw_arc(Vector2.ZERO, radius, a0 - 1.5, a0 - 0.8, 8, fade, 2.0)
		draw_arc(Vector2.ZERO, radius, a0 - 0.8, a0, 10, main, 4.0)
		draw_arc(Vector2.ZERO, radius - 1.0, a0 - 0.4, a0, 6, core, 2.0)

		draw_arc(Vector2.ZERO, radius + 6.0, a0 + 0.9, a0 + 1.6, 6, Color(main, 0.45), 1.0)
		draw_arc(Vector2.ZERO, radius - 8.0, a0 - 1.0, a0 - 0.3, 6, Color(main, 0.35), 1.0)
	draw_set_transform(Vector2.ZERO)
