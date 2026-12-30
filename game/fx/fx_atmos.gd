class_name FxAtmos
extends Node2D


enum K{PUFF, MIST, DOT, GLINT, ARC, STREAK, FLARE}

const BUDGET := 260
const SPARE_PER_FRAME := 4
const ALPHA_STEPS := 6.0
const WIND := Vector2(6.0, 0.0)


const STRIDE := 22
const F_K := 0
const F_X := 1
const F_Y := 2
const F_VX := 3
const F_VY := 4
const F_Z := 5
const F_VZ := 6
const F_AZ := 7
const F_DRAG := 8
const F_LIFE := 9
const F_MAX := 10
const F_DELAY := 11
const F_R0 := 12
const F_R1 := 13
const F_PAL := 14
const F_WOB := 15
const F_WAMP := 16
const F_ORBIT := 17
const F_OX := 18
const F_OY := 19
const F_FLICK := 20
const F_VAR := 21

const PUFF_MAX := 32
const MIST_MAX := 32
const FLARE_MAX := 32
const ARC_VARIANTS := 24
const STREAK_DIRS := 16
const STREAK_LEN := 7



static var _atlas: ImageTexture
static var _px := Rect2()
static var _puff: Array = []
static var _mist: Array = []
static var _flare: Array = []
static var _arc: Array = []
static var _streak: Array = []
static var _ax := 0
static var _ay := 0
static var _arow := 0
static var _img: Image


static var _pal_ids := {}
static var _pals: Array = []

var scene_fx: SceneFeedback
var additive := false
var slow := false
var data := PackedFloat32Array()
var count := 0
var _skip := false
var _acc := 0.0


class Emit:
	var scene_fx: SceneFeedback
	var origin := Vector2.ZERO
	var add_ := false
	var ground := false


	func add(k: int, pos: Vector2, vel: Vector2, life: float, r0: float, r1: float, cols: Array, delay := 0.0, z := 0.0, vz := 0.0, az := 0.0,
			drag := 1.5, wob_amp := 0.0, flick := 0.0, orbit := 0.0, variant := 0) -> void:
		var l := FxAtmos.layer(scene_fx, add_, ground)
		if l == null:
			return
		l.push(k, origin + pos, vel, life, r0, r1, FxAtmos._pal(cols), delay, z, vz, az, drag, wob_amp, flick, orbit, origin, variant)


static func make(scene_fx: SceneFeedback, at: Vector2, add: bool, ground := false) -> Emit:
	var e := Emit.new()
	e.scene_fx = scene_fx
	e.origin = at
	e.add_ = add
	e.ground = ground
	return e


static func setup(scene_fx: SceneFeedback) -> void:
	_build_atlas()
	for i in 4:
		layer(scene_fx, i % 2 == 1, i >= 2)
	FxRipple.prewarm(scene_fx)


static func layer(scene_fx: SceneFeedback, add: bool, ground: bool) -> FxAtmos:
	var parent: Node2D = FxLib.layer(scene_fx, ground)
	if parent == null or not is_instance_valid(parent):
		return null
	var i := int(add) + 2 * int(ground)
	var l: Variant = scene_fx.atmos[i]
	if l != null and is_instance_valid(l) and not (l as FxAtmos).is_queued_for_deletion() and (l as FxAtmos).get_parent() == parent:
		return l
	if _atlas == null:
		_build_atlas()
	var n := FxAtmos.new()
	n.scene_fx = scene_fx
	n.additive = add
	n.slow = not add
	n.name = "Atmos%s%s" % ["Ground" if ground else "Air", "Add" if add else ""]
	parent.add_child(n)
	parent.move_child(n, 0)
	scene_fx.atmos[i] = n
	return n


static func n(scene_fx: SceneFeedback, c: int) -> int:
	var k := FxLib.n(scene_fx, c)
	var room := 1.0 - clampf((scene_fx.particles - BUDGET * 0.6) / (BUDGET * 0.4), 0.0, 1.0)
	return int(k * room)


static func spare(scene_fx: SceneFeedback) -> bool:
	var f := Engine.get_process_frames()
	if f != scene_fx.spare_frame:
		scene_fx.spare_frame = f
		scene_fx.spare_count = 0
	scene_fx.spare_count += 1
	return scene_fx.spare_count <= SPARE_PER_FRAME


static func _pal(cols: Array) -> int:
	var h := cols.hash()
	if _pal_ids.has(h):
		return _pal_ids[h]
	var bake := PackedColorArray()
	var m := cols.size() - 1
	for s in 16:
		if m <= 0:
			bake.append(cols[0])
			continue
		var x := s / 15.0 * m
		var i := mini(int(x), m - 1)
		bake.append((cols[i] as Color).lerp(cols[i + 1], x - i))
	_pals.append(bake)
	_pal_ids[h] = _pals.size() - 1
	return _pals.size() - 1


