class_name FloodRing
extends Node2D


const TICK := 0.5
const DRAW_EVERY := 0.1
const DRAIN_TIME := 1.5

var room := Rect2()
var final_rect := Rect2()
var time := 30.0
var damage_ratio := 0.015
var slow := 0.3
var level := 1

var _t := 0.0
var _tick := 0.0
var _draw_t := 0.0
var _drain := -1.0
var _safe := Rect2()


func _ready() -> void:
	_safe = room


func drain() -> void:
	if _drain < 0.0:
		_drain = 0.0


func safe_rect() -> Rect2:
	return _safe


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _drain >= 0.0:
		_drain += delta
		if _drain >= DRAIN_TIME:
			queue_free()
			return
	else:
		var u := minf(_t / time, 1.0)
		_safe = Rect2(room.position.lerp(final_rect.position, u), room.size.lerp(final_rect.size, u))
		_tick -= delta
		var tick := _tick <= 0.0
		if tick:
			_tick = TICK
		for p: Actor in Combat.of(self).friends():
			if room.has_point(p.global_position) and not _safe.has_point(p.global_position):
				p.apply_slow(slow, 0.3)
				if tick:
					Combat.of(self).hurt_friend(p, damage_ratio, level, p.global_position, false, &"cold")
				FxLib.ripple(SceneFeedback.of(self), p.global_position, 14.0)
	_draw_t -= delta
	if _draw_t <= 0.0:
		_draw_t = DRAW_EVERY
		queue_redraw()


func _draw() -> void:
	var a := 1.0 if _drain < 0.0 else 1.0 - _drain / DRAIN_TIME
	var water := Color(0.1, 0.27, 0.36, 0.62 * a)
	var r := room
	var s := _safe
	draw_rect(Rect2(r.position, Vector2(r.size.x, s.position.y - r.position.y)), water)
	draw_rect(Rect2(Vector2(r.position.x, s.end.y), Vector2(r.size.x, r.end.y - s.end.y)), water)
	draw_rect(Rect2(Vector2(r.position.x, s.position.y), Vector2(s.position.x - r.position.x, s.size.y)), water)
	draw_rect(Rect2(Vector2(s.end.x, s.position.y), Vector2(r.end.x - s.end.x, s.size.y)), water)
	var edge := Color(0.78, 0.94, 1.0, 0.75 * a)
	draw_rect(Rect2(s.position.round(), s.size.round()), edge, false, 1.0)

	var foam := Color(0.65, 0.86, 0.94, 0.55 * a)
	var step := 24
	var phase := int(_t * 4.0)
	for y in range(int(r.position.y) + 6, int(r.end.y), step):
		for x in range(int(r.position.x) + 6, int(r.end.x), step):
			var at := Vector2(x + (y * 7) % 13, y)
			if s.has_point(at) or (x + y + phase * 8) % 40 > 24:
				continue
			draw_rect(Rect2(at, Vector2(4, 1)), foam)
