class_name AshFall
extends Node2D


const COUNT := 70
const VIEW := Vector2(660.0, 380.0)
const DRAW_EVERY := 0.07
const COL_NEAR := Color(0.95, 0.93, 0.9, 0.95)
const COL_FAR := Color(0.75, 0.72, 0.7, 0.8)

var cam: Camera2D

var _pts := PackedVector2Array()
var _speed := PackedFloat32Array()
var _t := 0.0
var _draw_t := 0.0


func _ready() -> void:
	z_index = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("ash")
	for i in COUNT:
		_pts.append(Vector2(rng.randf_range(-0.5, 0.5) * VIEW.x, rng.randf_range(-0.5, 0.5) * VIEW.y))
		_speed.append(rng.randf_range(10.0, 26.0))


func _process(delta: float) -> void:
	_t += delta
	_draw_t -= delta
	if _draw_t > 0.0:
		return
	_draw_t = DRAW_EVERY
	if cam != null:
		position = cam.get_screen_center_position().round()
	for i in COUNT:
		var p := _pts[i]
		p.y += _speed[i] * DRAW_EVERY
		p.x += sin(_t * 0.7 + float(i)) * 3.0 * DRAW_EVERY - 4.0 * DRAW_EVERY
		if p.y > VIEW.y * 0.5:
			p.y -= VIEW.y
		if p.x < - VIEW.x * 0.5:
			p.x += VIEW.x
		_pts[i] = p
	queue_redraw()


func _draw() -> void:
	for i in COUNT:
		var big := _speed[i] > 18.0
		draw_rect(Rect2(_pts[i].round(), Vector2(2, 1) if big else Vector2.ONE), COL_NEAR if big else COL_FAR)