func _ready() -> void:
	if additive:
		material = FxLib.add_mat()


func _exit_tree() -> void:
	scene_fx.particles -= count
	count = 0
	data.resize(0)


func clear() -> void:
	scene_fx.particles -= count
	count = 0
	data.resize(0)
	queue_redraw()


func push(k: int, pos: Vector2, vel: Vector2, life: float, r0: float, r1: float, pal: int, delay: float, z: float, vz: float, az: float,
		drag: float, wob_amp: float, flick: float, orbit: float, center: Vector2, variant: int) -> void:
	if scene_fx.particles >= BUDGET:
		return
	var b := count * STRIDE
	data.resize(b + STRIDE)
	data[b + F_K] = k
	data[b + F_X] = pos.x
	data[b + F_Y] = pos.y
	data[b + F_VX] = vel.x
	data[b + F_VY] = vel.y
	data[b + F_Z] = z
	data[b + F_VZ] = vz
	data[b + F_AZ] = az
	data[b + F_DRAG] = drag
	data[b + F_LIFE] = life
	data[b + F_MAX] = life
	data[b + F_DELAY] = delay
	data[b + F_R0] = r0
	data[b + F_R1] = r1
	data[b + F_PAL] = pal
	data[b + F_WOB] = randf() * TAU
	data[b + F_WAMP] = wob_amp
	data[b + F_ORBIT] = orbit
	data[b + F_OX] = center.x
	data[b + F_OY] = center.y
	data[b + F_FLICK] = flick
	data[b + F_VAR] = variant % ARC_VARIANTS
	count += 1
	scene_fx.particles += 1


func _process(delta: float) -> void:
	if delta <= 0.0 or count == 0:
		return
	if slow:
		_acc += delta
		_skip = not _skip
		if _skip:
			return
		delta = _acc
		_acc = 0.0
	var d := data
	data = PackedFloat32Array()
	var n0 := count
	var i := 0
	var wx := WIND.x * delta / 40.0
	while i < count:
		var b := i * STRIDE
		var dl := d[b + F_DELAY]
		if dl > 0.0:
			d[b + F_DELAY] = dl - delta
			i += 1
			continue
		var life := d[b + F_LIFE] - delta
		if life <= 0.0:
			count -= 1
			if i != count:
				var e := count * STRIDE
				for f in STRIDE:
					d[b + f] = d[e + f]
			continue
		d[b + F_LIFE] = life
		var drag := d[b + F_DRAG]
		var damp := exp( - drag * delta)
		var vx := d[b + F_VX] * damp
		var vy := d[b + F_VY] * damp
		var vz := (d[b + F_VZ] + d[b + F_AZ] * delta) * exp( - drag * 0.5 * delta)
		var z := d[b + F_Z] + vz * delta
		if z < 0.0:
			z = 0.0
			vz = 0.0
			vx *= 0.2
			vy *= 0.2
		var x := d[b + F_X] + vx * delta + wx * clampf(z, 0.0, 40.0)
		var y := d[b + F_Y] + vy * delta
		var orb := d[b + F_ORBIT]
		if orb != 0.0:
			var o := Vector2(x - d[b + F_OX], y - d[b + F_OY]).rotated(orb * delta)
			x = d[b + F_OX] + o.x
			y = d[b + F_OY] + o.y
		d[b + F_X] = x
		d[b + F_Y] = y
		d[b + F_VX] = vx
		d[b + F_VY] = vy
		d[b + F_Z] = z
		d[b + F_VZ] = vz
		d[b + F_WOB] += delta * 3.0
		i += 1
	if count < n0:
		d.resize(count * STRIDE)
		scene_fx.particles -= n0 - count
	data = d
	queue_redraw()


static func _stepa(a: float) -> float:
	return floorf(a * ALPHA_STEPS + 0.5) / ALPHA_STEPS


