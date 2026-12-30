class_name FxSlash
extends Fx


var radius := 22.0
var thickness := 7.0
var dir_angle := 0.0
var spread := deg_to_rad(150.0)
var clockwise := true
var colors: Array = [Color(0.96, 0.88, 0.6), Color(0.88, 0.72, 0.44), Color(0.68, 0.5, 0.28), Color(0.45, 0.32, 0.18)]
var core := Color(1, 1, 0.94)
var glow := Color(1.0, 0.8, 0.45)
var speed_lines := 3

const WIDTHS := [1.0, 0.85, 0.55, 0.3, 0.18, 0.1]
const TAIL := [0.0, 0.1, 0.3, 0.55, 0.75, 0.88]


func _init() -> void:
	frames = 4
	fps = 16.0


func _draw() -> void:
	var f := mini(frame, WIDTHS.size() - 1)
	var w: float = thickness * WIDTHS[f]
	var t0: float = TAIL[f]
	if f <= 2:
		_crescent(radius + 3.0, w + 5.0, t0, Color(glow, 0.3 - f * 0.08))
	_crescent(radius, w, t0, Fx.pick(colors, progress()))
	if f <= 1:
		_crescent(radius - 1.0, w * 0.45, t0 + 0.08, core)
	if f <= 1:
		for k in speed_lines:
			var r := radius + 4.0 + k * 3.0
			var s0 := clampf(t0 + 0.25 + k * 0.12, 0.0, 1.0)
			var s1 := clampf(s0 + 0.35 - k * 0.08, 0.0, 1.0)
			var pts := PackedVector2Array()
			for j in 7:
				pts.append(Vector2.from_angle(_angle_at(lerpf(s0, s1, j / 6.0))) * r)
			draw_polyline(pts, Color(colors[1], 0.8 - k * 0.2), 1.0)


func _crescent(r: float, w: float, t0: float, color: Color) -> void:
	var n := 16
	var pts := PackedVector2Array()
	for k in n + 1:
		var s := lerpf(t0, 1.0, float(k) / n)
		pts.append(Vector2.from_angle(_angle_at(s)) * r)
	for k in range(n, -1, -1):
		var s := lerpf(t0, 1.0, float(k) / n)
		var ww := maxf(w * sin(PI * s), 0.6)
		pts.append(Vector2.from_angle(_angle_at(s)) * (r - ww))
	draw_colored_polygon(pts, color)


func _angle_at(s: float) -> float:
	var half := spread * 0.5
	return dir_angle - half + spread * s if clockwise else dir_angle + half - spread * s
