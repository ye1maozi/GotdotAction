extends Boss


const CHANT := 0.6
const SWING_HALF := 0.87
const STRIPES := 5
const STRIPE_W := 2.4

var _cd := 0.0
var _spark_cd := 0.0
var _mold_cd := 0.0
var _called := false
var _dir := Vector2.RIGHT


func _setup() -> void:
	_cd = 0.5
	_spark_cd = 3.0
	_mold_cd = float(prm("mold_cd", 12.0)) * 0.5
	_called = false


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_spark_cd -= delta
	_mold_cd -= delta
	match state:
		&"hammer":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.55)):
				_hammer(p)
			return Vector2.ZERO
		&"spark":
			anim.pose_stretch = 3.0
			if state_t >= float(prm("spark_windup", 0.6)):
				_sparks(p)
			return Vector2.ZERO
		&"mold":
			anim.pose_lean = -2.0
			if state_t >= CHANT:
				_mold()
			return Vector2.ZERO
		&"wait_mold":
			if state_t >= float(prm("mold_warn", 1.0)) * 2.0 + float(prm("mold_gap", 1.2)) - 1.0:
				apply_vulnerable(0.5, float(prm("pant", 1.5)))
				go(&"pant")
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -2.0 if int(state_t * 3.0) % 2 == 0 else -1.0
			if state_t >= float(prm("pant", 1.5)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"call":
			anim.jitter(2.0, 0.05)
			if state_t >= 0.8:
				for i in int(prm("call_count", 2)):
					var at := arena_point(TAU * i / 2.0 + randf(), 0.7)
					FxLib.dust_ring(combat.feedback, at, 8, 4.0, 40.0)
					call_minion(&"slag_golem", at, int(prm("call_cap", 4)))
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if not _called and life / max_life <= 0.5:
		_called = true
		combat.feedback.play(StringName(prm("sfx_notice", "")))
		FxLib.rally(combat.feedback, self, arena_radius * 0.6, Color(1.0, 0.5, 0.15))
		go(&"call")
		return Vector2.ZERO
	if _mold_cd <= 0.0:
		_mold_cd = float(prm("mold_cd", 12.0))
		big_warning("mold")
		part_raise(CHANT, -150.0)
		go(&"mold")
		return Vector2.ZERO
	if _spark_cd <= 0.0:
		_spark_cd = float(prm("spark_cd", 7.0))
		part_raise(float(prm("spark_windup", 0.6)), -140.0)
		go(&"spark")
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.6)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			var w := float(prm("windup", 0.55))
			telegraph_cone(_dir, tiles("reach", 1.6) + radius, SWING_HALF, w)
			part_raise(w)
			go(&"hammer")
		return Vector2.ZERO
	return chase(p)


func _hammer(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -3.0)
	part_swing(70.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.6) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.08)), 14.0)


func _sparks(p: Actor) -> void:
	anim.pose_stretch = 0.0
	anim.kick(1.0, -6.0)
	part_swing(70.0)
	combat.feedback.play(&"anvil_clang", 0.0, 0.05)
	FxLib.enemy_slam(combat.feedback, global_position, TILE * 1.5)
	FxLib.sparks(combat.feedback, center(), Vector2.UP, 18, PI, Vector2(90.0, 240.0))
	FxBoss.anvil_strike(combat.feedback, global_position, TILE * 1.5)
	go(&"idle")
	var r := tiles("spark_radius", 1.0)
	var warn := float(prm("spark_warn", 0.9))
	var once := {}
	for i in int(prm("spark_count", 6)):
		var at := arena_point(randf() * TAU, sqrt(randf()) * 0.85)
		if i == 0 and p != null:
			at = p.global_position
		var b := DelayedBlast.new()
		b.level = level
		b.radius = r
		b.delay = warn + randf() * 0.2
		b.damage_ratio = float(prm("spark_damage", 0.12)) * damage_mult
		b.style = "fire"
		b.once = once
		combat.add_ground(b, at)


func _mold() -> void:
	part_swing(60.0)
	combat.feedback.play(&"mold_ignite", 0.0, 0.0)
	combat.feedback.shake(0.3)
	anim.pose_lean = 0.0
	go(&"wait_mold")
	var w := STRIPE_W * TILE
	var long := arena_radius * 2.0
	var vertical := randf() < 0.5
	for wave in 2:
		var s := FireStripes.new()
		s.level = level
		s.delay = float(wave) * float(prm("mold_gap", 1.2))
		s.warn = float(prm("mold_warn", 1.0))
		s.damage_ratio = float(prm("mold_damage", 0.14)) * damage_mult
		for i in STRIPES:
			if i % 2 != wave:
				continue
			var off := (float(i) - (STRIPES - 1) * 0.5) * w
			var r := _stripe(off, w, long, vertical)
			if r.has_area():
				s.rects.append(r)
		combat.add_ground(s, Vector2.ZERO)


func _stripe(off: float, w: float, long: float, vertical: bool) -> Rect2:
	var mid := arena_center + (Vector2(off, 0.0) if vertical else Vector2(0.0, off))
	var dir := Vector2.DOWN if vertical else Vector2.RIGHT
	var lo := INF
	var hi := - INF
	var n := int(long / TILE * 0.5)
	for i in range( - n, n + 1):
		var t := float(i) * TILE
		if combat.map.walkable_at(mid + dir * t):
			lo = minf(lo, t)
			hi = maxf(hi, t)
	if lo > hi:
		return Rect2()
	var side := Vector2(dir.y, dir.x) * w * 0.5
	var a := mid + dir * (lo - TILE * 0.5)
	var b := mid + dir * (hi + TILE * 0.5)
	return Rect2(a - side, Vector2.ZERO).expand(a + side).expand(b - side).expand(b + side)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func stun(seconds: float) -> void:
	if state in [&"spark", &"mold", &"call"]:
		return
	super.stun(seconds)