func _draw() -> void:
	if count == 0:
		return
	var d := data
	var tex := _atlas
	var px := _px
	for i in count:
		var b := i * STRIDE
		if d[b + F_DELAY] > 0.0:
			continue
		var t := 1.0 - d[b + F_LIFE] / d[b + F_MAX]
		var c: Color = (_pals[int(d[b + F_PAL])] as PackedColorArray)[mini(int(t * 16.0), 15)]
		var fl := d[b + F_FLICK]
		if fl > 0.0:
			c.a *= 1.0 - fl * randf()
		var at := Vector2(roundf(d[b + F_X] + sin(d[b + F_WOB]) * d[b + F_WAMP]), roundf(d[b + F_Y] - d[b + F_Z]))
		var r0 := d[b + F_R0]
		var r1 := d[b + F_R1]
		match int(d[b + F_K]):
			K.PUFF:
				c.a = _stepa(c.a * clampf(t / 0.1, 0.0, 1.0))
				if c.a <= 0.0:
					continue
				var r := clampi(roundi(lerpf(r0, r1, 1.0 - (1.0 - t) * (1.0 - t))), 1, PUFF_MAX)
				var m := c.lightened(0.14)
				m.a = c.a
				var src: Rect2 = _puff[r]
				draw_texture_rect_region(tex, Rect2(at - Vector2(r + 1, r + 1), src.size), src, m)
			K.MIST:
				c.a = _stepa(c.a * clampf(t / 0.15, 0.0, 1.0))
				if c.a <= 0.0:
					continue
				var r := clampi(roundi(lerpf(r0, r1, 1.0 - (1.0 - t) * (1.0 - t))), 2, MIST_MAX)
				var e: Array = _mist[r]
				var src: Rect2 = e[0]
				draw_texture_rect_region(tex, Rect2(at - (e[1] as Vector2), src.size), src, c)
			K.DOT:
				c.a = _stepa(c.a)
				if c.a <= 0.0:
					continue
				var s := roundf(lerpf(r0, r1, t))
				var h := floorf(s * 0.5)
				draw_texture_rect_region(tex, Rect2(at - Vector2(h, h), Vector2(s, s)), px, c)
			K.GLINT:
				var k := sin(t * PI)
				c.a = _stepa(c.a * k)
				if c.a <= 0.0:
					continue
				var arm := roundf(r1 * k)
				draw_texture_rect_region(tex, Rect2(at, Vector2.ONE), px, c)
				if arm >= 1.0:
					var c2 := c
					c2.a = _stepa(c.a * 0.6)
					draw_texture_rect_region(tex, Rect2(at + Vector2( - arm, 0), Vector2(arm, 1)), px, c2)
					draw_texture_rect_region(tex, Rect2(at + Vector2(1, 0), Vector2(arm, 1)), px, c2)
					draw_texture_rect_region(tex, Rect2(at + Vector2(0, - arm), Vector2(1, arm)), px, c2)
					draw_texture_rect_region(tex, Rect2(at + Vector2(0, 1), Vector2(1, arm)), px, c2)
			K.ARC:
				c.a = _stepa(c.a)
				if c.a <= 0.0:
					continue
				var e: Array = _arc[int(d[b + F_VAR])]
				var src: Rect2 = e[0]
				draw_texture_rect_region(tex, Rect2(at - (e[1] as Vector2), src.size), src, c)
			K.STREAK:
				c.a = _stepa(c.a)
				if c.a <= 0.0:
					continue
				var v := Vector2(d[b + F_VX], d[b + F_VY] - d[b + F_VZ])
				var l := clampi(roundi(v.length() * 0.035), 1, STREAK_LEN)
				var dir := posmod(roundi(v.angle() / (TAU / STREAK_DIRS)), STREAK_DIRS)
				var src: Rect2 = _streak[dir * STREAK_LEN + l - 1]
				draw_texture_rect_region(tex, Rect2(at - Vector2(7, 7), src.size), src, c)
			K.FLARE:
				c.a = _stepa(c.a)
				var r := roundi(lerpf(r0, r1, 1.0 - (1.0 - t) * (1.0 - t) * (1.0 - t)))
				if c.a <= 0.0 or r < 1:
					continue
				r = mini(r, FLARE_MAX)
				var src: Rect2 = _flare[r]
				draw_texture_rect_region(tex, Rect2(at - Vector2(r + 1, r + 1), src.size), src, c)


static func _alloc(w: int, h: int) -> Vector2i:
	if _ax + w > _img.get_width():
		_ax = 0
		_ay += _arow + 1
		_arow = 0
	if _ay + h > _img.get_height():
		push_error("FxAtmos 图集放不下")
		return Vector2i.ZERO
	var p := Vector2i(_ax, _ay)
	_ax += w + 1
	_arow = maxi(_arow, h)
	return p


