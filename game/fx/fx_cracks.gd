class_name FxCracks
extends Fx


var radius := 40.0
var count := 7
var cone_dir := 0.0
var cone_half := PI
var grow_frames := 1
var hold := 0.9
var width := 1.0
var color := Color(0.08, 0.05, 0.04)
var edge := Color(0.5, 0.42, 0.34)
var glow_time := 0.0
const HOT := [Color(1.0, 0.97, 0.82), Color(1.0, 0.78, 0.4), Color(0.85, 0.42, 0.15), Color(0.45, 0.16, 0.06)]
var _lines: Array = []


func _init() -> void:
	additive = false
	loop = true
	fps = 18.0


func _ready() -> void:
	super._ready()
	for i in count:
		var base := cone_dir + (lerpf( - cone_half, cone_half, (i + 0.5) / count) if cone_half < PI else TAU * i / count)
		_lines.append(_make_line(base + randf_range(-0.2, 0.2), radius * randf_range(0.6, 1.0)))
		if randf() < 0.4:
			_lines.append(_make_line(base + randf_range(-0.6, 0.6), radius * randf_range(0.3, 0.5)))


func _make_line(angle: float, length: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2.ZERO])
	var p := Vector2.ZERO
	var a := angle
	while p.length() < length:
		a += randf_range(-0.5, 0.5)
		a = lerp_angle(a, angle, 0.5)
		p += Vector2.from_angle(a) * randf_range(4.0, 7.0)
		pts.append(p.round())
	return pts


func _tick(_delta: float) -> void:
	var fade_t := time - float(grow_frames) / fps - hold
	if fade_t > 0.3:
		queue_free()


func _draw() -> void:
	var grow := clampf(float(frame + 1) / grow_frames, 0.0, 1.0)
	var fade_t := time - float(grow_frames) / fps - hold

	var a := 1.0 if fade_t < 0.0 else 1.0 - (floorf(fade_t / 0.1) + 1.0) * 0.3
	if a <= 0.0:
		return
	var limit := radius * grow
	for line: PackedVector2Array in _lines:
		var part := PackedVector2Array()
		for p in line:
			if p.length() > limit:
				break
			part.append(p)
		if part.size() < 2:
			continue
		var shifted := PackedVector2Array()
		for p in part:
			shifted.append(p + Vector2(0, 1))
		draw_polyline(shifted, Color(edge, a * 0.8), width)
		draw_polyline(part, Color(color, a), width)
		if time < glow_time:
			var heat := Fx.pick(HOT, time / glow_time)
			draw_polyline(part, heat, maxf(width - 1.0, 1.0))
