extends Boss


const SWING_HALF := 0.9

var _cd := 0.0
var _throw_cd := 0.0
var _pickle_cd := 0.0
var _calls := 0
var _dir := Vector2.RIGHT
var _pickle_at := Vector2.ZERO


func _setup() -> void:
	_cd = 0.8
	_throw_cd = 2.0
	_pickle_cd = float(prm("pickle_cd", 10.0)) * 0.6
	_calls = 0


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_throw_cd -= delta
	_pickle_cd -= delta
	match state:
		&"swing":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.5)):
				_swing()
			return Vector2.ZERO
		&"throw":
			anim.pose_stretch = 2.0
			if state_t >= 0.4:
				anim.pose_stretch = 0.0
				_throw(p)
			return Vector2.ZERO
		&"pickle":
			anim.jitter(1.5, 0.05)
			if state_t >= float(prm("pickle_warn", 1.6)):
				_pickle()
			return Vector2.ZERO
		&"call":
			anim.jitter(2.0, 0.05)
			if state_t >= 0.8:
				for i in int(prm("call_count", 2)):
					var at := arena_point(TAU * i / 2.0 + randf(), 0.7)
					FxLib.dust_ring(combat.feedback, at, 8, 4.0, 40.0)
					call_minion(&"salt_corpse", at, int(prm("call_cap", 4)))
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return _home_step()
	face(p.global_position)
	var ratio := life / max_life
	if (_calls == 0 and ratio <= 0.7) or (_calls == 1 and ratio <= 0.4):
		_calls += 1
		combat.feedback.play(StringName(prm("sfx_notice", "")))
		FxLib.rally(combat.feedback, self, arena_radius * 0.5, Color(0.92, 0.92, 0.86))
		go(&"call")
		return Vector2.ZERO
	if _pickle_cd <= 0.0:
		_pickle_cd = float(prm("pickle_cd", 10.0))
		big_warning("pickle")
		_pickle_at = p.global_position
		telegraph_circle(_pickle_at, tiles("pickle_radius", 2.0), float(prm("pickle_warn", 1.6)))
		combat.feedback.play(&"lot_shake", -2.0, 0.05)
		go(&"pickle")
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.2)) and _cd <= 0.0:
		_dir = (p.global_position - global_position).normalized()
		var w := float(prm("windup", 0.5))
		telegraph_cone(_dir, tiles("reach", 1.2) + radius, SWING_HALF, w)
		go(&"swing")
		return Vector2.ZERO
	if _throw_cd <= 0.0:
		_throw_cd = float(prm("throw_cd", 4.0))
		go(&"throw")
		return Vector2.ZERO
	return _home_step()


func _home_step() -> Vector2:
	var to := home - global_position
	return to.normalized() * move_speed if to.length() > 6.0 else Vector2.ZERO


func _swing() -> void:
	anim.pose_lean = 0.0
	anim.kick(6.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.2) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.1)), 10.0)


func _throw(p: Actor) -> void:
	go(&"idle")
	if p == null:
		return
	combat.feedback.play(&"bubble", -2.0, 0.1)
	FxLib.dust(combat.feedback, center() + Vector2(facing * 10.0, -4.0), 6, 6.0, Vector2(facing * 60.0, -40.0))
	var once := {}
	for i in int(prm("throw_count", 3)):
		var at := p.global_position
		if i > 0:
			at += Vector2.from_angle(randf() * TAU) * TILE * randf_range(1.5, 2.8)
		at = combat.map.nearest_walkable(at) if combat.map != null else at
		var warn := float(prm("throw_warn", 0.8)) + i * 0.15
		var b := DelayedBlast.new()
		b.level = level
		b.radius = tiles("throw_radius", 1.2)
		b.delay = warn
		b.damage_ratio = float(prm("throw_damage", 0.06)) * damage_mult
		b.once = once
		elem_into(b, &"throw")
		combat.add_ground(b, at)
		get_tree().create_timer(warn).timeout.connect(_salt_pool.bind(at))


func _salt_pool(at: Vector2) -> void:
	if dead or not is_inside_tree():
		return
	var pool := BloodPool.new()
	pool.salt = true
	pool.level = level
	pool.radius = tiles("throw_radius", 1.2) * 1.2
	pool.duration = float(prm("salt_time", 6.0))
	pool.damage_ratio = 0.0
	combat.add_ground(pool, at)
	FxLib.dust_ring(combat.feedback, at, 6, TILE, 30.0)


func _pickle() -> void:
	go(&"idle")
	var r := tiles("pickle_radius", 2.0)
	combat.feedback.play(&"ice_shatter", 0.0, 0.05)
	combat.feedback.shake(0.3)
	FxLib.ice_pillars(combat.feedback, _pickle_at, r)
	FxLib.glow(combat.feedback, _pickle_at, r, Color(0.95, 0.95, 0.9), true)
	for f: Actor in friends_in(_pickle_at, r):
		hit_player(f, float(prm("pickle_damage", 0.12)), 0.0, Vector2.ZERO, &"pickle")
		if f.has_method(&"paralyze"):
			f.call(&"paralyze", float(prm("pickle_time", 2.0)), Color(0.95, 0.95, 0.88))