static func _build_atlas() -> void:
	if _atlas != null:
		return
	_img = Image.create(1024, 512, false, Image.FORMAT_RGBA8)
	_ax = 0
	_ay = 0
	_arow = 0
	var p := _alloc(1, 1)
	_img.set_pixel(p.x, p.y, Color.WHITE)
	_px = Rect2(Vector2(p), Vector2.ONE)

	_puff = [Rect2()]
	for r in range(1, PUFF_MAX + 1):
		var w := 2 * r + 3
		var o := _alloc(w, w)
		var rr := r + 0.3
		var rb := 0.72 * r + 0.3
		var rc := 0.45 * r + 0.3
		for y in w:
			for x in w:
				var dx := x - (r + 1.0)
				var dy := y - (r + 1.0)
				if dx * dx + dy * dy > rr * rr:
					continue
				var body := r >= 2 and dx * dx + (dy - 1.0) * (dy - 1.0) <= rb * rb
				var cap := r >= 3 and (dx + 0.28 * r) * (dx + 0.28 * r) + (dy + 0.3 * r) * (dy + 0.3 * r) <= rc * rc
				var col := Color(0.86, 0.86, 0.86, 0.75 if body else 0.45)
				if cap:
					col = Color(1, 1, 1, 0.82 if body else 0.65)
				_img.set_pixel(o.x + x, o.y + y, col)
		_puff.append(Rect2(Vector2(o), Vector2(w, w)))

	_mist = [[Rect2(), Vector2.ZERO], [Rect2(), Vector2.ZERO]]
	for r in range(2, MIST_MAX + 1):
		var x0 := - r - 1
		var x1 := int(ceil(1.3 * r)) + 1
		var y0 := - int(ceil(0.45 * r)) - 2
		var y1 := int(ceil(0.45 * r)) + 2
		var o := _alloc(x1 - x0 + 1, y1 - y0 + 1)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var ys := y / 0.45
				var in1 := x * x + ys * ys <= r * r
				var in2 := (x - 0.7 * r) * (x - 0.7 * r) + (ys - 2.0) * (ys - 2.0) <= 0.36 * r * r
				if not (in1 or in2):
					continue
				var inner := x * x + (ys - 1.0) * (ys - 1.0) <= 0.36 * r * r
				_img.set_pixel(o.x + x - x0, o.y + y - y0, Color(1, 1, 1, 0.75 if inner else 0.5))
		_mist.append([Rect2(Vector2(o), Vector2(x1 - x0 + 1, y1 - y0 + 1)), Vector2( - x0, - y0)])

	_flare = [Rect2()]
	for r in range(1, FLARE_MAX + 1):
		var w := 2 * r + 3
		var o := _alloc(w, w)
		var rr := r + 0.3
		var rc := 0.55 * r + 0.3
		for y in w:
			for x in w:
				var dx := x - (r + 1.0)
				var dy := y - (r + 1.0)
				if dx * dx + dy * dy > rr * rr:
					continue
				var core := r >= 3 and dx * dx + (dy + 0.15 * r) * (dy + 0.15 * r) <= rc * rc
				_img.set_pixel(o.x + x, o.y + y, Color(1, 1, 1, 1) if core else Color(0.72, 0.72, 0.72, 1))
		_flare.append(Rect2(Vector2(o), Vector2(w, w)))

	_arc = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 2611
	for v in ARC_VARIANTS:
		var pts := _jag(rng, 7.0 + (v % 4) * 4.0, TAU * v / ARC_VARIANTS + rng.randf_range(-0.2, 0.2))
		var core := {}
		for s in pts.size() - 1:
			for q in _line(Vector2i(pts[s].round()), Vector2i(pts[s + 1].round())):
				core[q] = true
		var mn := Vector2i(999, 999)
		var mx := Vector2i(-999, -999)
		for q: Vector2i in core:
			mn = Vector2i(mini(mn.x, q.x), mini(mn.y, q.y))
			mx = Vector2i(maxi(mx.x, q.x), maxi(mx.y, q.y))
		mn -= Vector2i(1, 1)
		mx += Vector2i(1, 1)
		var o := _alloc(mx.x - mn.x + 1, mx.y - mn.y + 1)
		for q: Vector2i in core:
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var h := q + Vector2i(ox, oy)
					if not core.has(h):
						_img.set_pixelv(o + h - mn, Color(1, 1, 1, 0.35))
		for q: Vector2i in core:
			_img.set_pixelv(o + q - mn, Color.WHITE)
		_arc.append([Rect2(Vector2(o), Vector2(mx - mn + Vector2i.ONE)), Vector2( - mn)])

	_streak = []
	for dir in STREAK_DIRS:
		var u := Vector2.from_angle(TAU * dir / STREAK_DIRS)
		for l in range(1, STREAK_LEN + 1):
			var o := _alloc(15, 15)
			for q in _line(Vector2i(7, 7), Vector2i((Vector2(7, 7) - u * (l - 1)).round())):
				_img.set_pixelv(o + q, Color.WHITE)
			_streak.append(Rect2(Vector2(o), Vector2(15, 15)))
	_atlas = ImageTexture.create_from_image(_img)
	_img = null


static func _line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for s in n + 1:
		out.append(Vector2i(Vector2(a).lerp(Vector2(b), float(s) / maxf(n, 1.0)).round()))
	return out


static func _jag(rng: RandomNumberGenerator, len: float, ang: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2.ZERO])
	var segs := rng.randi_range(2, 4)
	var dir := Vector2.from_angle(ang)
	var nrm := dir.orthogonal()
	for s in segs:
		var k := float(s + 1) / segs
		pts.append(dir * len * k + nrm * (rng.randf_range(-3.0, 3.0) if s < segs - 1 else 0.0))
	return pts


