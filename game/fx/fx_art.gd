class_name FxArt


const DIR := "res://assets/fx/"


const LIGHT := {
	"fire": Color(1.0, 0.62, 0.25), "cold": Color(0.6, 0.88, 1.0), "light": Color(0.8, 0.7, 1.0),
	"magic": Color(0.86, 0.55, 1.0), "spirit": Color(0.55, 0.95, 0.7), "bone": Color(0.85, 0.95, 0.8),
	"toxic": Color(0.45, 1.0, 0.3), "blood": Color(0.9, 0.2, 0.15), "phys": Color(1.0, 0.92, 0.75),
	"rage": Color(1.0, 0.5, 0.25), "gold": Color(1.0, 0.85, 0.4),
}


const TAIL := 2.2
const RING_TAIL := 2.6
const LIGHT_LINGER := 2.0
const BITS_LINGER := 1.8
const MARK_LINGER := 2.6
const SIGIL_LINGER := 1.8
const BOLT_LINGER := 2.0
const HOLD_GAIN := 1.5


const RAMP := {"bone": "phys", "poison": "toxic"}

static var _cache := {}


static func ramp(elem: String) -> String:
	return RAMP.get(elem, elem)


static func tex(r: String, name: String, w: int, h: int, n: int) -> Texture2D:
	var file := "%s_%s_%dx%d_%d.png" % [r, name, w, h, n] if r != "" else "%s_%dx%d_%d.png" % [name, w, h, n]
	if not _cache.has(file):
		_cache[file] = load(DIR + file)
	return _cache[file]


static func flash(scene_fx: SceneFeedback, pos: Vector2, elem: String, radius: float, energy := 1.0, life := 0.6) -> FxLight:
	var l := FxLight.new()
	l.color = LIGHT.get(elem, Color.WHITE)
	l.radius = radius
	l.energy = energy
	l.life = life * LIGHT_LINGER
	l.curve = FxLight.Mode.FLASH
	FxLib.place(scene_fx, l, pos, true)
	return l


static func follow(scene_fx: SceneFeedback, node: Node2D, elem: String, radius: float, energy := 0.8, flick := 0.0, offset := Vector2.ZERO, life := 0.0) -> FxLight:
	var l := FxLight.new()
	l.color = LIGHT.get(elem, Color.WHITE)
	l.radius = radius
	l.energy = energy
	l.flicker = flick
	l.curve = FxLight.Mode.FOLLOW
	l.life = life
	l.follow = node
	l.follow_offset = offset
	FxLib.place(scene_fx, l, node.global_position + offset, true)
	return l


static func hold_light(scene_fx: SceneFeedback, pos: Vector2, elem: String, radius: float, energy: float, seconds: float) -> FxLight:
	var l := FxLight.new()
	l.color = LIGHT.get(elem, Color.WHITE)
	l.radius = radius
	l.energy = energy
	l.curve = FxLight.Mode.FOLLOW
	l.life = seconds
	FxLib.place(scene_fx, l, pos, true)
	return l


static func grow(scene_fx: SceneFeedback, pos: Vector2, elem: String, radius: float, energy: float, life: float) -> FxLight:
	var l := FxLight.new()
	l.color = LIGHT.get(elem, Color.WHITE)
	l.radius = radius
	l.energy = energy
	l.life = life
	l.curve = FxLight.Mode.GROW
	FxLib.place(scene_fx, l, pos, true)
	return l


static func sheet(scene_fx: SceneFeedback, t: Texture2D, n: int, pos: Vector2, ground := false, fps := 15.0, add := true, wait := 0.0) -> FxSheet:
	var s := FxSheet.spawn(scene_fx, t, n, pos, ground, fps, add, wait)
	if n >= 3:
		s.peak = 1
		s.tail = TAIL
	return s


static func linger(fx: Fx, peak: int, hold := 0.0, tail := TAIL) -> Fx:
	fx.peak = peak
	fx.peak_hold = hold * HOLD_GAIN
	fx.tail = tail
	return fx


static func ring(scene_fx: SceneFeedback, pos: Vector2, elem: String, r1: float, r0 := 6.0, delay := 0.0, fps := 16.0, inward := false) -> FxRingSheet:
	var g := FxRingSheet.new()
	g.texture = tex(ramp(elem), "ring_arc", 24, 8, 5)
	g.frames = 5
	g.fps = fps
	g.r0 = r0
	g.r1 = r1
	g.delay = delay
	g.inward = inward
	linger(g, 2, 0.0, RING_TAIL)
	FxLib.place(scene_fx, g, pos, true)
	return g


static func bits(scene_fx: SceneFeedback, pos: Vector2, elem: String, kind: String, count: int, speed: Vector2, life: Vector2, up := 0.0, spread := TAU, dir := 0.0) -> FxBits:
	var b := FxBits.new()
	match kind:
		"ember":
			b.texture = tex(ramp(elem), "ember", 3, 3, 3)
			b.frames = 3
			b.drag = 1.6
			b.lift = up
		"spark":
			b.texture = tex(ramp(elem), "spark", 6, 3, 3)
			b.frames = 3
			b.drag = 5.0
			b.align = true
	for i in FxLib.n(scene_fx, count):
		var a := dir + randf_range( - spread * 0.5, spread * 0.5)
		var v := Vector2(cos(a), sin(a) * 0.6) * randf_range(speed.x, speed.y)
		b.emit(Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)), v, randf_range(life.x, life.y) * BITS_LINGER, 0.0, randf_range(0.0, 0.05))
	FxLib.place(scene_fx, b, pos)
	return b


static func smoke(scene_fx: SceneFeedback, pos: Vector2, count: int, spread: float) -> void:
	FxAtmos.smoke(scene_fx, pos, spread * 2.0, count * 4, 0.5, FxAtmos.FIRE_SMOKE, 0.0)


static func scorch(scene_fx: SceneFeedback, pos: Vector2, name := "scorch", fps := 1.4) -> FxSheet:
	var s: FxSheet
	fps /= MARK_LINGER
	if name.begins_with("crater"):
		s = sheet(scene_fx, tex("", name, 64, 24, 5), 5, pos, true, fps, false)
	else:
		s = sheet(scene_fx, tex("", name, 48, 24, 4), 4, pos, true, fps, false)
	s.peak = -1
	s.z_index = -1
	return s


static func sigil(scene_fx: SceneFeedback, pos: Vector2, elem: String, radius: float, life := 0.6, spin := 1) -> FxSigil:
	var s := FxSigil.new()
	s.texture = tex(ramp(elem), "sigil_arc", 24, 8, 4)
	s.frames = 4
	s.fps = 12.0
	s.radius = radius
	s.life = life * SIGIL_LINGER
	s.spin = spin
	FxLib.place(scene_fx, s, pos, true)
	FxAtmos.motes(scene_fx, pos, radius, int(4 + radius * 0.25), elem, s.life * 0.7, 18.0, 0.0)
	return s


