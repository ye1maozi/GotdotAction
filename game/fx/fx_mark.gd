class_name FxMark
extends Node2D


var radius := 16.0
var color := Color(0.1, 0.05, 0.03, 0.5)
var life := 2.5

var _t := 0.0
var _notches: Array = []


func _ready() -> void:
	z_index = -1
	for i in 6:
		_notches.append([randf() * TAU, randf_range(0.6, 0.85)])


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	if int(_t * 4.0) != int((_t - delta) * 4.0):
		queue_redraw()


func _draw() -> void:
	var left := 1.0 - _t / life
	if left < 0.1 and int(_t * 16.0) % 2 == 0:
		return
	var step := ceilf(left * 3.0) / 3.0
	var c := Color(color, color.a * step)
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		var k := 1.0
		for n in _notches:
			if absf(angle_difference(a, n[0])) < 0.25:
				k = n[1]
		pts.append(Vector2(cos(a), sin(a) * 0.5) * radius * k)
	draw_colored_polygon(pts, c)
	draw_colored_polygon(PackedVector2Array(Array(pts).map( func(v): return v * 0.55)), Color(c, c.a * 0.8))
