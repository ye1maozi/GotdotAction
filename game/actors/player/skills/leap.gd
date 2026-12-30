class_name Leap
extends Skill


const MAX_RANGE := 160.0
const RADIUS := 44.0
const AIR_TIME := 0.42
const HEIGHT := 34.0
const RECOVER := 0.2
const KNOCKBACK := 24.0

var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _landed := false
var _ghost_t := 0.0


func current_cooldown() -> float:
	return val("cd")


func can_use() -> bool:
	return super.can_use() and not player.caged


func multiplier() -> float:
	return val("dmg") / 100.0


func aim_shape(aim_vec: Variant) -> Dictionary:
	return shape_ring(landing_point(player, aim_vec), RADIUS * player.area_mult())


func steering() -> bool:
	return active and not _landed


static func landing_point(p: Player, aim_vec: Variant) -> Vector2:
	var to: Vector2
	if aim_vec is Vector2:
		var v: Vector2 = aim_vec
		to = p.global_position + v * MAX_RANGE
	else:
		var t := p.current_target(MAX_RANGE)
		to = t.global_position if t != null else p.global_position + p.facing_dir() * MAX_RANGE * 0.75
	return p.combat.clamp_walkable(p.global_position, to)


func _begin(aim_vec: Variant) -> void:
	_from = player.global_position
	_to = landing_point(player, aim_vec)
	_landed = false
	player.set_facing((_to - _from).x)
	player.invulnerable = true
	player.combat.feedback.play(&"leap_jump")
	FxArt.takeoff(player.combat.feedback, _from)
	player.rig.play([[0.1, -120.0, Vector2(0, -3)], [AIR_TIME * 0.75, -140.0, Vector2(-1, -3)], [AIR_TIME, 70.0, Vector2(4, 2)]])
	player.anim.kick(0.0, 2.0)
	player.anim.pose_lean = 2.0
	player.set_pose(&"windup")


func _update(delta: float) -> void:
	move_velocity = Vector2.ZERO
	if not _landed:
		var u := clampf(time / AIR_TIME, 0.0, 1.0)
		player.global_position = _from.lerp(_to, u)
		var h := 4.0 * HEIGHT * u * (1.0 - u)
		player.visual.position.y = - roundf(h)
		player.shadow.lift = h
		_ghost_t -= delta
		if _ghost_t <= 0.0 and u < 1.0:
			_ghost_t = 0.035
			FxAfterimage.snapshot(player.combat.feedback, player, FxLib.AFTERIMAGE_RAGE if player.enraged() else FxLib.AFTERIMAGE)
		if u >= 1.0:
			_land()
	elif time >= AIR_TIME + RECOVER:
		finish()


var _double_until := 0


func _land() -> void:
	_landed = true
	recovering = true
	player.visual.position.y = 0.0
	player.shadow.lift = 0.0
	player.invulnerable = false
	player.anim.pose_lean = 0.0
	player.anim.kick(1.0, -3.0)
	player.set_pose(&"crouch", 0.3)
	player.combat.feedback.play(&"leap_land", 0.0, 0.04)
	player.combat.feedback.play(&"rock_spikes", -4.0)
	player.combat.feedback.flash(Color(1, 0.95, 0.85), 0.22)
	FxArt.ground_smash(player.combat.feedback, _to, RADIUS * player.area_mult())
	player.combat.feedback.shake(0.7)
	player.combat.feedback.kick(Vector2.DOWN, 6.0)
	var targets := player.combat.in_circle(_to, (RADIUS * player.area_mult()))
	player.combat.smash_circle(_to, (RADIUS * player.area_mult()))
	for t in targets:
		var dir := (t.global_position - _to).normalized()
		player.deal_damage(t, multiplier(), KNOCKBACK, dir, 150.0)
		FxArt.melee_hit(player.combat.feedback, t, dir)
		if not t.dead and not t.heavy():
			t.stun(val("stun"))
	player.combat.feedback.hit_stop(stop_frames(3 if not targets.is_empty() else 1))

	trigger(&"landed")


func _end() -> void:
	player.invulnerable = false
	player.visual.position.y = 0.0
	player.shadow.lift = 0.0


func _double_jump() -> void:
	var now := Time.get_ticks_msec()
	if now > _double_until:
		cd_left = 0.0
		_double_until = now + 3000
	else:
		_double_until = 0


func register_effects(rules: Triggers) -> void:
	rules.register(&"landed", "leap_double_cast", player.effect_level, _double_jump.unbind(3))