static func chunks(scene_fx: SceneFeedback, pos: Vector2, name: String, count: int, speed: Vector2, up: Vector2, life := Vector2(0.7, 1.0)) -> FxBits:
	var b := FxBits.new()
	b.texture = tex("", name, 5, 5, 2)
	b.frames = 2
	b.additive = false
	b.gravity = 420.0
	b.drag = 1.2
	b.spin = 9.0
	for i in FxLib.n(scene_fx, count):
		var a := randf() * TAU
		b.emit(Vector2(randf_range(-4.0, 4.0), randf_range(-2.0, 2.0)), Vector2(cos(a), sin(a) * 0.6) * randf_range(speed.x, speed.y),
			randf_range(life.x, life.y) * BITS_LINGER, randf_range(up.x, up.y))
	FxLib.place(scene_fx, b, pos)
	return b


static func dust(scene_fx: SceneFeedback, pos: Vector2, count: int, spread := 6.0, push := Vector2.ZERO) -> void:
	if FxAtmos.spare(scene_fx):
		FxAtmos.dust(scene_fx, pos, spread + 6.0, count * 2, false, push)
	var t := tex("dust", "smoke", 16, 16, 6)
	for i in maxi(FxLib.n(scene_fx, count), 1):
		var a := randf() * TAU
		var at := pos + Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, spread) + Vector2(0, -6)
		var s := sheet(scene_fx, t, 6, at.round(), true, randf_range(10.0, 13.0), false, randf_range(0.0, 0.06))
		s.flip_x = randf() < 0.5
		var tw := s.create_tween()
		tw.tween_property(s, "position", (at + Vector2(cos(a), sin(a) * 0.5) * randf_range(4.0, 10.0) + push * 12.0 + Vector2(0, -6)).round(), 0.5)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


static func dust_ring(scene_fx: SceneFeedback, pos: Vector2, count: int, radius: float) -> void:
	FxAtmos.dust(scene_fx, pos, radius, count * 2)
	var t := tex("dust", "smoke", 16, 16, 6)
	var n := maxi(FxLib.n(scene_fx, count), 3)
	for i in n:
		var a := TAU * i / n + randf_range(-0.2, 0.2)
		var d := Vector2(cos(a), sin(a) * 0.5)
		var s := sheet(scene_fx, t, 6, (pos + d * radius * 0.5 + Vector2(0, -6)).round(), true, randf_range(10.0, 13.0), false)
		s.flip_x = randf() < 0.5
		var tw := s.create_tween()
		tw.tween_property(s, "position", (pos + d * radius + Vector2(0, -8)).round(), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


static func icebits(scene_fx: SceneFeedback, ground: Vector2, height: float, count: int, speed := Vector2(40.0, 110.0)) -> FxBits:
	var b := FxBits.new()
	b.texture = tex("cold", "icebit", 4, 4, 2)
	b.frames = 2
	b.gravity = 380.0
	b.drag = 1.5
	b.bounce = 0.35
	for i in FxLib.n(scene_fx, count):
		var a := randf() * TAU
		b.emit(Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0)), Vector2(cos(a), sin(a) * 0.6) * randf_range(speed.x, speed.y),
			randf_range(0.5, 0.8) * BITS_LINGER, randf_range(60.0, 140.0), 0.0, height)
	FxLib.place(scene_fx, b, ground)
	return b


static func zaps(scene_fx: SceneFeedback, at: Vector2, r: String, count: int, spread: float, wait := 0.12) -> FxScatter:
	var s := FxScatter.new()
	s.texture = tex(r, "zap", 16, 16, 3)
	s.frames = 3
	s.fps = 20.0
	linger(s, 0, 0.04)
	FxLib.place(scene_fx, s, at)
	zaps_add(scene_fx, s, at, count, spread, wait)
	if count > 0:
		FxAtmos.crackle(scene_fx, at + Vector2(0, 8), spread + 6.0, count * 3, r, 0.35 + wait, 14.0)
	return s


static func zaps_add(scene_fx: SceneFeedback, s: FxScatter, at: Vector2, count: int, spread: float, wait := 0.12) -> void:
	if count <= 0:
		return
	var base := at - s.global_position
	for i in FxLib.n(scene_fx, count):
		var a := randf() * TAU
		s.add(base + Vector2(cos(a), sin(a) * 0.6) * randf_range(0.0, spread), randf() * wait, randf() < 0.5)


static func cracks(scene_fx: SceneFeedback, pos: Vector2, name: String, radius: float, count := 7, dir := Vector2.ZERO, half := PI) -> FxScatter:
	var s := FxScatter.new()
	s.texture = tex("", "crack_" + name, 32, 16, 5)
	s.frames = 5
	s.fps = 7.0
	s.additive = false
	s.z_index = -1
	linger(s, 1, 0.15, 2.0)
	var r0 := clampf(radius * 0.22, 5.0, 18.0)
	for i in count:
		if dir == Vector2.ZERO:
			var a := TAU * (i + randf_range(-0.3, 0.3)) / count
			var d := Vector2(cos(a), sin(a) * 0.5).normalized()
			s.add(d * (r0 + 16.0), randf() * 0.05, false, d.angle(), randf() < 0.5)
		else:
			var d := Vector2.from_angle(dir.angle() + lerpf( - half, half, (i + 0.5) / count) * 0.8 + randf_range(-0.1, 0.1))
			var far := randf_range(r0 + 16.0, maxf(radius * 0.85, r0 + 20.0))
			s.add(Vector2(d.x, d.y * 0.7) * far, far / radius * 0.12, false, d.angle(), randf() < 0.5)
	FxLib.place(scene_fx, s, pos, true)
	return s


static func cast(scene_fx: SceneFeedback, p: Player, elem: String, big := false) -> void:
	var hand := p.global_position + Vector2(p.facing * 10.0, -16.0)
	sheet(scene_fx, tex(ramp(elem), "cast", 24, 24, 4), 4, hand, false, 18.0)
	FxAtmos.swirl(scene_fx, hand + Vector2(0, 8), 10.0 if not big else 16.0, 6 if not big else 12, elem, 4.0, 1.0, 0.05, 10.0)
	flash(scene_fx, p.global_position, elem, 40.0 if not big else 64.0, 0.7 if not big else 1.0, 0.3 if not big else 0.45)


static func hit_small(scene_fx: SceneFeedback, at: Vector2, ground_pos: Vector2, elem: String, dir := Vector2.ZERO) -> void:
	sheet(scene_fx, tex(ramp(elem), "burst_s", 32, 32, 5), 5, at, false, 18.0)
	bits(scene_fx, at, elem, "spark", 5, Vector2(70.0, 160.0), Vector2(0.15, 0.3), 0.0, PI * 1.2 if dir != Vector2.ZERO else TAU, ( - dir).angle() if dir != Vector2.ZERO else 0.0)
	if FxAtmos.spare(scene_fx):
		FxAtmos.bloom(scene_fx, ground_pos, 14.0, elem, 0)
		FxAtmos.motes(scene_fx, ground_pos, 8.0, 5, elem, 0.3, 24.0, maxf(ground_pos.y - at.y, 0.0))
		if ramp(elem) == "fire":
			FxAtmos.smoke(scene_fx, ground_pos, 10.0, 4, 0.3, FxAtmos.FIRE_SMOKE, maxf(ground_pos.y - at.y, 0.0))
	flash(scene_fx, ground_pos, elem, 36.0, 0.7, 0.3)


