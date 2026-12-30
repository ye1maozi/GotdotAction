class_name BurningGround
extends Node2D


const TICK := 0.5

var radius := 22.0
var duration := 3.0
var damage := 4.0
var deal := Callable()
var poison := false
var art := ""

var _t := 0.0
var _tick := 0.0
var _puff := 0.0
var _haze: FxAtmos.Emit = null
var _glow: FxAtmos.Emit = null
var _flames: Array = []


var src := ""
var source: Actor


func _ready() -> void:
	if art != "":
		FxArt.follow(SceneFeedback.of(self), self, "toxic" if art == "toxic" else "fire", radius * 1.8, 0.8, 0.25)
		var n := clampi(int(radius * radius / 110.0), 5, 16)
		for i in n:
			var a := TAU * (i + randf() * 0.6) / n
			var d := sqrt((i % 3 + 0.5 + randf() * 0.5) / 3.0) * radius * 0.85
			_flames.append(FxArt.flame(self, Vector2(cos(a), sin(a) * 0.5) * d, art))
		return
	LightSource.attach(self, Color(0.5, 0.9, 0.25) if poison else Color(1.0, 0.5, 0.15), radius * 2.0, 0.6 if poison else 0.8, 0.2)
	for i in 6:
		var a := randf() * TAU
		_flames.append([(Vector2(cos(a), sin(a) * 0.5) * sqrt(randf()) * radius * 0.8).round(), randf() * TAU])


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t >= duration:
		queue_free()
		return
	if art != "":
		_tick_haze(delta)
	if art != "":
		var left := duration - _t
		var keep := _flames.size() if left > 0.6 else ceili(_flames.size() * left / 0.6)
		for i in _flames.size():
			(_flames[i] as Node2D).visible = i < keep
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		for e in Combat.of(self).in_circle(global_position, radius):
			if deal.is_valid():
				deal.call(e)
			else:
				Combat.of(self).hit_as(src, e, damage, false, global_position, source if is_instance_valid(source) else null)
	queue_redraw()


func _tick_haze(delta: float) -> void:
	_puff -= delta
	if _puff > 0.0:
		return
	_puff = 0.12
	if _haze == null:
		_haze = FxAtmos.make(SceneFeedback.of(self), global_position, false)
		_glow = FxAtmos.make(SceneFeedback.of(self), global_position, true)
	var toxic := art == "toxic"
	var f: Node2D = _flames[randi() % _flames.size()]
	var at := f.position + Vector2(0, 11)
	if FxAtmos.n(SceneFeedback.of(self), 1) > 0:
		_haze.add(FxAtmos.K.PUFF, at, Vector2(randf_range(-3.0, 3.0), 0.0), randf_range(1.4, 2.2) * FxArt.BITS_LINGER, 2.0, randf_range(5.0, 9.0),
			FxAtmos.HAZE["toxic"] if toxic else FxAtmos.FIRE_SMOKE, 0.0, randf_range(10.0, 16.0), randf_range(10.0, 20.0), 5.0, 1.0, 1.5)
	for i in FxAtmos.n(SceneFeedback.of(self), 2):
		_glow.add(FxAtmos.K.DOT, at + Vector2(randf_range(-4.0, 4.0), 0.0), Vector2.ZERO, randf_range(0.8, 1.4) * FxArt.BITS_LINGER,
			2.0 if randf() < 0.3 else 1.0, 1.0, FxAtmos.MOTE["toxic" if toxic else "fire"], 0.0, randf_range(4.0, 12.0), randf_range(14.0, 30.0), 8.0, 1.0, 2.0, 0.4)


func _draw() -> void:
	if art != "":
		return
	if duration - _t < 0.5 and int(_t * 16.0) % 2 == 0:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, radius, Color(0.16, 0.22, 0.04, 0.55) if poison else Color(0.35, 0.08, 0.02, 0.5))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(0.55, 0.85, 0.2, 0.7) if poison else Color(1.0, 0.45, 0.1, 0.7), 1.0)
	draw_set_transform(Vector2.ZERO)
	if poison:
		for f in _flames:
			var k := fmod(_t * 1.6 + float(f[1]), 1.0)
			var p: Vector2 = f[0]
			if k < 0.8:
				draw_rect(Rect2(p + Vector2(-1, -1), Vector2(2, 2) if k > 0.4 else Vector2.ONE), Color(0.65, 0.95, 0.3, 0.9))
			else:
				draw_rect(Rect2(p + Vector2(-2, -1), Vector2(1, 1)), Color(0.8, 1.0, 0.5, 0.8))
				draw_rect(Rect2(p + Vector2(1, -1), Vector2(1, 1)), Color(0.8, 1.0, 0.5, 0.8))
		return
	for f in _flames:
		var h := 3.0 + 2.0 * sin(_t * 9.0 + f[1])
		var p: Vector2 = f[0]
		draw_rect(Rect2(p + Vector2(0, - h), Vector2(1, h)), Color(1.0, 0.6, 0.15, 0.85))
		draw_rect(Rect2(p + Vector2(0, - h - 1.0), Vector2(1, 1)), Color(1.0, 0.95, 0.5, 0.9))
