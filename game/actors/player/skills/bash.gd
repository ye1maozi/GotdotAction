class_name Bash
extends Skill


const FLY := 128.0
const SLAM_RATIO := 0.5
const WINDUP := 0.12
const STRIKE := 0.06
const TOTAL := 0.42
const MAX_LUNGE := 28.0
const TAP := 0.18
const FRONT := -0.2

var _dir := Vector2.RIGHT
var _target: Actor = null
var _lunge := Vector2.ZERO
var _ghost_t := 0.0
var _guard := false
var _go_at := 0.0
var _stored := 0.0
var _bonus := 0.0
var _aim: Variant = null
var _glow: FxLight = null
var _spark_t := 0.0


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cooldown = SkillDefs.value(id, "cd", 1)


func aims_by_drag() -> bool:
	return true


func aim_shape(aim_vec: Variant) -> Dictionary:
	var dd := drag_dir(aim_vec)
	return shape_cone(dd, float(player.weapon["reach"]) + MAX_LUNGE, 0.6) if dd != Vector2.ZERO else {}


func steering() -> bool:
	return active and (_guard or move_velocity != Vector2.ZERO)


func begin(aim_vec: Variant) -> void:
	super.begin(aim_vec)
	cd_left = 0.0


func guarding() -> bool:
	return active and _guard


func guard_dir() -> Vector2:
	var dd := drag_dir(_aim)
	if dd != Vector2.ZERO:
		return dd
	var t := player.current_target(float(player.weapon["reach"]) + 80.0)
	if t != null and t.global_position.distance_to(player.global_position) > 1.0:
		return (t.global_position - player.global_position).normalized()
	return player.facing_dir()


func absorb(amount: float, from: Vector2) -> float:
	if not guarding() or amount <= 0.0:
		return amount
	var to := from - player.global_position
	var gd := guard_dir()
	if to.length() > 1.0 and to.normalized().dot(gd) < FRONT:
		return amount
	var blocked := amount * val("guard") / 100.0
	_stored += blocked / maxf(player.max_life, 1.0) * 100.0
	if _spark_t <= 0.0:
		_spark_t = 0.08
		FxArt.spark_hit(player.combat.feedback, player.center() + gd * 8.0, "phys", gd, 5)
		player.combat.feedback.play(&"shield_block", -4.0, 0.1)
	player.anim.jitter(1.0, 0.1)
	return amount - blocked


func _begin(aim_vec: Variant) -> void:
	_aim = aim_vec
	_stored = 0.0
	_bonus = 0.0
	_target = null
	_guard = true
	_go_at = 0.0
	_spark_t = 0.0
	var gd := guard_dir()
	player.set_facing(gd.x)
	var hold := val("hold") + 1.0
	player.rig.play([[0.1, -70.0, Vector2(3, -3)], [hold, -70.0, Vector2(3, -3)]])
	player.anim.pose_lean = 1.0
	player.set_pose(&"crouch")


func _update(delta: float) -> void:
	move_velocity = Vector2.ZERO
	if _guard:
		_spark_t -= delta
		var held := player.is_held(id)
		if held and player.held_aim.has(id):
			_aim = player.held_aim[id]
		if held and time < val("hold"):
			var gd := guard_dir()
			player.set_facing(gd.x)
			if drag_dir(_aim) != Vector2.ZERO:
				player.aim_preview = {"skill": id, "vec": _aim}
			if time >= TAP and _glow == null:
				_glow = FxArt.follow(player.combat.feedback, player, "phys", 30.0, 0.7, 0.2, Vector2(0, -10))
				player.combat.feedback.play(&"shield_block", -10.0, 0.05)
			return
		_release()
	var t := time - _go_at
	if not recovering and t >= WINDUP:
		move_velocity = _lunge
		_ghost_t -= delta
		if _ghost_t <= 0.0:
			_ghost_t = 0.02
			FxAfterimage.snapshot(player.combat.feedback, player, FxLib.AFTERIMAGE_RAGE if player.enraged() else FxLib.AFTERIMAGE)
		if t >= WINDUP + STRIKE:
			recovering = true
			move_velocity = Vector2.ZERO
			player.anim.pose_lean = 0.0
			player.anim.pose_stretch = 0.0
			player.anim.kick(3.0, -2.0)
			player.set_pose(&"strike", 0.2)
			_strike()
	if t >= TOTAL:
		finish()