const FIRE_FLARE := [Color(1.0, 0.98, 0.85, 0.9), Color(1.0, 0.82, 0.38, 0.85), Color(1.0, 0.45, 0.12, 0.7), Color(0.65, 0.15, 0.04, 0.45), Color(0.25, 0.04, 0.02, 0.0)]
const FIRE_FLARE_SOFT := [Color(1.0, 0.82, 0.38, 0.85), Color(1.0, 0.45, 0.12, 0.7), Color(0.65, 0.15, 0.04, 0.45), Color(0.25, 0.04, 0.02, 0.0)]
const FIRE_SMOKE := [Color(0.45, 0.26, 0.14, 0.95), Color(0.3, 0.24, 0.22, 0.9), Color(0.22, 0.21, 0.23, 0.72), Color(0.19, 0.19, 0.21, 0.0)]
const EMBER := [Color(1.0, 0.96, 0.7, 1.0), Color(1.0, 0.7, 0.25, 1.0), Color(0.9, 0.32, 0.08, 0.9), Color(0.45, 0.1, 0.03, 0.0)]
const DUST := [Color(0.55, 0.47, 0.36, 0.7), Color(0.47, 0.41, 0.34, 0.55), Color(0.4, 0.36, 0.31, 0.0)]
const FROST := [Color(0.85, 0.95, 1.0, 0.5), Color(0.68, 0.86, 1.0, 0.36), Color(0.6, 0.8, 0.95, 0.0)]
const ICE_GLINT := [Color(1.0, 1.0, 1.0, 1.0), Color(0.75, 0.94, 1.0, 1.0), Color(0.4, 0.7, 1.0, 0.0)]
const ARC_LIGHT := [Color(1.0, 1.0, 1.0, 1.0), Color(0.85, 0.75, 1.0, 1.0), Color(0.55, 0.4, 1.0, 0.0)]
const ARC_MAGIC := [Color(1.0, 0.9, 1.0, 1.0), Color(0.9, 0.55, 1.0, 1.0), Color(0.55, 0.2, 0.85, 0.0)]
const BLOOD_MIST := [Color(0.55, 0.06, 0.06, 0.7), Color(0.38, 0.05, 0.05, 0.5), Color(0.25, 0.03, 0.03, 0.0)]
const BLOOD_DROP := [Color(0.85, 0.12, 0.08, 1.0), Color(0.6, 0.05, 0.04, 1.0), Color(0.4, 0.02, 0.02, 0.0)]
const SMOLDER := [Color(1.0, 0.55, 0.15, 0.0), Color(1.0, 0.5, 0.12, 0.55), Color(0.75, 0.2, 0.05, 0.35), Color(0.3, 0.05, 0.02, 0.0)]


const MOTE := {
	"fire": EMBER,
	"rage": [Color(1.0, 0.85, 0.6, 1.0), Color(1.0, 0.45, 0.2, 1.0), Color(0.8, 0.15, 0.05, 0.9), Color(0.35, 0.05, 0.02, 0.0)],
	"cold": ICE_GLINT,
	"light": ARC_LIGHT,
	"magic": ARC_MAGIC,
	"spirit": [Color(0.9, 1.0, 0.92, 1.0), Color(0.55, 0.95, 0.7, 1.0), Color(0.2, 0.55, 0.35, 0.0)],
	"toxic": [Color(0.9, 1.0, 0.7, 1.0), Color(0.5, 1.0, 0.3, 1.0), Color(0.2, 0.5, 0.1, 0.0)],
	"bone": [Color(1.0, 1.0, 0.95, 1.0), Color(0.85, 0.95, 0.8, 1.0), Color(0.4, 0.5, 0.4, 0.0)],
	"blood": [Color(1.0, 0.6, 0.55, 1.0), Color(0.9, 0.2, 0.15, 1.0), Color(0.4, 0.03, 0.03, 0.0)],
	"phys": [Color(1.0, 1.0, 0.9, 1.0), Color(1.0, 0.9, 0.7, 1.0), Color(0.5, 0.4, 0.3, 0.0)],
	"gold": [Color(1.0, 1.0, 0.85, 1.0), Color(1.0, 0.85, 0.4, 1.0), Color(0.6, 0.4, 0.1, 0.0)],
}

