extends Monster


var _cd := 0.0
var _blink_cd := 0.0
var _next_pool := false
var _aim := Vector2.RIGHT
var _pool_at := Vector2.ZERO


func _setup() -> void:
	if not prm("grounded", false):
		hover = 3.0
		float_amp = 1.5
		walks = false
	_cd = randf_range(0.5, 1.5)
	_blink_cd = 0.0


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_blink_cd -= delta
	match state:
		&"bolt":
			anim.pose_lean = 2.0
			if p != null:
				_aim = (p.global_position - global_position).normalized()
				face(p.global_position)
			if state_t >= float(prm("bolt_windup", 0.4)):
				anim.pose_lean = 0.0
				anim.kick(3.0)
				combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0)
				part_swing(-20.0)
				shoot(prm("bolt_kind", Projectile.Kind.BLOOD), _aim, float(prm("bolt_speed", 5.0)), float(prm("bolt_range", 8.0)), float(prm("damage", 0.04)), 14.0)
				_after_cast()
			return Vector2.ZERO
		&"pool":
			anim.pose_stretch = 2.0
			if state_t >= float(prm("pool_warn", 0.8)):
				anim.pose_stretch = 0.0
				if prm("pool_geyser", false):
					var gy := DelayedBlast.new()
					gy.style = "geyser"
					gy.level = level
					gy.radius = tiles("pool_radius", 1.2)
					gy.delay = 0.05
					gy.damage_ratio = float(prm("pool_damage", 0.2))
					elem_into(gy, &"pool")
					combat.add_ground(gy, _pool_at)
					_after_cast()
					return Vector2.ZERO
				var pool := BloodPool.new()
				pool.level = level
				pool.poison = prm("pool_poison", false)
				pool.fire = prm("pool_fire", false)
				pool.shock = prm("pool_shock", false)
				pool.radius = tiles("pool_radius", 1.2)
				pool.duration = float(prm("pool_time", 3.0))
				pool.damage_ratio = float(prm("pool_damage", 0.02))
				elem_into(pool, &"pool")
				combat.add_ground(pool, _pool_at)
				_after_cast()
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.3:
				go(&"idle")
			return Vector2.ZERO
	if not aware or p == null:
		return wander(delta)
	var d := dist_to(p)
	if d < tiles("blink_range", 2.0) and _blink_cd <= 0.0:
		_blink(p)
		return Vector2.ZERO
	if _cd <= 0.0 and d <= tiles("bolt_range", 8.0) * 0.9 and claim_shot(1.0):
		face(p.global_position)
		if _next_pool:
			_pool_at = p.global_position
			go(&"pool")
			telegraph_circle(_pool_at, tiles("pool_radius", 1.2), float(prm("pool_warn", 0.8)))
			combat.feedback.play(StringName(prm("sfx_pool", "nun_whisper")), -4.0)
		else:
			go(&"bolt")
			part_raise(float(prm("bolt_windup", 0.4)), -120.0)
		_next_pool = not _next_pool
		return Vector2.ZERO
	face(p.global_position)
	return keep_distance(p, tiles("keep_near", 4.0), tiles("keep_far", 6.0))


func _after_cast() -> void:
	_cd = float(prm("cooldown", 2.0)) * randf_range(0.9, 1.2)
	go(&"recover")


func _blink(p: Actor) -> void:
	_blink_cd = float(prm("blink_cd", 5.0))
	_blink_fx()
	combat.feedback.play(StringName(prm("sfx_blink", "nun_blink")), -2.0)
	var away := (global_position - p.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.from_angle(randf() * TAU)
	var best := global_position
	for i in 6:
		var cand := p.global_position + away.rotated(randf_range(-1.0, 1.0)) * 3.5 * TILE
		if combat.is_walkable(cand):
			best = cand
			break
	global_position = best
	_blink_fx()
	anim.flash(0.1, prm("blink_flash", Color(1.0, 0.4, 0.4)))
	clear_telegraphs()
	go(&"recover")


func _blink_fx() -> void:
	if prm("blink_fx", "") == "water":
		FxLib.splash(combat.feedback, global_position, 0.8)
	elif prm("blink_fx", "") == "ember":
		FxLib.ember_puff(combat.feedback, center())
	elif prm("blink_fx", "") == "void":
		FxLib.void_puff(combat.feedback, center())
	else:
		FxLib.blood_mist(combat.feedback, center(), 18)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")
