class_name FxRing
extends Fx


var r0 := 4.0
var r1 := 40.0
var width0 := 5.0
var arc_from := 0.0
var arc_to := TAU
var flash_fill := 0.0
var echo := false
var colors: Array = [Color(1, 1, 0.94), Color(0.96, 0.85, 0.55), Color(0.75, 0.55, 0.3), Color(0.45, 0.3, 0.16)]


func _draw() -> void:
	var p := progress()
	var r := lerpf(r0, r1, 1.0 - (1.0 - p) * (1.0 - p))
	var w := maxf(roundf(width0 * (1.0 - p * 0.8)), 1.0)
	var points := maxi(int((arc_to - arc_from) * r / 3.0), 12)
	var c := Fx.pick(colors, p)
	if flash_fill > 0.0 and frame == 0:
		if arc_to - arc_from >= TAU - 0.01:
			draw_circle(Vector2.ZERO, r, Color(colors[0], flash_fill))
		else:
			var fan := PackedVector2Array([Vector2.ZERO])
			for k in points + 1:
				fan.append(Vector2.from_angle(lerpf(arc_from, arc_to, float(k) / points)) * r)
			draw_colored_polygon(fan, Color(colors[0], flash_fill))
	draw_arc(Vector2.ZERO, r, arc_from, arc_to, points, c, w)
	if echo and r - w * 2.0 - 2.0 > 2.0:
		var inner := Fx.pick(colors, minf(p + 0.3, 1.0))
		draw_arc(Vector2.ZERO, r - w - 3.0, arc_from, arc_to, points, inner, maxf(w * 0.5, 1.0))
