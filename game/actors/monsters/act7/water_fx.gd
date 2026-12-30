class_name WaterFx
extends RefCounted


const WATER_DEEP := Color(0.05, 0.19, 0.24)
const WATER_MID := Color(0.13, 0.4, 0.48)
const WATER_LIGHT := Color(0.35, 0.65, 0.7)
const FOAM := Color(0.91, 0.97, 0.96)
const FOAM_DARK := Color(0.5, 0.72, 0.74)
const COLORS := [FOAM, WATER_LIGHT, WATER_MID, WATER_DEEP]


static func splash(scene_fx: SceneFeedback, at: Vector2, count: int, spread := 10.0, power := 1.0) -> void:
	var p := FxParticles.new()
	p.gravity = 360.0
	p.drag = 1.2
	p.bounce = 0.0
	for i in FxLib.n(scene_fx, count):
		var a := randf() * TAU
		var dir := Vector2(cos(a), sin(a) * 0.6)
		p.emit(dir * randf_range(spread * 0.2, spread), dir * randf_range(60.0, 160.0) * power, randf_range(0.35, 0.7),
			FOAM if i % 2 == 0 else WATER_LIGHT, FOAM_DARK, 2.0 if i % 3 == 0 else 1.0, randf_range(60.0, 170.0) * power)
	FxLib.place(scene_fx, p, at)


class Ripples extends Node2D:
	var moving := false
	var power := 1.0
	var charge := 0.0
	var k := 1.0
	var _rings: Array = []
	var _t := 0.0

	func _process(delta: float) -> void:
		_t -= delta
		if _t <= 0.0:
			_t = 0.12 if charge > 0.0 else (0.35 if moving else 0.7)
			_rings.append(0.0)
		for i in _rings.size():
			_rings[i] += delta
		_rings = _rings.filter( func(r: float) -> bool: return r < 1.4)
		queue_redraw()

	func _draw() -> void:
		if power <= 0.01:
			return
		var sc := Vector2(1.0, 0.42)
		if charge > 0.0:
			var bulge := roundf((18.0 + 30.0 * charge) * k)
			PrimDraw.disc(self, Vector2.ZERO, bulge + 6.0, Color(WATER_LIGHT, 0.35 * charge), sc)
			PrimDraw.disc(self, Vector2.ZERO, bulge, Color(0.62, 0.86, 0.85, 0.4 * charge), sc)
		for r: float in _rings:
			var f := r / 1.4
			if charge > 0.0:
				f = 1.0 - f
			var rad := roundf((26.0 + f * 34.0 * (1.0 + charge)) * k)
			var a := (1.0 - f) * 0.55 * power
			PrimDraw.arc(self, Vector2.ZERO, rad, 0.0, TAU, 40, Color(0.75, 0.92, 0.92, a), 1.0, sc)
		PrimDraw.disc(self, Vector2.ZERO, 30.0 * k, Color(0.03, 0.12, 0.15, 0.25 * power), sc)


class Shell extends Node2D:
	var k := 1.0
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(0, -58.0 * k)
		var sc := Vector2(1.0, 1.25)
		var a := 0.55 + 0.25 * sin(_t * 14.0)
		PrimDraw.arc(self, c, 50.0 * k, 0.0, TAU, 64, Color(WATER_LIGHT, a * 0.6), 3.0, sc)
		var seg := 16
		for i in seg:
			if (i + int(_t * 10.0)) % 2 != 0:
				continue
			var a0 := TAU * i / seg + _t * 2.0
			PrimDraw.arc(self, c, 50.0 * k, a0, a0 + TAU / seg * 0.7, 8, Color(FOAM, a), 2.0, sc)


