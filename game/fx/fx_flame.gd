class_name FxFlame
extends Node2D


var dir := Vector2.RIGHT
var reach := 80.0
var half := 0.5
var life := 0.24

var _t := 0.0


func _ready() -> void:
	material = FxLib.add_mat()


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := _t / life
	var c: Array = FxSpell.PAL["fire"]
	var layers := [[1.0, 1.0, Color(c[2], 0.55)], [0.8, 0.7, Color(c[1], 0.7)], [0.5, 0.4, Color(c[0], 0.75)]]
	for L in layers:
		var r: float = reach * float(L[0]) * (0.6 + 0.4 * minf(k * 3.0, 1.0))
		var h: float = half * float(L[1])
		var pts := PackedVector2Array([Vector2.ZERO])
		var n := 9
		for i in n + 1:
			var a := dir.angle() - h + 2.0 * h * i / n
			var jag := randf_range(0.75, 1.05) if i % 2 else 1.0
			pts.append(Vector2.from_angle(a) * r * jag)
		draw_colored_polygon(pts, L[2])
