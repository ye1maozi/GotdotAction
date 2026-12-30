class_name FrostOverlay
extends Control


const FLAKES := 140
const FROST := Color(0.78, 0.9, 1.0)

var cold := 0.0
var state := &"calm"
var wind := Vector2.RIGHT
var left := 0.0
var rain := false
var _flakes: Array[Vector3] = []
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in FLAKES:
		_flakes.append(Vector3(randf(), randf(), randf_range(0.6, 1.4)))


func _process(delta: float) -> void:
	_t += delta
	var sz := size
	if sz.x <= 0.0:
		return
	var v := _snow_velocity()
	for i in _flakes.size():
		var f := _flakes[i]
		f.x = fposmod(f.x + v.x * f.z * delta / sz.x, 1.0)
		f.y = fposmod(f.y + v.y * f.z * delta / sz.y, 1.0)
		_flakes[i] = f
	queue_redraw()


func _snow_velocity() -> Vector2:
	if rain:
		return Vector2(-40, 300)
	match state:
		&"warn":
			var k := clampf(1.0 - left / Frost.WARN, 0.0, 1.0)
			return Vector2(0, 26) + wind * lerpf(40.0, 140.0, k)
		&"gust":
			return Vector2(0, 30) + wind * 320.0
	return Vector2(6, 22)


func _draw() -> void:
	var sz := size
	var gust := state == &"gust"
	if gust:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.85, 0.92, 1.0, 0.22))
	var n := FLAKES if state != &"calm" else FLAKES / 2
	var v := _snow_velocity().normalized()
	for i in n:
		var f := _flakes[i]
		var p := Vector2(f.x * sz.x, f.y * sz.y).floor()
		var c := Color(1, 1, 1, 0.75 if f.z > 1.0 else 0.45)
		if rain:
			draw_line(p, (p - v * 5.0 * f.z).floor(), Color(0.7, 0.8, 0.95, 0.55), 1.0)
		elif gust:
			draw_line(p, (p - v * 6.0 * f.z).floor(), c, 1.0)
		else:
			draw_rect(Rect2(p, Vector2.ONE * (2.0 if f.z > 1.25 else 1.0)), c)
	if cold > 0.0:
		_draw_frost(sz)
	if state == &"warn":
		_draw_arrow(sz)


func _draw_frost(sz: Vector2) -> void:
	var bands := 6
	var w := lerpf(10.0, 46.0, cold)
	for i in bands:
		var a := cold * 0.5 * float(bands - i) / bands
		var d := floorf(w * i / bands)
		var t := ceilf(w / bands)
		var c := Color(FROST, a)
		draw_rect(Rect2(0, d, sz.x, t), c)
		draw_rect(Rect2(0, sz.y - d - t, sz.x, t), c)
		draw_rect(Rect2(d, 0, t, sz.y), c)
		draw_rect(Rect2(sz.x - d - t, 0, t, sz.y), c)


func _draw_arrow(sz: Vector2) -> void:
	var center := sz * 0.5 + Vector2(0, -20)
	var reach := minf(sz.x, sz.y) * 0.3
	var a := 0.6 + 0.4 * sin(_t * 12.0)
	var side := Vector2( - wind.y, wind.x)
	for k in 2:
		var at := center - wind * (reach - 40.0 * k)
		var tip := at + wind * 30.0
		var back := at - wind * 22.0
		var head := PackedVector2Array([tip, at + side * 24.0, at - side * 24.0])
		var c := Color(0.88, 0.96, 1.0, a * (1.0 - 0.35 * k))
		draw_line(back, at, Color(0.1, 0.2, 0.35, c.a), 14.0)
		draw_line(back, at, c, 10.0)
		PrimDraw.fill(self, head, c)
		PrimDraw.line(self, head, Color(0.1, 0.2, 0.35, c.a), 2.0, true)