class WaterRush extends Node2D:
	const STREAMS := 14
	var seconds := 3.0
	var outward := false
	var _t := 0.0
	var _starts: Array = []
	var _phase: Array = []
	var _emit_t := 0.0
	var _shake_t := 0.0
	var _boils: Array = []

	func _ready() -> void:
		var b := Combat.of(self).bounds.grow(-8.0)
		var perim := 2.0 * (b.size.x + b.size.y)
		for i in STREAMS:
			var s := fmod((i + randf_range(-0.3, 0.3)) / STREAMS * perim + perim, perim)
			_starts.append(_perimeter(b, s) - global_position)
			_phase.append(randf() * TAU)

	func _perimeter(b: Rect2, s: float) -> Vector2:
		if s < b.size.x:
			return b.position + Vector2(s, 0.0)
		s -= b.size.x
		if s < b.size.y:
			return b.position + Vector2(b.size.x, s)
		s -= b.size.y
		if s < b.size.x:
			return b.end - Vector2(s, 0.0)
		s -= b.size.x
		return Vector2(b.position.x, b.end.y - s)

	func _process(delta: float) -> void:
		_t += delta
		var k := clampf(_t / seconds, 0.0, 1.0)
		for bo: Array in _boils:
			bo[1] += delta
		_boils = _boils.filter( func(bo: Array) -> bool: return bo[1] < 0.8)
		if outward:
			_tick_out(delta, k)
		else:
			_tick_in(delta, k)
		if _t >= seconds:
			queue_free()
			return
		queue_redraw()

	func _tick_in(delta: float, k: float) -> void:
		_shake_t -= delta
		if _shake_t <= 0.0:
			_shake_t = 0.15
			SceneFeedback.of(self).shake(0.05 + 0.25 * k)
			SceneFeedback.of(self).vignette(Color(0.2, 0.6, 0.8), 0.1 + 0.3 * k)
		_emit_t -= delta
		if _emit_t > 0.0:
			return
		_emit_t = 0.04
		var p := FxParticles.new()
		p.gravity = 300.0
		p.drag = 1.0
		p.bounce = 0.0
		if k < 1.0 / 3.0:

			var b := Combat.of(self).bounds.grow(-8.0)
			var perim := 2.0 * (b.size.x + b.size.y)
			for j in 3:
				var at := _perimeter(b, randf() * perim) - global_position
				if j > 0:
					var a := randf() * TAU
					at = Vector2(cos(a), sin(a) * 0.55) * randf_range(3.0, 9.0) * 32.0
				_splash(p, at, 5, 0.6 + k * 1.5)
				if randf() < 0.5:
					_boils.append([at, 0.0])
		elif k < 2.2 / 3.0:
			var u := _rush(k)
			for i in STREAMS:
				if randf() < 0.5:
					_splash(p, _head(i, u), 2, 0.8)
		else:
			var v := (k - 2.2 / 3.0) / (0.8 / 3.0)
			for j in 4:
				var a := randf() * TAU
				var at := Vector2(cos(a), sin(a) * 0.5) * lerpf(56.0, 18.0, v)
				p.emit(at, Vector2( - sin(a), cos(a) * 0.5) * 90.0, randf_range(0.4, 0.7), FOAM if j % 2 == 0 else WATER_LIGHT,
					FOAM_DARK, 1.0, randf_range(80.0, 180.0) * (0.6 + v))
		FxLib.place(SceneFeedback.of(self), p, global_position)

	func _tick_out(delta: float, k: float) -> void:
		_emit_t -= delta
		if _emit_t > 0.0 or k > 0.7:
			return
		_emit_t = 0.06
		var p := FxParticles.new()
		p.gravity = 300.0
		p.drag = 1.0
		p.bounce = 0.0
		var u := _back(k)
		for i in STREAMS:
			if randf() < 0.35:
				_splash(p, _head(i, u), 1, 0.6)
		FxLib.place(SceneFeedback.of(self), p, global_position)

	func _splash(p: FxParticles, at: Vector2, n: int, power: float) -> void:
		for j in n:
			p.emit(at + Vector2(randf_range(-4, 4), randf_range(-2, 2)), Vector2(randf_range(-30, 30), randf_range(-12, 12)),
				randf_range(0.35, 0.6), FOAM if j % 2 == 0 else WATER_LIGHT, FOAM_DARK, 1.0, randf_range(50.0, 130.0) * power)


	func _rush(k: float) -> float:
		return clampf((k - 1.0 / 3.0) / (1.2 / 3.0), 0.0, 1.0) ** 1.6


	func _back(k: float) -> float:
		return 1.0 - (1.0 - k) ** 2.0


	func _head(i: int, u: float) -> Vector2:
		var s: Vector2 = _starts[i]
		var at := s * (1.0 - u)
		var side := Vector2( - s.y, s.x).normalized()
		var wave := sin(u * 16.0 - _t * 5.0 + _phase[i]) * 0.6 + sin(u * 5.0 + _phase[i] * 2.0) * 0.4
		return (at + side * wave * 22.0 * (1.0 - u)).round()

	func _draw() -> void:
		var k := clampf(_t / seconds, 0.0, 1.0)
		var sc := Vector2(1.0, 0.45)
		for bo: Array in _boils:
			var f: float = bo[1] / 0.8
			PrimDraw.arc(self, bo[0], roundf(4.0 + f * 22.0), 0.0, TAU, 24, Color(FOAM, 0.7 * (1.0 - f)), 1.0, sc)
			if f < 0.5:
				PrimDraw.disc(self, bo[0], roundf(6.0 - f * 6.0), Color(WATER_LIGHT, 0.6), sc, 12)
		if outward:
			var u := _back(k)
			var fade := 1.0 - k
			for i in STREAMS:
				_draw_stream(i, 1.0 - u, minf(1.0, 1.0 - u + 0.35), fade)
			return
		if k >= 1.0 / 3.0:
			var u := _rush(k)
			var fade := 1.0 if k < 2.2 / 3.0 else 1.0 - (k - 2.2 / 3.0) / (0.8 / 3.0) * 0.7
			for i in STREAMS:
				_draw_stream(i, maxf(u - 0.3, 0.0), u, fade)
		if k >= 2.0 / 3.0:
			_draw_vortex(clampf((k - 2.0 / 3.0) / (1.0 / 3.0), 0.0, 1.0))


	func _draw_stream(i: int, a: float, b: float, fade: float) -> void:
		if b - a < 0.005:
			return
		var s: Vector2 = _starts[i]
		var n := maxi(int(s.length() * (b - a) / 2.0), 2)
		var pts: Array[Vector2] = []
		for j in n + 1:
			pts.append(_head(i, lerpf(a, b, float(j) / n)))
		for j in n + 1:
			var f := float(j) / n
			PrimDraw.disc(self, pts[j], roundf(lerpf(2.0, 8.0, f * f)), Color(WATER_DEEP, 0.85 * fade), Vector2.ONE, 8)
		for j in n + 1:
			var f := float(j) / n
			var r := roundf(lerpf(1.0, 5.5, f * f))
			var foam := fmod(f * 6.0 - _t * 3.0 + _phase[i], 1.0)
			var c := WATER_MID
			if foam > 0.82 and f > 0.2:
				c = FOAM
			elif foam > 0.55:
				c = WATER_LIGHT
			PrimDraw.disc(self, pts[j], r, Color(c, 0.9 * fade), Vector2.ONE, 8)
		var tip := pts[n]
		PrimDraw.disc(self, tip, 9.0, Color(WATER_LIGHT, fade), Vector2.ONE, 12)
		draw_rect(Rect2(tip - Vector2(4, 3), Vector2(8, 5)), Color(FOAM, fade))


	func _draw_vortex(v: float) -> void:
		var sc := Vector2(1.0, 0.5)
		var rad := lerpf(110.0, 34.0, v)
		var spin := _t * lerpf(4.0, 12.0, v)
		PrimDraw.disc(self, Vector2.ZERO, rad, Color(WATER_DEEP, 0.55), sc, 40)
		PrimDraw.disc(self, Vector2.ZERO, rad * 0.55, Color(0.02, 0.08, 0.1, 0.6), sc, 32)
		for arm in 4:
			var base := spin + arm * TAU / 4.0
			for j in 14:
				var f := float(j) / 13.0
				var at := Vector2.from_angle(base + f * 2.4) * rad * (1.0 - f * 0.75) * sc
				var c := FOAM if j < 4 else (WATER_LIGHT if j < 9 else WATER_MID)
				draw_rect(Rect2(at.round(), Vector2(2, 1)), c)
		PrimDraw.arc(self, Vector2.ZERO, rad, 0.0, TAU, 48, Color(FOAM, 0.7), 1.0, sc)