func _release() -> void:
	_guard = false
	_go_at = time
	cd_left = total_cooldown()
	_drop_glow()
	if String(player.aim_preview.get("skill", "")) == id:
		player.aim_preview = {}
	if time >= TAP:
		var red := Progression.armor_reduction(player.armor_now(), player.level)
		_bonus = minf(_stored * val("store") + red * val("armor"), val("cap"))
	var reach: float = player.weapon["reach"]
	var dd := drag_dir(_aim)
	_target = target_in_dir(dd, reach + 40.0) if dd != Vector2.ZERO else player.current_target(reach + 40.0)
	_dir = dd if dd != Vector2.ZERO else player.aim_dir()
	var dist := 8.0
	if _target != null:
		var to := _target.global_position - player.global_position
		if to.length() > 0.5:
			_dir = to.normalized()
		dist = clampf(to.length() - reach * 0.6, 0.0, MAX_LUNGE)
	player.set_facing(_dir.x)
	_lunge = _dir * dist / STRIKE
	player.rig.play([[WINDUP, -160.0, Vector2(-3, -1)], [WINDUP + STRIKE, 60.0, Vector2(3, 2)]])
	player.anim.pose_lean = -2.0
	player.anim.pose_stretch = 1.0
	player.set_pose(&"windup")
	FxArt.bash_charge(player.combat.feedback, player, _dir, player.enraged() or _bonus > 0.0)


func _strike() -> void:
	var reach: float = player.weapon["reach"]
	player.combat.feedback.play(&"swing_heavy")
	var big := _bonus > 0.0
	FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), _dir, true, player.enraged() or big)
	player.combat.smash_cone(player.global_position, _dir, reach + 6.0, 0.9)
	var hit: Actor = null
	if _target != null and is_instance_valid(_target) and not _target.dead\
	and player.global_position.distance_to(_target.global_position) <= reach + _target.radius + 6.0:
		hit = _target
	else:
		var best := INF
		for t in player.combat.in_cone(player.global_position, _dir, reach + 6.0, 0.9):
			var d := player.global_position.distance_to(t.global_position)
			if d < best:
				best = d
				hit = t
	if hit == null:
		FxArt.bash_wave(player.combat.feedback, player.global_position + Vector2(0, -10) + _dir * 20.0, _dir, player.enraged() or big)
		return
	var dir := (hit.global_position - player.global_position).normalized() if hit.global_position.distance_to(player.global_position) > 1.0 else _dir
	var dealt := player.deal_damage(hit, (val("dmg") + _bonus) / 100.0, 0.0, dir, 0.0 if hit.heavy() else 70.0)
	player.gain_resource(val("rage"))
	if not hit.dead:
		var k := KnockSlam.launch(hit, player, dir, FLY, maxf(dealt, 1.0) * SLAM_RATIO, val("stun"))
		if k != null:
			k.trail = FxLib.AFTERIMAGE_RAGE if player.enraged() or big else FxLib.AFTERIMAGE
	FxArt.bash_impact(player.combat.feedback, hit, dir, player.enraged() or big)
	if big:
		FxArt.ring(player.combat.feedback, hit.global_position, "rage", 30.0 + minf(_bonus, 600.0) * 0.05, 6.0, 0.0, 18.0)
		FxArt.flash(player.combat.feedback, hit.global_position, "rage", 48.0, 1.0, 0.3)
	player.combat.feedback.hit_stop(stop_frames(3 + (2 if big else 0)))
	player.combat.feedback.shake(0.6 + (0.3 if big else 0.0))
	player.combat.feedback.kick(dir, 8.0)
	player.combat.feedback.flash(Color(1, 0.92, 0.8), 0.12)


func _drop_glow() -> void:
	if _glow != null and is_instance_valid(_glow):
		_glow.queue_free()
	_glow = null


func _end() -> void:
	_guard = false
	_drop_glow()
	if String(player.aim_preview.get("skill", "")) == id:
		player.aim_preview = {}
