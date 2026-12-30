class_name FxTelegraph
extends Node2D


enum Shape{CIRCLE, CONE, LINE}

var shape := Shape.CIRCLE
var radius := 40.0
var width := 32.0
var dir_angle := 0.0
var half_angle := 0.6
var duration := 1.0
var t := 0.0

const FILL := Color(0.9, 0.1, 0.05, 0.2)
const INNER := Color(0.95, 0.15, 0.08, 0.38)
const EDGE := Color(1.0, 0.25, 0.15, 0.9)
const GLOW := Color(1.0, 0.9, 0.55)


@onready var _feedback := SceneFeedback.of(self)


func _ready() -> void:
	_feedback.play(&"enemy_warn", -3.0)

	var mid := Vector2.ZERO if shape == Shape.CIRCLE else Vector2.from_angle(dir_angle) * radius * 0.5
	var r := radius * (1.15 if shape == Shape.CIRCLE else 0.7)
	LightSource.attach(self, Color(1.0, 0.75, 0.7), r, 0.45, 0.0, mid)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if t >= duration + 0.05:
		queue_free()


func _draw() -> void:
	var p := clampf(t / duration, 0.0, 1.0)

	var edge := EDGE if p < 0.8 or int(t * 20.0) % 2 == 0 else Color(1, 0.8, 0.6)
	var hl := Time.get_ticks_msec() < _feedback.highlight_until
	if hl:
		var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.02)
		modulate = Color(1.0 + 0.6 * k, 1.0 + 0.6 * k, 1.0 + 0.4 * k)
		_draw_glow(Color(GLOW, 0.55 + 0.45 * k))
	else:
		modulate = Color.WHITE
	if shape == Shape.CIRCLE:
		PrimDraw.disc(self, Vector2.ZERO, radius, FILL, Vector2.ONE, _segs(radius))
		if p > 0.02:
			PrimDraw.disc(self, Vector2.ZERO, radius * p, INNER, Vector2.ONE, _segs(radius * p))
		PrimDraw.arc(self, Vector2.ZERO, radius, 0.0, TAU, 40, edge, 1.0)
	elif shape == Shape.LINE:
		var outline := _bar(radius)
		PrimDraw.fill(self, outline, FILL)
		if p > 0.05:
			PrimDraw.fill(self, _bar(radius * p), INNER)
		PrimDraw.line(self, outline, edge, 1.0, true)
	else:
		var outline := _cone(radius)
		PrimDraw.fill(self, outline, FILL)
		if p > 0.05:
			PrimDraw.fill(self, _cone(radius * p), INNER)
		PrimDraw.line(self, outline, edge, 1.0, true)


static func _segs(r: float) -> int:
	return clampi(roundi(r * 0.4), 16, 48)


func _draw_glow(c: Color) -> void:
	if shape == Shape.CIRCLE:
		PrimDraw.arc(self, Vector2.ZERO, radius + 2.0, 0.0, TAU, 40, c, 2.0)
		return
	var outline := _bar(radius + 2.0) if shape == Shape.LINE else _cone(radius + 2.0)
	PrimDraw.line(self, outline, c, 2.0, true)


func _bar(length: float) -> PackedVector2Array:
	var d := Vector2.from_angle(dir_angle)
	var side := d.orthogonal() * width * 0.5
	return PackedVector2Array([side, d * length + side, d * length - side, - side])


func _cone(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2.ZERO])
	var n := 12
	for k in n + 1:
		var a := dir_angle - half_angle + 2.0 * half_angle * k / n
		pts.append(Vector2.from_angle(a) * r)
	return pts