class CalmRipples extends Node2D:
	const STARTS := [0.5, 1.0, 1.6, 2.3, 3.1]
	const LIFE := 2.6
	const FROM := 16.0
	const TO := 150.0
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		if _t > STARTS[-1] + LIFE:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var sc := Vector2(1.0, 0.5)
		for i in STARTS.size():
			var f: float = (_t - STARTS[i]) / LIFE
			if f <= 0.0 or f >= 1.0:
				continue
			var r := roundf(lerpf(FROM, TO, 1.0 - pow(1.0 - f, 2.0)))
			var a := (1.0 - f) * (1.0 - float(i) * 0.15)
			PrimDraw.arc(self, Vector2.ZERO, r, 0.0, TAU, 64, Color(FOAM, 0.55 * a), 1.0, sc)
			PrimDraw.arc(self, Vector2.ZERO, r - 3.0, 0.0, TAU, 64, Color(WATER_LIGHT, 0.35 * a), 1.0, sc)


class WaterBlob extends Node2D:
	var from := Vector2.ZERO
	var to := Vector2.ZERO
	var time := 0.5
	var size := 12.0
	var _t := 0.0
	var _emit_t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		var f := clampf(_t / time, 0.0, 1.0)
		global_position = from.lerp(to, f * f * (3.0 - 2.0 * f)).round()
		_emit_t -= delta
		if _emit_t <= 0.0:
			_emit_t = 0.03
			var p := FxParticles.new()
			p.gravity = 360.0
			p.drag = 1.5
			p.bounce = 0.0
			for i in 4:
				p.emit(Vector2(randf_range( - size, size), randf_range(-3, 3)), Vector2(randf_range(-50, 50), randf_range(-20, 20)),
					randf_range(0.3, 0.5), FOAM if i % 2 == 0 else WATER_LIGHT, FOAM_DARK, 1.0, randf_range(50.0, 120.0))
			FxLib.place(SceneFeedback.of(self), p, global_position)
		if f >= 1.0:
			WaterFx.splash(SceneFeedback.of(self), global_position, 16, 4.0, 0.7)
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var sc := Vector2(1.0, 0.5)
		PrimDraw.disc(self, Vector2.ZERO, size + 3.0, Color(WATER_DEEP, 0.85), sc, 20)
		PrimDraw.disc(self, Vector2.ZERO, size, Color(WATER_MID, 0.95), sc, 20)
		PrimDraw.disc(self, Vector2(-3, -3) * sc, roundf(size * 0.45), Color(WATER_LIGHT, 1.0), sc, 12)
		PrimDraw.arc(self, Vector2.ZERO, size + 3.0, 0.0, TAU, 32, Color(FOAM, 0.9), 1.0, sc)


