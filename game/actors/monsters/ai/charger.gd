extends Monster


const STAGGER_MS := 700


var _cd := 0.0
var _bite_cd := 0.0
var _bites := 0
var _dir := Vector2.RIGHT
var _from := Vector2.ZERO
var _hit := false
var _side := 1.0
var _trail_at := Vector2.INF


func _setup() -> void:
	_cd = randf_range(1.0, 2.5)
	_side = 1.0 if randf() < 0.5 else -1.0
	turn_to_move = true


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_bite_cd -= delta
	match state:
		&"warn":
			anim.pose_lean = 2.0
			anim.pose_stretch = -2.0
			if state_t >= float(prm("warn", 0.6)):
				_begin_charge()
			return Vector2.ZERO
		&"charge":
			if not _hit and p != null and dist_to(p) <= radius + p.radius + 4.0:
				_hit = true
				hit_player(p, float(prm("charge_damage", 0.08)), tiles("charge_knock", 1.5), _dir)
				combat.feedback.shake(0.2)
			if global_position.distance_to(_from) >= tiles("charge_len", 6.0):
				_end_charge()
				if def.has("slam_radius"):
					telegraph_circle(global_position, tiles("slam_radius", 2.0), float(prm("slam_warn", 0.7)))
					part_raise(float(prm("slam_warn", 0.7)), -120.0)
					go(&"slam_warn")
				else:
					go(&"pant")
				return Vector2.ZERO
			if int(state_t * 30.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 1, 3.0, - _dir)
			if prm("charge_trail", false) and global_position.distance_to(_trail_at) >= TILE:
				_trail_at = global_position
				_drop_fire()
			return _dir * tiles("charge_speed", 10.0)
		&"slam_warn":
			anim.pose_stretch = 2.0
			if state_t >= float(prm("slam_warn", 0.7)):
				anim.pose_stretch = 0.0
				anim.kick(1.0, -5.0)
				part_swing(70.0)
				var r := tiles("slam_radius", 2.0)
				FxLib.enemy_slam(combat.feedback, global_position, r)
				combat.feedback.shake(0.35)
				if p != null and p.global_position.distance_to(global_position) <= r + p.radius:
					hit_player(p, float(prm("slam_damage", 0.14)), 14.0, Vector2.ZERO, &"slam")
				go(&"pant")
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -1.0 if int(state_t * 6.0) % 2 == 0 else 0.0
			if state_t >= float(prm("pant", 0.8)):
				anim.pose_stretch = 0.0
				_bites = randi_range(1, 2)
				go(&"bite")
			return Vector2.ZERO
		&"bite":
			if p == null or _bites <= 0 or state_t > 3.0:
				_back_off()
				return Vector2.ZERO
			if in_reach(p, tiles("reach", 0.4)):
				face(p.global_position)
				if _bite_cd <= 0.0:
					go(&"bite_windup")
					part_raise(float(prm("bite_windup", 0.25)), -60.0)
				return Vector2.ZERO
			return chase(p, 1.2)
		&"bite_windup":
			anim.pose_lean = -2.0
			if state_t >= float(prm("bite_windup", 0.25)):
				anim.pose_lean = 0.0
				anim.kick(5.0, -1.0)
				part_swing(20.0)
				combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
				if p != null and in_reach(p, tiles("reach", 0.4) + 6.0):
					hit_player(p, float(prm("damage", 0.04)))
				_bites -= 1
				_bite_cd = 0.8 / attack_speed
				go(&"bite")
			return Vector2.ZERO
		&"retreat":
			if p == null or state_t > 1.0:
				go(&"idle")
				return Vector2.ZERO
			return - chase(p)
	if not aware or p == null:
		return wander(delta)
	var to := p.global_position - global_position
	var d := to.length()
	if _cd <= 0.0 and d > 2.5 * TILE and d < tiles("charge_len", 6.0) * 1.1 and on_screen() and _my_turn():
		_begin_warn(to.normalized())
		return Vector2.ZERO

	var ring := tiles("orbit", 5.0)
	var radial := to.normalized() * clampf((d - ring) / TILE, -1.0, 1.0)
	var tangent := to.normalized().orthogonal() * _side
	return (tangent + radial).normalized() * move_speed


func _drop_fire() -> void:
	var pool := BloodPool.new()
	pool.fire = true
	pool.level = level
	pool.radius = 14.0
	pool.duration = 2.5
	pool.damage_ratio = float(prm("charge_damage", 0.08)) * 0.15
	combat.add_ground(pool, global_position)


func _my_turn() -> bool:
	var now := Time.get_ticks_msec()
	if now - int(combat.last_charge.get(kind, -100000)) < STAGGER_MS:
		return false
	combat.last_charge[kind] = now
	return true


func _begin_warn(dir: Vector2) -> void:
	_dir = dir
	face(global_position + dir)
	turn_to_move = false
	go(&"warn")
	telegraph_line(dir, tiles("charge_len", 6.0), TILE, float(prm("warn", 0.6)))
	part_aim(dir, 0.2)
	combat.feedback.play(StringName(prm("sfx_notice", "")), -3.0)


func _begin_charge() -> void:
	anim.pose_lean = 3.0
	anim.pose_stretch = 0.0
	_from = global_position
	_trail_at = global_position
	_hit = false
	collision_mask = LAYER_WORLD
	go(&"charge")
	combat.feedback.play(StringName(prm("sfx_charge", "")), -2.0)


func _end_charge() -> void:
	anim.pose_lean = 0.0
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	turn_to_move = true
	_cd = float(prm("charge_cd", 2.5)) * randf_range(0.9, 1.3)
	if rig != null:
		rig.play([[0.3, rig.idle_angle, Vector2.ZERO]])


func _back_off() -> void:
	_side = - _side
	go(&"retreat")


func _after_move(_delta: float) -> void:
	if state != &"charge":
		return
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_collider() is StaticBody2D:
			_end_charge()
			FxLib.stun_hit(combat.feedback, global_position + _dir * radius, _dir)
			combat.feedback.play(StringName(prm("sfx_stun", "")), 0.0)
			anim.kick(-5.0, -3.0)
			knockback( - _dir, 12.0)
			apply_vulnerable(0.5, float(prm("stun", 2.0)))
			stun(float(prm("stun", 2.0)))
			return


func _reset_ai() -> void:
	if state == &"charge":
		_end_charge()
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	turn_to_move = true
	go(&"idle")