static func hit(scene_fx: SceneFeedback, t: Actor, elem: String, dir: Vector2, heavy := false) -> void:
	if t == null or not is_instance_valid(t):
		return
	var r := ramp(elem)
	var at := t.center()
	t.anim.flash(0.08, FxSpell.pal(elem)[0])
	if FxLib._bright_budget(scene_fx):
		var f := sheet(scene_fx, tex(r, "flare", 24, 24, 4), 4, at, false, 20.0 if not heavy else 15.0)
		f.flip_x = randf() < 0.5
		if heavy:
			sheet(scene_fx, tex(r, "burst_s", 32, 32, 5), 5, at, false, 18.0)
	bits(scene_fx, at, elem, "spark", 4 if not heavy else 8, Vector2(80.0, 190.0), Vector2(0.12, 0.25), 0.0, 1.8, dir.angle())
	if heavy:
		if FxAtmos.spare(scene_fx):
			FxAtmos.bloom(scene_fx, t.global_position, 16.0, elem, 0)
			FxAtmos.motes(scene_fx, t.global_position, 8.0, 6, elem, 0.3, 24.0, t.body_height * 0.5)
		flash(scene_fx, t.global_position, elem, 44.0, 0.9, 0.3)


static func spark_hit(scene_fx: SceneFeedback, at: Vector2, elem: String, dir: Vector2, count := 4) -> void:
	if FxLib._bright_budget(scene_fx):
		var f := sheet(scene_fx, tex(ramp(elem), "flare", 24, 24, 4), 4, at, false, 22.0)
		f.flip_x = randf() < 0.5
	bits(scene_fx, at, elem, "spark", count, Vector2(70.0, 170.0), Vector2(0.1, 0.22), 0.0, 1.6, dir.angle())


static func shatter(scene_fx: SceneFeedback, at: Vector2, ground: Vector2, count := 10) -> void:
	icebits(scene_fx, ground, maxf(ground.y - at.y, 0.0), count)
	sheet(scene_fx, tex("cold", "burst_s", 32, 32, 5), 5, at, false, 18.0)
	if FxAtmos.spare(scene_fx):
		FxAtmos.mist(scene_fx, ground, 14.0, 3, FxAtmos.FROST, 0.1, 1.6)
		FxAtmos.glints(scene_fx, ground, 12.0, count / 2, "cold", 0.6, maxf(ground.y - at.y, 0.0) + 6.0)
		FxAtmos.snow(scene_fx, ground, 12.0, count / 2)
	flash(scene_fx, ground, "cold", 36.0, 0.7, 0.3)


static func death(scene_fx: SceneFeedback, m: Actor, elem: String) -> void:
	var at := m.center()
	match elem:
		"cold":
			scene_fx.play(&"ice_shatter", -4.0, 0.15)
			shatter(scene_fx, at, m.global_position, 14)
		"fire":
			sheet(scene_fx, tex("fire", "burst_s", 32, 32, 5), 5, at, false, 16.0)
			bits(scene_fx, at, "fire", "ember", 14, Vector2(10.0, 40.0), Vector2(0.5, 0.9), 70.0)
			if FxAtmos.spare(scene_fx):
				FxAtmos.smoke(scene_fx, m.global_position, 12.0, 8, 0.8, FxAtmos.FIRE_SMOKE, m.body_height * 0.6)
				FxAtmos.smolder(scene_fx, m.global_position, 10.0, 1.2)
			flash(scene_fx, m.global_position, "fire", 40.0, 0.8, 0.4)
		"light":
			zaps(scene_fx, at, "light", 3, 10.0)
			bits(scene_fx, at, "light", "spark", 10, Vector2(80.0, 200.0), Vector2(0.15, 0.3))
			if FxAtmos.spare(scene_fx):
				FxAtmos.smoke(scene_fx, m.global_position, 10.0, 3, 0.3, FxAtmos.HAZE["light"], m.body_height * 0.5)
			flash(scene_fx, m.global_position, "light", 40.0, 0.9, 0.3)
		_:
			bits(scene_fx, at, elem, "ember", 10, Vector2(5.0, 30.0), Vector2(0.4, 0.8), 60.0)
			if FxAtmos.spare(scene_fx):
				FxAtmos.motes(scene_fx, m.global_position, 8.0, 8, elem, 0.5, 26.0, m.body_height * 0.4)
				if FxAtmos.HAZE.has(ramp(elem)):
					FxAtmos.mist(scene_fx, m.global_position, 12.0, 2, FxAtmos.HAZE[ramp(elem)], 0.1, 1.4)
			flash(scene_fx, m.global_position, elem, 32.0, 0.6, 0.3)


static func explode(scene_fx: SceneFeedback, pos: Vector2, radius: float, elem: String, tier := 1) -> void:
	var r := ramp(elem)
	linger(sheet(scene_fx, tex(r, "burst", 48, 48, 7), 7, pos + Vector2(0, -14), false, 15.0), 1, 0.06 + tier * 0.06)
	for i in tier * 2:
		var a := randf() * TAU
		var s := sheet(scene_fx, tex(r, "burst_s", 32, 32, 5), 5, pos + Vector2(cos(a), sin(a) * 0.5) * radius * randf_range(0.45, 0.7) + Vector2(0, -10), false, 16.0, true, 0.06 + i * 0.05)
		s.flip_x = randf() < 0.5
	ring(scene_fx, pos, elem, radius, 6.0, 0.0, 18.0)
	if tier >= 1:
		ring(scene_fx, pos, elem, radius * 1.2, radius * 0.3, 0.07, 15.0)
	bits(scene_fx, pos + Vector2(0, -10), elem, "spark", 10 + tier * 8, Vector2(radius * 2.0, radius * 4.0), Vector2(0.18, 0.35))
	match elem:
		"fire":
			bits(scene_fx, pos + Vector2(0, -8), elem, "ember", 8 + tier * 6, Vector2(10.0, 40.0), Vector2(0.6, 1.1), 60.0)
			scorch(scene_fx, pos)
		"cold":
			icebits(scene_fx, pos, 10.0, 8 + tier * 5, Vector2(radius * 1.0, radius * 2.0))
			scorch(scene_fx, pos, "frost", 1.6)
		"light":
			zaps(scene_fx, pos + Vector2(0, -8), "light", 3 + tier * 2, radius * 0.8)
		"magic":
			zaps(scene_fx, pos + Vector2(0, -8), "magic", 2 + tier, radius * 0.6)
		"bone", "spirit":
			chunks(scene_fx, pos, "bone", 5 + tier * 3, Vector2(40.0, 110.0), Vector2(80.0, 150.0))
		"blood":
			scorch(scene_fx, pos, "blood", 1.2)
	if tier >= 2:
		var cr: String = {"fire": "fire", "light": "light", "magic": "light", "bone": "stone", "phys": "stone", "rage": "fire"}.get(elem, "")
		if cr != "":
			cracks(scene_fx, pos, cr, radius)
	FxAtmos.aftermath(scene_fx, pos, radius, elem, tier)
	if tier >= 2:
		FxRipple.spawn(scene_fx, pos, radius * 1.8, 6.0, 0.65, elem)
	flash(scene_fx, pos, elem, radius * (1.6 if tier < 2 else 2.0), 1.0 + tier * 0.2, 0.55 + tier * 0.15)


