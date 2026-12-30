class_name FxFlare
extends Fx


var size := 10.0
var thickness := 2.0
var angle := 0.0
var stretch := 1.6
var diagonal := false
var color := Color(1.0, 0.9, 0.55)
var core := Color(1, 1, 1)

const SCALES := [1.0, 0.6, 0.3]


func _init() -> void:
	frames = 3
	fps = 20.0


func _draw() -> void:
	var k: float = SCALES[mini(frame, SCALES.size() - 1)]
	var long := size * stretch * k
	var short := size * k
	var w := maxf(roundf(thickness * k), 1.0)
	var main_dir := Vector2.from_angle(angle)
	var side_dir := main_dir.orthogonal()
	_spike(main_dir, long, w)
	_spike(side_dir, short, w)
	if diagonal:
		_spike(main_dir.rotated(PI / 4.0), short * 0.6, maxf(w - 1.0, 1.0))
		_spike(main_dir.rotated( - PI / 4.0), short * 0.6, maxf(w - 1.0, 1.0))
	if frame == 0:
		draw_circle(Vector2.ZERO, roundf(size * 0.35), core)
	else:
		draw_circle(Vector2.ZERO, maxf(roundf(size * 0.2 * k), 1.0), color)


func _spike(dir: Vector2, length: float, w: float) -> void:
	var n := dir.orthogonal() * w
	draw_colored_polygon(PackedVector2Array([dir * length, n, - dir * length, - n]), color)
	if frame == 0:
		var n2 := dir.orthogonal() * maxf(w * 0.5, 0.5)
		draw_colored_polygon(PackedVector2Array([dir * length * 0.7, n2, - dir * length * 0.7, - n2]), core)
