class_name FxSpikes
extends Node2D


class Spike:
	var pos := Vector2.ZERO
	var height := 12.0
	var width := 4.0
	var delay := 0.0
	var lean := 0.0

const RISE := 0.05
const HOLD := 0.22
const SINK := 0.12

const ROCK := Color(0.5, 0.43, 0.37)
const ROCK_LIGHT := Color(0.72, 0.64, 0.54)
const ROCK_DARK := Color(0.26, 0.22, 0.19)
const TIP := Color(1.0, 0.95, 0.8)
const BONE_MID := Color(0.55, 0.66, 0.64)
const BONE_LIGHT := Color(0.8, 0.9, 0.86)
const BONE_DARK := Color(0.24, 0.32, 0.32)

var spikes: Array = []
var bone := false
var ice := false
const ICE_MID := Color(0.5, 0.78, 1.0)
const ICE_LIGHT := Color(0.88, 0.98, 1.0)
const ICE_DARK := Color(0.22, 0.42, 0.7)
var _t := 0.0


func add(pos: Vector2, height: float, width: float, delay: float) -> void:
	var s := Spike.new()
	s.pos = pos.round()
	s.height = roundf(height)
	s.width = roundf(width)
	s.delay = delay
	s.lean = randf_range(-0.25, 0.25)
	spikes.append(s)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var last := 0.0
	for s: Spike in spikes:
		last = maxf(last, s.delay)
	if _t > last + RISE + HOLD + SINK:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:

	var order := spikes.duplicate()
	order.sort_custom( func(a: Spike, b: Spike) -> bool: return a.pos.y < b.pos.y)
	for s: Spike in order:
		var t := _t - s.delay
		if t < 0.0:
			continue
		var k := 1.0
		if t < RISE:
			k = t / RISE * 1.15
		elif t > RISE + HOLD:
			k = 1.0 - (t - RISE - HOLD) / SINK
		if k <= 0.0:
			continue
		var h := roundf(s.height * k)
		var w := s.width
		var base := s.pos
		var tip := base + Vector2(roundf(s.lean * h), - h)
		var mid := ICE_MID if ice else (BONE_MID if bone else ROCK)
		var lit := ICE_LIGHT if ice else (BONE_LIGHT if bone else ROCK_LIGHT)
		var shade := ICE_DARK if ice else (BONE_DARK if bone else ROCK_DARK)
		draw_colored_polygon(PackedVector2Array([base + Vector2( - w, 0), tip, base + Vector2(w, 0)]), mid)

		draw_colored_polygon(PackedVector2Array([base + Vector2( - w, 0), tip, base + Vector2(-1, 0)]), lit)
		draw_colored_polygon(PackedVector2Array([base + Vector2(1, 0), tip, base + Vector2(w, 0)]), shade)
		if t < RISE + 0.06:
			draw_rect(Rect2(tip + Vector2(-1, 0), Vector2(2, 2)), TIP)
		draw_rect(Rect2(base + Vector2( - w - 1, -1), Vector2(w * 2 + 2, 2)), shade)