static func nova(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	var s := FxScatter.new()
	s.texture = tex("cold", "nova_spike", 12, 20, 6)
	s.frames = 6
	s.fps = 14.0
	linger(s, 2, 0.45, 1.6)
	for k in 3:
		var rr := radius * (0.36 + 0.31 * k)
		var n := clampi(int(TAU * rr * 0.75 / 16.0), 6, 26)
		for i in n:
			var a := TAU * (i + 0.5 * (k % 2)) / n + randf_range(-0.08, 0.08)
			s.add(Vector2(cos(a), sin(a) * 0.5) * rr + Vector2(0, -9), k * 0.07 + randf() * 0.02, randf() < 0.5)
	FxLib.place(scene_fx, s, pos)
	FxAtmos.mist(scene_fx, pos, radius * 1.1, 12, FxAtmos.FROST, 0.4, 2.8)
	FxAtmos.glints(scene_fx, pos, radius, 18, "cold", 1.6, 24.0)
	FxAtmos.snow(scene_fx, pos, radius, 20, 0.8)


static func pillars(scene_fx: SceneFeedback, pos: Vector2, radius: float, hold: float) -> void:
	var t := tex("cold", "ice_pillar", 16, 32, 9)
	var n := clampi(int(TAU * radius * 0.75 / 13.0), 6, 22)
	for i in n:
		var a := TAU * i / n + randf_range(-0.06, 0.06)
		var p := FxHoldSheet.new()
		p.texture = t
		p.frames = 9
		p.fps = 16.0
		p.loop_from = 4
		p.loop_to = 4
		p.additive = false
		p.delay = i * 0.012
		p.hold = hold + i * 0.02
		p.flip_x = randf() < 0.5
		var at := (pos + Vector2(cos(a), sin(a) * 0.5) * radius + Vector2(0, -15)).round()
		if sin(a) < 0.0:
			FxLib.place(scene_fx, p, at, true)
		else:
			FxLib.place(scene_fx, p, at)
	hold_light(scene_fx, pos, "cold", radius * 1.6, 0.8, hold)
	FxAtmos.mist(scene_fx, pos, radius * 1.2, 6 + int(hold * 3.0), FxAtmos.FROST, hold * 0.8, 2.4)
	FxAtmos.glints(scene_fx, pos, radius * 1.1, 6 + int(hold * 6.0), "cold", hold, 30.0)


static func blink(scene_fx: SceneFeedback, feet: Vector2, reverse := false) -> void:
	var s := sheet(scene_fx, tex("magic", "blink", 24, 48, 6), 6, feet + Vector2(0, -23), false, 18.0)
	s.reverse = reverse
	bits(scene_fx, feet + Vector2(0, -12), "magic", "ember", 8, Vector2(10.0, 40.0), Vector2(0.4, 0.7), 60.0)
	FxAtmos.swirl(scene_fx, feet, 18.0, 16, "magic", 5.0, -0.8 if reverse else 1.0, 0.1, 40.0)
	FxAtmos.mist(scene_fx, feet, 14.0, 3, FxAtmos.HAZE["magic"], 0.1, 1.2)
	flash(scene_fx, feet, "magic", 48.0, 1.0, 0.35)


static func flame_jet(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, reach: float, half: float) -> void:
	var t := tex("fire", "flame_puff", 20, 16, 6)
	for i in 5:
		var a := dir.angle() + randf_range( - half, half) * 0.7
		var d := Vector2.from_angle(a)
		var s := sheet(scene_fx, t, 6, (origin + d * 4.0).round(), false, 15.0, true, i * 0.04)
		s.flip_x = d.x < 0.0
		s.angle = ( - d).angle() if s.flip_x else a
		s.flip_y = randf() < 0.5
		var tw := s.create_tween()
		tw.tween_interval(i * 0.04)
		tw.tween_property(s, "position", (origin + d * reach * randf_range(0.7, 1.0)).round(), 0.4)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if randf() < 0.5:
		var a := dir.angle() + randf_range( - half, half) * 0.6
		var s := sheet(scene_fx, tex("fire", "burst_s", 32, 32, 5), 5, origin + Vector2.from_angle(a) * reach * randf_range(0.7, 0.95), false, 18.0, true, 0.1)
		s.flip_x = randf() < 0.5
	bits(scene_fx, origin + dir * reach * 0.5, "fire", "spark", 4, Vector2(reach * 1.5, reach * 3.0), Vector2(0.15, 0.3), 0.0, half * 1.4, dir.angle())
	bits(scene_fx, origin + dir * reach * 0.5, "fire", "ember", 4, Vector2(10.0, 40.0), Vector2(0.3, 0.6), 50.0, half * 2.0, dir.angle())
	var core := FxAtmos.make(scene_fx, origin, true)
	for i in FxAtmos.n(scene_fx, 6):
		var d := Vector2.from_angle(dir.angle() + randf_range( - half, half) * 0.6)
		core.add(FxAtmos.K.FLARE, d * 3.0, d * reach * randf_range(2.0, 2.8), randf_range(0.3, 0.45), 2.0, randf_range(5.0, 9.0),
			FxAtmos.FIRE_FLARE, i * 0.03, 0.0, randf_range(4.0, 14.0), 10.0, 3.5)
	var end := origin + Vector2(0, 11) + dir * reach * 0.85
	FxAtmos.smoke(scene_fx, end, reach * 0.3, 3, 0.2, FxAtmos.FIRE_SMOKE, 10.0)
	FxAtmos.motes(scene_fx, end, reach * 0.25, 3, "fire", 0.2, 34.0, 8.0)


static func static_field(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	explode(scene_fx, pos, radius, "light", 2)
	var s := FxScatter.new()
	s.texture = tex("light", "zap", 16, 16, 3)
	s.frames = 3
	s.fps = 20.0
	linger(s, 0, 0.06)
	var n := clampi(int(TAU * radius * 0.75 / 24.0), 8, 24)
	for i in n:
		var a := TAU * i / n + randf_range(-0.1, 0.1)
		s.add(Vector2(cos(a), sin(a) * 0.5) * radius * randf_range(0.85, 1.05) + Vector2(0, -6), 0.05 + i * 0.25 / n, randf() < 0.5)
	FxLib.place(scene_fx, s, pos)
	FxAtmos.crackle(scene_fx, pos, radius * 1.05, 30, "light", 1.4, 10.0)


static func meteor_impact(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	linger(sheet(scene_fx, tex("fire", "meteor_impact", 96, 72, 8), 8, pos + Vector2(0, -22), false, 14.0), 1, 0.2)
	for i in 3:
		var a := TAU * i / 3.0 + randf_range(-0.4, 0.4)
		var s := sheet(scene_fx, tex("fire", "burst", 48, 48, 7), 7, pos + Vector2(cos(a), sin(a) * 0.5) * radius * 0.6 + Vector2(0, -12), false, 16.0, true, 0.08 + i * 0.06)
		s.flip_x = i % 2 == 1
	scorch(scene_fx, pos, "crater", 2.0)
	ring(scene_fx, pos, "fire", radius * 1.15, 8.0, 0.0, 18.0)
	ring(scene_fx, pos, "fire", radius * 1.5, radius * 0.4, 0.1, 14.0)
	chunks(scene_fx, pos, "rockbit", 10, Vector2(40.0, 120.0), Vector2(90.0, 170.0))
	bits(scene_fx, pos + Vector2(0, -12), "fire", "spark", 24, Vector2(radius * 2.5, radius * 5.0), Vector2(0.2, 0.4))
	bits(scene_fx, pos + Vector2(0, -10), "fire", "ember", 22, Vector2(10.0, 60.0), Vector2(0.8, 1.4), 70.0)
	FxAtmos.bloom(scene_fx, pos, radius * 1.2, "fire", 2)
	FxAtmos.smoke(scene_fx, pos, radius * 1.1, 30, 1.4, FxAtmos.FIRE_SMOKE, 14.0, 0.3)
	FxAtmos.motes(scene_fx, pos, radius, 30, "fire", 1.6, 40.0)
	FxAtmos.streaks(scene_fx, pos, 18, "fire", Vector2(radius * 2.5, radius * 4.5))
	FxAtmos.dust(scene_fx, pos, radius * 1.1, 16)
	FxRipple.spawn(scene_fx, pos, radius * 2.2, 7.0, 0.7, "fire")
	flash(scene_fx, pos, "fire", radius * 2.2, 1.7, 0.9)


static func corpse_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	linger(sheet(scene_fx, tex("toxic", "corpse_burst", 96, 80, 8), 8, pos + Vector2(0, -16), false, 15.0), 1, 0.2)
	for i in 2:
		var a := PI * i + randf_range(-0.6, 0.6)
		var s := sheet(scene_fx, tex("toxic", "burst", 48, 48, 7), 7, pos + Vector2(cos(a), sin(a) * 0.5) * radius * 0.55 + Vector2(0, -12), false, 16.0, true, 0.07 + i * 0.07)
		s.flip_x = i == 1
	ring(scene_fx, pos, "toxic", radius, 6.0, 0.0, 20.0)
	ring(scene_fx, pos, "toxic", radius * 1.25, radius * 0.35, 0.08, 15.0)
	chunks(scene_fx, pos + Vector2(0, -6), "gore", 8, Vector2(50.0, 130.0), Vector2(100.0, 180.0))
	chunks(scene_fx, pos + Vector2(0, -6), "bone", 6, Vector2(50.0, 130.0), Vector2(110.0, 190.0))
	bits(scene_fx, pos + Vector2(0, -10), "toxic", "spark", 22, Vector2(radius * 2.2, radius * 4.5), Vector2(0.2, 0.4))
	bits(scene_fx, pos + Vector2(0, -8), "toxic", "ember", 18, Vector2(5.0, 35.0), Vector2(0.9, 1.5), 80.0)
	scorch(scene_fx, pos, "stain", 1.2)
	FxAtmos.bloom(scene_fx, pos, radius * 1.1, "toxic", 2)
	FxAtmos.blood(scene_fx, pos, radius * 0.8, 8)
	FxAtmos.smoke(scene_fx, pos, radius * 0.9, 16, 0.8, FxAtmos.HAZE["toxic"], 6.0, 0.25)
	FxAtmos.mist(scene_fx, pos, radius * 1.2, 12, FxAtmos.HAZE["toxic"], 0.6, 3.0)
	FxAtmos.motes(scene_fx, pos, radius, 24, "spirit", 1.6, 30.0)
	FxRipple.spawn(scene_fx, pos, radius * 2.0, 6.0, 0.6, "toxic")
	flash(scene_fx, pos, "toxic", radius * 2.0, 1.8, 0.8)


static func flame(parent: Node2D, at: Vector2, r: String) -> FxSheet:
	var f := FxSheet.new()
	f.texture = tex(r, "flame", 16, 24, 4)
	f.frames = 4
	f.loop = true
	f.fps = randf_range(9.0, 12.0)
	f.time = randf() * 0.4
	f.flip_x = randf() < 0.5
	f.position = (at + Vector2(0, -11)).round()
	parent.add_child(f)
	return f


const CURSE_RAMP := {"amplify": "rage", "decrepify": "phys", "thirst": "blood", "reanimate": "spirit", "terror": "magic"}


static func raise(scene_fx: SceneFeedback, feet: Vector2, r := "spirit") -> void:
	linger(sheet(scene_fx, tex(r, "raise", 24, 32, 7), 7, feet + Vector2(0, -15), false, 14.0), 3, 0.15)
	bits(scene_fx, feet + Vector2(0, -6), r, "ember", 8, Vector2(5.0, 25.0), Vector2(0.5, 0.9), 60.0)
	FxAtmos.mist(scene_fx, feet, 14.0, 4, FxAtmos.HAZE.get(r, FxAtmos.HAZE["spirit"]), 0.2, 1.8)
	FxAtmos.motes(scene_fx, feet, 10.0, 10, r, 0.6, 30.0)
	flash(scene_fx, feet, r, 44.0, 0.9, 0.4)


static func golem_rise(scene_fx: SceneFeedback, feet: Vector2) -> void:
	scorch(scene_fx, feet, "crater_stone", 2.5)
	explode(scene_fx, feet, 28.0, "bone", 1)
	chunks(scene_fx, feet, "rockbit", 8, Vector2(40.0, 100.0), Vector2(90.0, 150.0))
	dust_ring(scene_fx, feet, 6, 26.0)


static func wisp(scene_fx: SceneFeedback, from: Vector2, to: Actor, r := "spirit") -> void:
	var s := FxSheet.new()
	s.texture = tex(r, "wisp", 9, 9, 4)
	s.frames = 4
	s.loop = true
	s.fps = 12.0
	FxLib.place(scene_fx, s, from.round())
	var tw := s.create_tween()
	tw.tween_method( func(k: float) -> void:
		if is_instance_valid(to):
			var p := from.lerp(to.center(), k * k)
			s.position = (p + Vector2(0, - sin(k * PI) * 18.0)).round(), 0.0, 1.0, 0.45)
	tw.tween_callback( func() -> void:
		if is_instance_valid(to):
			bits(scene_fx, to.center(), r, "ember", 3, Vector2(10.0, 30.0), Vector2(0.2, 0.4), 30.0)
		s.queue_free())


static func collapse(scene_fx: SceneFeedback, a: Actor, dir: Vector2, tint := Color.WHITE) -> void:
	scene_fx.play(&"kill_shatter", 0.0, 0.15)
	FxShards.burst(scene_fx, a, dir, 0.45, tint)
	chunks(scene_fx, a.global_position, "bone", 5, Vector2(20.0, 60.0), Vector2(50.0, 100.0))
	dust(scene_fx, a.global_position, 2, 4.0, dir)


static func slash(scene_fx: SceneFeedback, chest: Vector2, dir: Vector2, big := false, rage := false, down := true) -> FxSheet:
	var r := "rage" if rage else "phys"
	var s: FxSheet
	if big:
		s = sheet(scene_fx, tex(r, "slash_big", 32, 72, 4), 4, (chest + dir * 22.0).round(), false, 16.0)
	else:
		s = sheet(scene_fx, tex(r, "slash", 24, 52, 4), 4, (chest + dir * 17.0).round(), false, 18.0)
	s.angle = dir.angle()
	s.flip_y = (dir.x < 0.0) == down
	return s


static func melee_hit(scene_fx: SceneFeedback, t: Actor, dir: Vector2, heavy := false, r := "phys") -> void:
	if t == null or not is_instance_valid(t):
		return
	var at := t.center()
	scene_fx.play(&"hit_heavy" if heavy else &"hit_light")
	if heavy or FxLib._bright_budget(scene_fx):
		var f := sheet(scene_fx, tex(r, "flare", 24, 24, 4), 4, at, false, 15.0 if heavy else 20.0)
		f.flip_x = randf() < 0.5
	bits(scene_fx, at, r, "spark", 9 if heavy else 5, Vector2(90.0, 220.0), Vector2(0.12, 0.25), 0.0, 1.4, dir.angle())
	if heavy:
		sheet(scene_fx, tex(r, "burst_s", 32, 32, 5), 5, at, false, 18.0)
		ring(scene_fx, t.global_position, r, 26.0, 4.0, 0.0, 20.0)
		dust(scene_fx, t.global_position, 2, 4.0, dir)
		if FxAtmos.spare(scene_fx):
			FxAtmos.streaks(scene_fx, t.global_position, 6, r, Vector2(80.0, 180.0), dir.angle(), 0.8, t.body_height * 0.5)
		flash(scene_fx, t.global_position, r, 44.0, 0.8, 0.3)


static func crit(scene_fx: SceneFeedback, t: Actor, dir: Vector2) -> void:
	scene_fx.play(&"crit")
	scene_fx.flash(Color(1, 0.95, 0.8), 0.07)
	if t == null or not is_instance_valid(t) or not FxLib._bright_budget(scene_fx):
		return
	var f := sheet(scene_fx, tex("phys", "flare", 24, 24, 4), 4, t.center(), false, 12.0)
	f.flip_x = dir.x < 0.0
	sheet(scene_fx, tex("phys", "burst_s", 32, 32, 5), 5, t.center() + dir * 4.0, false, 20.0)
	flash(scene_fx, t.global_position, "phys", 40.0, 0.8, 0.25)


static func bash_charge(scene_fx: SceneFeedback, p: Player, dir: Vector2, rage := false) -> void:
	var r := "rage" if rage else "phys"
	var tip := p.global_position + Vector2( - dir.x * 6.0, -26.0)
	var f := sheet(scene_fx, tex(r, "flare", 24, 24, 4), 4, tip.round(), false, 22.0)
	f.flip_x = dir.x < 0.0
	FxAtmos.swirl(scene_fx, tip, 20.0, 10, r, 4.0, 1.0, 0.06, 4.0)
	dust(scene_fx, p.global_position, 2, 4.0, - dir)
	follow(scene_fx, p, r, 40.0, 0.7, 0.0, Vector2(0, -20), 0.25)


static func bash_wave(scene_fx: SceneFeedback, from: Vector2, dir: Vector2, rage := false, dist := 72.0) -> void:
	var r := "rage" if rage else "phys"
	var w := sheet(scene_fx, tex(r, "bash_wave", 24, 48, 4), 4, from.round(), false, 13.0)
	linger(w, 1, 0.04)
	w.angle = dir.angle()
	var tw := w.create_tween()
	tw.tween_property(w, "position", (from + dir * dist).round(), 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	FxAtmos.streaks(scene_fx, from + Vector2(0, 8), 8, r, Vector2(160.0, 280.0), dir.angle(), 0.18, 8.0)


static func bash_impact(scene_fx: SceneFeedback, t: Actor, dir: Vector2, rage := false) -> void:
	if t == null or not is_instance_valid(t):
		return
	var r := "rage" if rage else "phys"
	var at := t.center()
	var feet := t.global_position
	scene_fx.play(&"hit_heavy")
	scene_fx.play(&"body_thud", -2.0, 0.08)
	linger(sheet(scene_fx, tex(r, "smash_star", 48, 48, 5), 5, at.round(), false, 16.0), 1, 0.06)
	var f := sheet(scene_fx, tex(r, "flare", 24, 24, 4), 4, at, false, 14.0)
	f.flip_x = randf() < 0.5
	sheet(scene_fx, tex(r, "burst_s", 32, 32, 5), 5, at + dir * 6.0, false, 16.0, true, 0.03)
	bash_wave(scene_fx, at + dir * 8.0, dir, rage, 80.0)
	ring(scene_fx, feet, r, 40.0, 6.0, 0.0, 18.0)
	ring(scene_fx, feet, r, 26.0, 4.0, 0.07, 16.0)
	bits(scene_fx, at, r, "spark", 14, Vector2(120.0, 280.0), Vector2(0.14, 0.3), 0.0, 0.9, dir.angle())
	cracks(scene_fx, feet, "stone", 30.0, 3, dir, 0.7)
	FxAtmos.streaks(scene_fx, feet, 12, r, Vector2(120.0, 240.0), dir.angle(), 0.5, t.body_height * 0.5)
	FxAtmos.dust(scene_fx, feet, 20.0, 9, false, dir * 1.6)
	FxAtmos.bloom(scene_fx, at, 18.0, r, 0)
	FxRipple.spawn(scene_fx, feet, 76.0, 5.0, 0.45, r)
	flash(scene_fx, feet, r, 80.0, 1.4, 0.45)


static func execute_mark(scene_fx: SceneFeedback, p: Player, t: Actor) -> void:
	if t != null and is_instance_valid(t):
		var off := Vector2(0, - t.body_height - 8.0)
		var m := sheet(scene_fx, tex("blood", "exec_mark", 16, 16, 4), 4, t.global_position + off, false, 22.0)
		linger(m, 2, 0.12)
		m.follow = t
		m.follow_offset = off
	scene_fx.vignette(Color(0.55, 0.0, 0.0), 0.45)
	FxAtmos.swirl(scene_fx, p.global_position + Vector2(0, -26), 22.0, 10, "blood", 4.0, 1.0, 0.08, 4.0)


static func execute(scene_fx: SceneFeedback, t: Actor, dir: Vector2, killed := false) -> void:
	scene_fx.play(&"execute_chop", 0.0, 0.05)
	scene_fx.play(&"crit")
	scene_fx.play(&"enemy_slam", -6.0, 0.05)
	scene_fx.flash(Color(1.0, 0.55, 0.5), 0.16)
	scene_fx.vignette(Color(0.75, 0.02, 0.02), 0.65)
	var feet := t.global_position
	var g := linger(sheet(scene_fx, tex("blood", "guillotine", 40, 120, 5), 5, (feet + Vector2(0, -48)).round(), false, 15.0), 1, 0.08) as FxSheet
	g.flip_x = dir.x < 0.0
	sheet(scene_fx, tex("rage", "flare", 24, 24, 4), 4, t.center(), false, 14.0, true, 0.03)
	sheet(scene_fx, tex("blood", "burst_s", 32, 32, 5), 5, t.center(), false, 16.0, true, 0.05)
	ring(scene_fx, feet, "blood", 56.0, 8.0, 0.02, 16.0)
	ring(scene_fx, feet, "rage", 34.0, 5.0, 0.0, 20.0)
	cracks(scene_fx, feet, "fire", 42.0, 6)
	scorch(scene_fx, feet, "blood", 1.4)
	bits(scene_fx, t.center(), "blood", "spark", 16, Vector2(80.0, 220.0), Vector2(0.15, 0.32), 0.0, 1.8, dir.angle())
	bits(scene_fx, feet + Vector2(0, -6), "blood", "spark", 10, Vector2(90.0, 200.0), Vector2(0.15, 0.3), 0.0, 0.5, - PI / 2.0)
	bits(scene_fx, t.center(), "blood", "ember", 12, Vector2(10.0, 40.0), Vector2(0.4, 0.8), 30.0)
	FxAtmos.blood(scene_fx, feet, 26.0, 10, dir, t.body_height * 0.5)
	FxAtmos.blood(scene_fx, feet, 14.0, 5, Vector2.ZERO, 4.0)
	FxAtmos.dust(scene_fx, feet, 26.0, 8)
	FxAtmos.streaks(scene_fx, feet, 10, "blood", Vector2(100.0, 220.0), 0.0, PI, 4.0)
	FxRipple.spawn(scene_fx, feet, 92.0, 6.0, 0.5, "blood")
	flash(scene_fx, feet, "blood", 96.0, 1.5, 0.5)
	if killed:
		ring(scene_fx, feet, "blood", 78.0, 10.0, 0.14, 13.0)
		FxAtmos.motes(scene_fx, feet, 22.0, 16, "rage", 1.0, 44.0)
		FxAtmos.blood(scene_fx, feet, 20.0, 4, Vector2.ZERO, 14.0)


static func takeoff(scene_fx: SceneFeedback, feet: Vector2) -> void:
	dust_ring(scene_fx, feet, 6, 14.0)
	ring(scene_fx, feet, "phys", 20.0, 3.0, 0.0, 18.0)


static func ground_smash(scene_fx: SceneFeedback, pos: Vector2, radius: float, big := true, inward := false) -> void:
	linger(sheet(scene_fx, tex("phys", "impact", 48, 32, 5), 5, pos + Vector2(0, -7), true, 15.0), 1, 0.12)
	if inward:
		ring(scene_fx, pos, "phys", radius * 1.05, 10.0, 0.0, 16.0, true)
		ring(scene_fx, pos, "phys", radius * 0.8, 8.0, 0.07, 16.0, true)
	else:
		ring(scene_fx, pos, "phys", radius * 1.1, 6.0, 0.0, 18.0)
		ring(scene_fx, pos, "phys", radius * 0.8, 4.0, 0.08, 15.0)
	cracks(scene_fx, pos, "stone", radius, 9 if big else 6)
	scorch(scene_fx, pos, "crater_stone", 2.0)
	chunks(scene_fx, pos, "rockbit", 12 if big else 6, Vector2(40.0, 110.0), Vector2(90.0, 170.0))
	if inward:
		var t := tex("dust", "smoke", 16, 16, 6)
		var n := maxi(FxLib.n(scene_fx, 10), 4)
		for i in n:
			var a := TAU * i / n + randf_range(-0.2, 0.2)
			var d := Vector2(cos(a), sin(a) * 0.5)
			var s := sheet(scene_fx, t, 6, (pos + d * radius * 0.95 + Vector2(0, -6)).round(), false, randf_range(10.0, 13.0), false)
			s.flip_x = randf() < 0.5
			var tw := s.create_tween()
			tw.tween_property(s, "position", (pos + d * 8.0 + Vector2(0, -8)).round(), 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else:
		dust_ring(scene_fx, pos, 8 if big else 5, radius * 0.8)
	FxAtmos.dust(scene_fx, pos, radius, 12 if big else 8, inward)
	FxAtmos.bloom(scene_fx, pos, radius * 0.6, "phys", 0)
	FxAtmos.motes(scene_fx, pos, radius * 0.7, 10 if big else 6, "phys", 0.5, 22.0)
	if big:
		FxRipple.spawn(scene_fx, pos, radius * 1.6, 5.0, 0.5, "phys")
	flash(scene_fx, pos, "phys", radius * (1.5 if big else 1.2), 1.2 if big else 0.9, 0.5 if big else 0.4)


static func whirl(scene_fx: SceneFeedback, a: Actor, rage := false) -> FxSheet:
	var s := FxSheet.new()
	s.texture = tex("rage" if rage else "phys", "whirl", 64, 32, 4)
	s.frames = 4
	s.loop = true
	s.fps = 24.0
	s.follow = a
	s.follow_offset = Vector2(0, -9)
	FxLib.place(scene_fx, s, a.global_position + Vector2(0, -9))
	return s


static func fury_cleave(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, reach: float, half: float, power: float) -> void:
	scene_fx.play(&"fury_cleave", -4.0 + power * 4.0, 0.03)
	scene_fx.flash(Color(1.0, 0.6, 0.4), 0.1 + power * 0.12)
	scene_fx.vignette(Color(1.0, 0.2, 0.05), 0.3 + power * 0.3)
	slash(scene_fx, origin + Vector2(0, -10), dir, true, true)
	var a := FxRingSheet.flat_angle(dir)
	for k in 1 + roundi(power * 2.0):
		var g := ring(scene_fx, origin, "rage", reach * (1.1 + power * 0.4) * (1.0 + k * 0.18), 10.0, k * 0.06, 16.0)
		g.arc_from = a - half * 1.1
		g.arc_to = a + half * 1.1
	cracks(scene_fx, origin, "fire", reach * (1.0 + power * 0.5), 3 + roundi(power * 4.0), dir, half)
	var mid := origin + dir * reach * 0.5 + Vector2(0, -8)
	bits(scene_fx, mid, "rage", "spark", 8 + roundi(power * 12.0), Vector2(reach * 1.5, reach * 3.5), Vector2(0.15, 0.35), 0.0, half * 2.0, dir.angle())
	bits(scene_fx, mid, "rage", "ember", 8 + roundi(power * 16.0), Vector2(20.0, 70.0), Vector2(0.5, 0.9), 50.0, half * 2.0, dir.angle())
	var far := origin + dir * reach * 0.6
	FxAtmos.motes(scene_fx, far, reach * 0.5, 10 + roundi(power * 20.0), "rage", 1.0 + power, 34.0)
	FxAtmos.smoke(scene_fx, far, reach * 0.6, 4 + roundi(power * 10.0), 0.6 + power * 0.6, FxAtmos.FIRE_SMOKE, 2.0)
	FxAtmos.dust(scene_fx, origin + dir * reach * 0.4, reach * 0.5, 6 + roundi(power * 6.0), false, dir)
	if power >= 0.5:
		FxRipple.spawn(scene_fx, origin + dir * reach * 0.4, reach * (1.0 + power * 0.6), 3.0 + power * 3.0, 0.45, "rage")
	flash(scene_fx, origin + dir * reach * 0.5, "rage", reach * (1.4 + power * 0.8), 1.0 + power * 0.6, 0.4 + power * 0.3)


static func shout(scene_fx: SceneFeedback, a: Actor, r: String, radius: float, rings := 3) -> void:
	var off := a.center() - a.global_position
	for k in 2:
		var s := FxSheet.new()
		s.texture = tex(r, "shout", 32, 32, 5)
		s.frames = 5
		s.fps = 16.0
		s.delay = k * 0.1
		s.follow = a
		s.follow_offset = off
		FxLib.place(scene_fx, s, a.center())
	for k in rings:
		ring(scene_fx, a.global_position, r, radius * (1.0 - k * 0.22), 10.0, k * 0.07, 16.0)
	FxRipple.spawn(scene_fx, a.global_position, radius * 1.2, 4.0, 0.5, r)
	FxAtmos.dust(scene_fx, a.global_position, radius * 0.4, 8)
	FxAtmos.swirl(scene_fx, a.global_position, radius * 0.5, 12, r, 1.5, -1.0, 0.1, 20.0)
	flash(scene_fx, a.global_position, r, radius * 1.2, 0.9, 0.5)


static func armor_break(scene_fx: SceneFeedback, t: Actor) -> void:
	var s := sheet(scene_fx, tex("rage", "armor_break", 16, 16, 5), 5, t.center(), false, 14.0, true, randf() * 0.08)
	s.follow = t
	s.follow_offset = t.center() - t.global_position


static func fear_mark(scene_fx: SceneFeedback, t: Actor) -> void:
	var off := Vector2(0, - t.body_height - 10)
	var s := sheet(scene_fx, tex("magic", "fear_mark", 8, 16, 5), 5, t.global_position + off, false, 10.0, true, randf() * 0.1)
	s.follow = t
	s.follow_offset = off


static func taunt_mark(scene_fx: SceneFeedback, t: Actor) -> void:
	var off := Vector2(0, - t.body_height - 10)
	var s := sheet(scene_fx, tex("rage", "fear_mark", 8, 16, 5), 5, t.global_position + off, false, 10.0, true, randf() * 0.1)
	s.follow = t
	s.follow_offset = off


static func unyield(scene_fx: SceneFeedback, a: Actor) -> void:
	var s := sheet(scene_fx, tex("gold", "unyield", 32, 48, 6), 6, a.global_position + Vector2(0, -20), false, 12.0)
	linger(s, 1, 0.2)
	s.follow = a
	s.follow_offset = Vector2(0, -20)
	ring(scene_fx, a.global_position, "gold", 40.0, 6.0, 0.0, 16.0)
	bits(scene_fx, a.global_position + Vector2(0, -10), "gold", "ember", 12, Vector2(10.0, 40.0), Vector2(0.6, 1.0), 70.0)
	FxAtmos.swirl(scene_fx, a.global_position, 22.0, 20, "gold", 3.0, 0.4, 0.6, 50.0)
	FxAtmos.glints(scene_fx, a.global_position, 22.0, 10, "gold", 1.0, 40.0)
	flash(scene_fx, a.global_position, "gold", 72.0, 1.3, 0.6)


static func scavenge_call(scene_fx: SceneFeedback, a: Actor, radius: float) -> void:
	sheet(scene_fx, tex("gold", "flare", 24, 24, 4), 4, a.center(), false, 14.0)
	ring(scene_fx, a.global_position, "gold", radius, 8.0, 0.0, 16.0)
	flash(scene_fx, a.global_position, "gold", 44.0, 0.7, 0.35)


static func scavenge_corpse(scene_fx: SceneFeedback, pos: Vector2, found: bool) -> void:
	scene_fx.play(&"scavenge_rummage", -2.0, 0.12)
	dust(scene_fx, pos, 2, 4.0)
	if not found:
		return
	scene_fx.play(&"coins", -4.0, 0.1)
	sheet(scene_fx, tex("gold", "flare", 24, 24, 4), 4, pos + Vector2(0, -8), false, 14.0, true, 0.05)
	bits(scene_fx, pos + Vector2(0, -4), "gold", "ember", 10, Vector2(10.0, 30.0), Vector2(0.5, 0.9), 70.0)
	flash(scene_fx, pos, "gold", 32.0, 0.6, 0.35)


static func potion(scene_fx: SceneFeedback, a: Actor) -> void:
	scene_fx.play(&"potion")
	var s := sheet(scene_fx, tex("blood", "cast", 24, 24, 4), 4, a.center(), false, 12.0)
	s.follow = a
	s.follow_offset = a.center() - a.global_position
	bits(scene_fx, a.global_position + Vector2(0, -10), "blood", "ember", 10, Vector2(5.0, 25.0), Vector2(0.5, 0.8), 60.0)
	FxAtmos.swirl(scene_fx, a.global_position, 12.0, 8, "blood", 3.0, 0.5, 0.2, 30.0)
	flash(scene_fx, a.global_position, "blood", 36.0, 0.6, 0.4)


static func proc(scene_fx: SceneFeedback, a: Actor, r: String, big := false) -> void:
	r = ramp(r)
	if not LIGHT.has(r):
		r = "phys"
	var s := sheet(scene_fx, tex(r, "cast", 24, 24, 4), 4, a.center(), false, 14.0 if big else 18.0)
	s.follow = a
	s.follow_offset = a.center() - a.global_position
	if big:
		ring(scene_fx, a.global_position, r, 34.0, 6.0, 0.0, 18.0)
	FxAtmos.motes(scene_fx, a.global_position, 10.0, 8 if big else 4, r, 0.2, 26.0, 4.0)
	flash(scene_fx, a.global_position, r, 52.0 if big else 34.0, 0.9 if big else 0.6, 0.35)


static func bump(scene_fx: SceneFeedback, at: Vector2, ground: Vector2, dir: Vector2) -> void:
	sheet(scene_fx, tex("phys", "burst_s", 32, 32, 5), 5, at, false, 18.0)
	chunks(scene_fx, ground, "rockbit", 5, Vector2(30.0, 80.0), Vector2(60.0, 120.0))
	bits(scene_fx, at, "phys", "spark", 8, Vector2(60.0, 160.0), Vector2(0.12, 0.25), 0.0, 2.0, dir.angle())
	dust(scene_fx, ground, 2, 5.0, dir)
	flash(scene_fx, ground, "phys", 40.0, 0.8, 0.3)