class Puddle extends Node2D:
	var fade := false
	var _a := 0.0
	var _t := 0.0
	var _ring_t := 0.0
	var _rings: Array = []

	func _process(delta: float) -> void:
		_t += delta
		_a = maxf(_a - delta * 3.0, 0.0) if fade else minf(_a + delta * 3.0, 1.0)
		if fade and _a <= 0.0:
			queue_free()
			return
		_ring_t -= delta
		if _ring_t <= 0.0:
			_ring_t = 0.6
			_rings.append(0.0)
		for i in _rings.size():
			_rings[i] += delta
		_rings = _rings.filter( func(r: float) -> bool: return r < 1.2)
		queue_redraw()

	func _draw() -> void:
		var sc := Vector2(1.0 + 0.04 * sin(_t * 3.0), 0.45)
		PrimDraw.disc(self, Vector2.ZERO, 22.0, Color(WATER_DEEP, 0.75 * _a), sc)
		PrimDraw.disc(self, Vector2(-3, -2) * sc, 15.0, Color(WATER_MID, 0.85 * _a), sc, 24)
		PrimDraw.disc(self, Vector2(-7, -6) * sc, 5.0, Color(WATER_LIGHT, 0.9 * _a), sc, 12)
		PrimDraw.arc(self, Vector2.ZERO, 22.0, 0.0, TAU, 40, Color(FOAM, 0.6 * _a), 1.0, sc)
		for r: float in _rings:
			var f := r / 1.2
			PrimDraw.arc(self, Vector2.ZERO, roundf(22.0 + f * 16.0), 0.0, TAU, 40, Color(FOAM, 0.45 * (1.0 - f) * _a), 1.0, sc)