const BLOOM := {
	"fire": FIRE_FLARE_SOFT,
	"rage": [Color(1.0, 0.55, 0.3, 0.8), Color(0.85, 0.2, 0.08, 0.6), Color(0.4, 0.05, 0.02, 0.0)],
	"cold": [Color(0.6, 0.88, 1.0, 0.7), Color(0.25, 0.5, 0.85, 0.4), Color(0.1, 0.2, 0.5, 0.0)],
	"light": [Color(0.82, 0.72, 1.0, 0.75), Color(0.45, 0.3, 0.9, 0.45), Color(0.15, 0.08, 0.4, 0.0)],
	"magic": [Color(0.88, 0.55, 1.0, 0.75), Color(0.5, 0.2, 0.8, 0.45), Color(0.2, 0.05, 0.35, 0.0)],
	"spirit": [Color(0.55, 0.95, 0.7, 0.7), Color(0.2, 0.55, 0.35, 0.4), Color(0.05, 0.2, 0.1, 0.0)],
	"toxic": [Color(0.5, 1.0, 0.3, 0.75), Color(0.2, 0.55, 0.1, 0.45), Color(0.05, 0.2, 0.02, 0.0)],
	"bone": [Color(0.85, 0.95, 0.8, 0.6), Color(0.4, 0.5, 0.4, 0.3), Color(0.1, 0.12, 0.1, 0.0)],
	"blood": [Color(0.95, 0.25, 0.15, 0.7), Color(0.55, 0.05, 0.04, 0.4), Color(0.2, 0.01, 0.01, 0.0)],
	"phys": [Color(1.0, 0.9, 0.7, 0.6), Color(0.6, 0.5, 0.35, 0.3), Color(0.2, 0.15, 0.1, 0.0)],
	"gold": [Color(1.0, 0.85, 0.4, 0.75), Color(0.65, 0.4, 0.1, 0.4), Color(0.2, 0.1, 0.02, 0.0)],
}

const HAZE := {
	"fire": FIRE_SMOKE,
	"rage": FIRE_SMOKE,
	"cold": FROST,
	"light": [Color(0.55, 0.5, 0.75, 0.4), Color(0.42, 0.38, 0.6, 0.3), Color(0.3, 0.28, 0.45, 0.0)],
	"magic": [Color(0.6, 0.38, 0.75, 0.45), Color(0.45, 0.28, 0.6, 0.32), Color(0.3, 0.18, 0.42, 0.0)],
	"spirit": [Color(0.32, 0.58, 0.42, 0.55), Color(0.24, 0.45, 0.33, 0.42), Color(0.16, 0.3, 0.22, 0.0)],
	"toxic": [Color(0.4, 0.62, 0.2, 0.6), Color(0.3, 0.48, 0.15, 0.45), Color(0.2, 0.32, 0.1, 0.0)],
	"bone": DUST,
	"phys": DUST,
	"blood": BLOOD_MIST,
	"gold": [Color(0.75, 0.62, 0.35, 0.4), Color(0.6, 0.5, 0.3, 0.28), Color(0.45, 0.38, 0.22, 0.0)],
}


static func _e(elem: String) -> String:
	elem = FxArt.ramp(elem)
	return elem if MOTE.has(elem) else "phys"


static func _ell(a: float) -> Vector2:
	return Vector2(cos(a), sin(a) * 0.5)


static func bloom(scene_fx: SceneFeedback, pos: Vector2, radius: float, elem: String, tier := 1) -> void:
	var cols: Array = BLOOM[_e(elem)]
	var a := make(scene_fx, pos, true)
	var L := FxArt.BITS_LINGER
	a.add(K.FLARE, Vector2.ZERO, Vector2.ZERO, 0.3 * L, radius * 0.15, radius * (0.36 + tier * 0.06), cols, 0.06, 12.0, 8.0, 0.0, 3.0)
	for i in n(scene_fx, 3 + tier * 3):
		var d := _ell(randf() * TAU)
		a.add(K.FLARE, d * radius * 0.2, d * radius * randf_range(1.6, 2.6), randf_range(0.3, 0.5) * L, randf_range(2.0, 3.0),
			radius * randf_range(0.1, 0.2), cols, 0.04 + randf() * 0.08, randf_range(6.0, 16.0), randf_range(10.0, 40.0), 20.0, 4.0)


static func smoke(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, dur := 0.6, cols: Array = FIRE_SMOKE, z0 := 6.0, start := 0.0) -> void:
	var a := make(scene_fx, pos, false)
	for i in n(scene_fx, count):
		var k := randf()
		var d := _ell(randf() * TAU) * radius * randf_range(0.1, 0.55) * (1.0 - k * 0.6)
		a.add(K.PUFF, d, d * randf_range(0.6, 1.4) + Vector2(randf_range(-4.0, 4.0), 0.0), randf_range(1.6, 2.6) * FxArt.BITS_LINGER,
			randf_range(2.0, 4.0), randf_range(5.0, 9.0) + radius * 0.12, cols, start + k * k * dur, z0 + randf_range(0.0, 8.0) + k * 6.0,
			randf_range(12.0, 26.0), 6.0, 1.2, randf_range(0.5, 2.0))


