class_name FxAura
extends Fx


var duration := 10.0
var radius := 12.0
var color := Color(0.9, 0.25, 0.1)
var core := Color(1.0, 0.6, 0.3)
var _embers: Array = []
var _ember_t := 0.0


func _init() -> void:
	loop = true
	fps = 8.0


func _tick(delta: float) -> void:
	if time >= duration:
		queue_free()
		return
	_ember_t -= delta
	if _ember_t <= 0.0 and delta > 0.0:
		_ember_t = 0.07
		var a := randf() * TAU
		_embers.append([Vector2(cos(a) * radius, sin(a) * radius * 0.4).round(), 0.5])
	var alive: Array = []
	for e in _embers:
		e[1] -= delta
		e[0] += Vector2(0, -28.0 * delta)
		if e[1] > 0.0:
			alive.append(e)
	_embers = alive
	queue_redraw()


func _draw() -> void:

	if duration - time < 1.0 and frame % 2 == 0:
		return
	var r := radius + float(frame % 2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.42))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, color, 2.0)
	draw_arc(Vector2.ZERO, r - 2.0, 0.0, TAU, 32, Color(core, 0.6), 1.0)
	draw_set_transform(Vector2.ZERO)
	for e in _embers:
		var p: Vector2 = e[0]
		draw_rect(Rect2(p.round(), Vector2.ONE), core if e[1] > 0.25 else color)
