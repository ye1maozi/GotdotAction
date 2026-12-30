class_name FrostWave
extends Node2D


const SHADE_HALF := 15.0
const ICE := Color(0.62, 0.9, 1.0)
const ICE_HI := Color(0.92, 1.0, 1.0)

var charge := 1.6
var speed := 360.0
var max_r := 1100.0
var spires: Array = []
var on_reach := Callable()
var on_done := Callable()

var _t := 0.0
var _r := 0.0
var _shades: Array = []
var _hit := {}
var _broken := {}
var _fx_t := 0.0


func _ready() -> void:
	z_index = 1


func _make_shades() -> void:
	_shades.clear()
	for s in spires:
		if is_instance_valid(s):
			var v: Vector2 = s.global_position - global_position
			var d := maxf(v.length(), 1.0)
			_shades.append([v.angle(), atan2(SHADE_HALF, d), d, s])


func expanding() -> bool:
	return _t >= charge


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var was := _t
	_t += delta
	if _t < charge:
		queue_redraw()
		return
	if was < charge or (_r <= 0.0 and _shades.is_empty()):
		_make_shades()
	_r += speed * delta
	_check()
	_front_fx(delta)
	queue_redraw()
	if _r >= max_r:
		if on_done.is_valid():
			on_done.call()
		queue_free()


func sheltered(at: Vector2) -> bool:
	var v := at - global_position
	var d := v.length()
	var a := v.angle()
	for sh: Array in _shades:
		if float(sh[2]) < d - 2.0 and absf(angle_difference(a, float(sh[0]))) <= float(sh[1]):
			return true
	return false


func _check() -> void:
	for sh: Array in _shades:
		var s = sh[3]
		if is_instance_valid(s) and not _broken.has(s.get_instance_id()) and _r >= float(sh[2]):
			_broken[s.get_instance_id()] = true
			s.shatter(Vector2.from_angle(float(sh[0])))
	for f in Combat.of(self).friends():
		var a := f as Actor
		if a == null or a.dead or _hit.has(a.get_instance_id()):
			continue
		if global_position.distance_to(a.global_position) <= _r:
			_hit[a.get_instance_id()] = true
			if on_reach.is_valid():
				on_reach.call(a, sheltered(a.global_position))


func _front_fx(delta: float) -> void:
	_fx_t -= delta
	if _fx_t > 0.0 or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	_fx_t = 0.05
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 2.5
	var n := 0
	for i in 10:
		var a := randf() * TAU
		var p := global_position + Vector2.from_angle(a) * _r
		if sheltered(p) or not _near_player(p):
			continue
		n += 1
		fx.emit(p - global_position, Vector2.from_angle(a) * randf_range(60.0, 140.0) + Vector2(0, - randf_range(10.0, 40.0)),
			randf_range(0.3, 0.6), ICE_HI if i % 3 == 0 else ICE, Color(0.25, 0.45, 0.6), 2.0 if i % 4 == 0 else 1.0)
	if n == 0:
		fx.free()
		return
	Combat.of(self).add_air(fx, global_position)


func _near_player(at: Vector2) -> bool:
	var p := Combat.of(self).player
	if p == null:
		return false
	var d := at - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x and absf(d.y) < Monster.SCREEN_HALF.y


func _open_arcs(r: float) -> Array:
	var cuts: Array = []
	for sh: Array in _shades:
		if float(sh[2]) < r:
			cuts.append([float(sh[0]) - float(sh[1]), float(sh[0]) + float(sh[1])])
	var out: Array = [[ - PI, PI]]
	for c: Array in cuts:
		var lo := wrapf(float(c[0]), - PI, PI)
		var hi := lo + float(c[1]) - float(c[0])
		var pieces: Array = [[lo, hi]] if hi <= PI else [[lo, PI], [ - PI, hi - TAU]]
		for pc: Array in pieces:
			var next: Array = []
			for o: Array in out:
				if pc[1] <= o[0] or pc[0] >= o[1]:
					next.append(o)
					continue
				if pc[0] > o[0]:
					next.append([o[0], pc[0]])
				if pc[1] < o[1]:
					next.append([pc[1], o[1]])
			out = next
	return out


func _draw() -> void:
	if _t < charge:
		_draw_charge()
		return
	var k := clampf(_r / max_r, 0.0, 1.0)
	var fade := 1.0 - smoothstep(0.75, 1.0, k)
	for seg: Array in _open_arcs(_r):
		var n := maxi(int((float(seg[1]) - float(seg[0])) * _r / 10.0), 2)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 46.0, 1.0), seg[0], seg[1], n, Color(ICE, 0.08 * fade), 30.0)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 22.0, 1.0), seg[0], seg[1], n, Color(ICE, 0.16 * fade), 18.0)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 8.0, 1.0), seg[0], seg[1], n, Color(ICE, 0.35 * fade), 10.0)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 2.0, 1.0), seg[0], seg[1], n, Color(ICE_HI, 0.7 * fade), 4.0)
		PrimDraw.arc(self, Vector2.ZERO, _r, seg[0], seg[1], n, Color(1, 1, 1, 0.95 * fade), 1.5)


func _draw_charge() -> void:
	var p := clampf(_t / charge, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(_t * 14.0)
	PrimDraw.arc(self, Vector2.ZERO, 26.0 + 10.0 * p, 0.0, TAU, 28, Color(ICE_HI, 0.35 + 0.4 * pulse), 2.0)
	PrimDraw.disc(self, Vector2.ZERO, 22.0 + 12.0 * p, Color(ICE, 0.08 + 0.1 * pulse), Vector2.ONE, 24)