static func motes(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, elem := "fire", dur := 0.8, rise := 30.0, z0 := 2.0) -> void:
	var cols: Array = MOTE[_e(elem)]
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU) * radius * sqrt(randf())
		a.add(K.DOT, d, d * randf_range(0.2, 0.8), randf_range(0.8, 1.6) * FxArt.BITS_LINGER, 2.0 if randf() < 0.35 else 1.0, 1.0, cols,
			randf() * dur, z0 + randf_range(0.0, 8.0), rise * randf_range(0.5, 1.2), rise * 0.3, 1.0, randf_range(1.0, 3.0), 0.4)


static func smolder(scene_fx: SceneFeedback, pos: Vector2, radius: float, dur := 1.6, elem := "fire") -> void:
	var cols: Array = SMOLDER if _e(elem) == "fire" else BLOOM[_e(elem)]
	var a := make(scene_fx, pos, true, true)
	for i in n(scene_fx, int(5 + radius * 0.2)):
		var d := _ell(randf() * TAU) * radius * 0.6 * sqrt(randf())
		a.add(K.FLARE, d, Vector2.ZERO, randf_range(0.5, 0.9), 1.0, randf_range(2.0, 4.0), cols, randf() * dur, 0.0, 0.0, 0.0, 1.0, 0.0, 0.3)
	motes(scene_fx, pos, radius * 0.6, int(3 + radius * 0.1), elem, dur, 22.0, 0.0)


static func mist(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, cols: Array = FROST, dur := 0.3, life := 2.2) -> void:
	var a := make(scene_fx, pos, false, true)
	for i in n(scene_fx, count):
		var ang := randf() * TAU
		a.add(K.MIST, _ell(ang) * radius * randf_range(0.15, 0.8), _ell(ang) * randf_range(6.0, 16.0), randf_range(0.7, 1.2) * life, randf_range(3.0, 6.0),
			randf_range(8.0, 12.0) + radius * 0.2, cols, randf() * dur, 0.0, 0.0, 0.0, 0.6)


static func glints(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, elem := "cold", dur := 1.0, hmax := 20.0) -> void:
	var cols: Array = MOTE[_e(elem)]
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU) * radius * sqrt(randf())
		a.add(K.GLINT, d, Vector2.ZERO, randf_range(0.25, 0.45), 1.0, randf_range(1.0, 3.0), cols, randf() * dur, randf_range(0.0, hmax), randf_range(-4.0, 4.0), 0.0, 1.0)


static func snow(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, dur := 0.4) -> void:
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU) * radius * sqrt(randf())
		a.add(K.DOT, d, Vector2(randf_range(-6.0, 6.0), 0.0), randf_range(1.2, 2.0) * FxArt.BITS_LINGER, 1.0, 1.0, ICE_GLINT,
			randf() * dur, randf_range(10.0, 34.0), randf_range(-4.0, 6.0), -10.0, 0.8, randf_range(1.0, 3.0), 0.5)


static func crackle(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, elem := "light", dur := 0.8, hmax := 16.0) -> void:
	var cols: Array = ARC_MAGIC if _e(elem) == "magic" else ARC_LIGHT
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU) * radius * sqrt(randf())
		a.add(K.ARC, d, Vector2.ZERO, randf_range(0.08, 0.18), 1.0, 1.0, cols, randf() * dur, randf_range(0.0, hmax), 0.0, 0.0, 1.0, 0.0, 0.2, 0.0, randi())


static func streaks(scene_fx: SceneFeedback, pos: Vector2, count: int, elem: String, speed: Vector2, dir := 0.0, spread := PI, z0 := 8.0) -> void:
	var cols: Array = MOTE[_e(elem)]
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var ang := dir + randf_range( - spread, spread)
		a.add(K.STREAK, Vector2.ZERO, _ell(ang) * randf_range(speed.x, speed.y) * Vector2(1.0, 1.2), randf_range(0.2, 0.45) * FxArt.BITS_LINGER,
			1.0, 1.0, cols, 0.0, z0, randf_range(10.0, 60.0), -120.0, 3.0)


static func dust(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, inward := false, push := Vector2.ZERO, cols: Array = DUST) -> void:
	var a := make(scene_fx, pos, false, true)
	var c := n(scene_fx, count)
	for i in c:
		var d := _ell(TAU * (i + randf()) / maxf(c, 1.0))
		var from := d * (radius * 0.9 if inward else radius * 0.2)
		var v := d * radius * randf_range(1.2, 2.0) * (-0.7 if inward else 1.0) + push * 30.0
		a.add(K.PUFF, from, v, randf_range(1.0, 1.7) * FxArt.BITS_LINGER, randf_range(2.0, 4.0), randf_range(6.0, 10.0) + radius * 0.08, cols,
			randf() * 0.06, randf_range(1.0, 4.0), randf_range(4.0, 12.0), 2.0, 2.6, 1.0)


static func blood(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, dir := Vector2.ZERO, z0 := 10.0) -> void:
	var a := make(scene_fx, pos, false)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU)
		a.add(K.PUFF, d * 2.0, d * radius * randf_range(0.6, 1.4) + dir * 30.0, randf_range(0.9, 1.5) * FxArt.BITS_LINGER, 2.0, randf_range(5.0, 8.0),
			BLOOD_MIST, randf() * 0.05, z0, randf_range(-4.0, 8.0), -6.0, 2.4, 0.5)
	for i in n(scene_fx, count * 2):
		var d := _ell(dir.angle() + randf_range(-1.4, 1.4) if dir != Vector2.ZERO else randf() * TAU)
		a.add(K.DOT, Vector2.ZERO, d * randf_range(40.0, 110.0), randf_range(1.0, 1.6) * FxArt.BITS_LINGER, 2.0 if randf() < 0.4 else 1.0, 1.0,
			BLOOD_DROP, 0.0, z0, randf_range(30.0, 90.0), -320.0, 1.0)


static func swirl(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, elem: String, spin := 3.0, inward := 1.0, dur := 0.2, rise := 20.0) -> void:
	var cols: Array = MOTE[_e(elem)]
	var a := make(scene_fx, pos, true)
	for i in n(scene_fx, count):
		var d := _ell(randf() * TAU) * radius * randf_range(0.6, 1.0)
		a.add(K.DOT, d, - d * inward * 1.4, randf_range(0.5, 0.9) * FxArt.BITS_LINGER, 2.0 if randf() < 0.3 else 1.0, 1.0, cols,
			randf() * dur, randf_range(0.0, 10.0), rise * randf_range(0.4, 1.2), 0.0, 1.0, 0.0, 0.3, spin * (1.0 if randf() < 0.85 else -1.0))


static func aftermath(scene_fx: SceneFeedback, pos: Vector2, radius: float, elem: String, tier := 1) -> void:
	var e := _e(elem)
	bloom(scene_fx, pos, radius, e, tier)
	match e:
		"fire":
			smoke(scene_fx, pos, radius, 6 + tier * 5, 0.5 + tier * 0.3, FIRE_SMOKE, 6.0, 0.22 + tier * 0.06)
			motes(scene_fx, pos, radius * 0.7, 8 + tier * 6, "fire", 0.9 + tier * 0.4, 34.0)
			smolder(scene_fx, pos, radius * 0.8, 1.2 + tier * 0.6)
			streaks(scene_fx, pos, 5 + tier * 5, "fire", Vector2(radius * 2.0, radius * 3.5))
		"cold":
			mist(scene_fx, pos, radius, 5 + tier * 3, FROST, 0.3, 2.0 + tier * 0.6)
			glints(scene_fx, pos, radius, 7 + tier * 5, "cold", 1.0 + tier * 0.4)
			snow(scene_fx, pos, radius, 8 + tier * 6)
		"light":
			crackle(scene_fx, pos, radius * 0.9, 10 + tier * 10, "light", 0.9 + tier * 0.5)
			smoke(scene_fx, pos, radius * 0.8, 3 + tier * 2, 0.3, HAZE["light"], 6.0, 0.2)
			motes(scene_fx, pos, radius * 0.6, 5 + tier * 3, "light", 0.5, 20.0)
		"magic":
			crackle(scene_fx, pos, radius * 0.7, 5 + tier * 4, "magic", 0.5 + tier * 0.3)
			swirl(scene_fx, pos, radius * 0.8, 8 + tier * 5, "magic", 2.5, -0.6, 0.2, 18.0)
			mist(scene_fx, pos, radius * 0.8, 3 + tier * 2, HAZE["magic"], 0.2, 1.4)
		"spirit", "toxic":
			mist(scene_fx, pos, radius, 4 + tier * 3, HAZE[e], 0.3, 2.0 + tier * 0.6)
			smoke(scene_fx, pos, radius * 0.7, 3 + tier * 3, 0.5, HAZE[e], 4.0, 0.2)
			motes(scene_fx, pos, radius * 0.8, 8 + tier * 5, e, 1.0 + tier * 0.4, 26.0)
		"blood":
			blood(scene_fx, pos, radius, 5 + tier * 3)
			mist(scene_fx, pos, radius * 0.8, 3 + tier * 2, BLOOD_MIST, 0.2, 1.6)
		_:
			dust(scene_fx, pos, radius, 6 + tier * 4)
			motes(scene_fx, pos, radius * 0.6, 4 + tier * 3, e, 0.4, 18.0)
